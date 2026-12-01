import Foundation

enum JiraError: LocalizedError {
    case notConfigured
    case http(status: Int)

    var errorDescription: String? {
        switch self {
        case .notConfigured: "Configure o e-mail e o API token do Jira."
        case .http(let status): "O Jira respondeu \(status)."
        }
    }
}

/// Resultado de conferir uma credencial. Separar os casos é o que permite dizer o que
/// fazer: um 401 é token errado, um 403 costuma ser o SSO do asaasdev sem autorizar.
enum JiraCheck: Equatable {
    case ok(name: String)
    case unauthorized
    case forbidden
    case notFound
    case offline
    case server(Int)

    var isOK: Bool { if case .ok = self { true } else { false } }

    var message: String {
        switch self {
        case .ok(let name): "Conectado como \(name)"
        case .unauthorized: "E-mail ou token não conferem. Gere um token novo e confira se o e-mail é o mesmo da conta do Jira."
        case .forbidden: "A conta autenticou, mas o acesso foi negado. Normalmente é o SSO do asaasdev: autorize o token no Atlassian e tente de novo."
        case .notFound: "O endereço do Jira não respondeu a essa chamada. Confira o site configurado."
        case .offline: "Não consegui falar com o Jira. Confira a sua conexão ou a VPN."
        case .server(let status): "O Jira respondeu \(status)."
        }
    }
}

/// Acesso à API do Jira. Duas lições do app anterior estão embutidas aqui:
/// o id do campo "Flagged" é descoberto pelo nome (varia por instância) e as
/// consultas de issue são paginadas — a API trunca em maxResults e um board
/// com 253 cards devolvia só 200, perdendo o resto em silêncio.
actor JiraClient {
    private let credentials: JiraCredentials
    private let session: URLSession
    private var flaggedFieldIdTask: Task<String, Never>?

    private static let pageSize = 200
    private static let flaggedFieldFallback = "customfield_10023"
    private static let flaggedFieldDefaultsKey = "jira.flaggedFieldId"

    init(credentials: JiraCredentials, session: URLSession = .shared) {
        self.credentials = credentials
        self.session = session
    }

    // MARK: - Requisições

    private func get(_ path: String, query: [URLQueryItem] = []) async throws -> Data {
        guard credentials.isComplete else { throw JiraError.notConfigured }

        var components = URLComponents(url: credentials.site.appending(path: path),
                                       resolvingAgainstBaseURL: false)!
        if !query.isEmpty { components.queryItems = query }

        var request = URLRequest(url: components.url!)
        request.setValue(credentials.authorizationHeader, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw JiraError.http(status: http.statusCode)
        }
        return data
    }

    private func decoder(flaggedFieldId: String) -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.userInfo[.flaggedFieldId] = flaggedFieldId
        return decoder
    }

    // MARK: - Campo Flagged

    /// Resolvido pelo nome do campo e memoizado: os boards são consultados em
    /// paralelo e, sem isso, cada um dispararia a mesma descoberta.
    func flaggedFieldId() async -> String {
        if let existing = flaggedFieldIdTask { return await existing.value }

        let task = Task<String, Never> { [self] in
            if let cached = UserDefaults.standard.string(forKey: Self.flaggedFieldDefaultsKey),
               !cached.isEmpty {
                return cached
            }
            struct Field: Decodable { let id: String; let name: String }
            guard let data = try? await get("/rest/api/3/field"),
                  let fields = try? JSONDecoder().decode([Field].self, from: data),
                  let flagged = fields.first(where: { $0.name.caseInsensitiveCompare("Flagged") == .orderedSame })
            else { return Self.flaggedFieldFallback }

            UserDefaults.standard.set(flagged.id, forKey: Self.flaggedFieldDefaultsKey)
            return flagged.id
        }
        flaggedFieldIdTask = task
        return await task.value
    }

    // MARK: - Boards

    func boards(projectKey: String) async throws -> [JiraBoard] {
        struct Response: Decodable { let values: [JiraBoard] }
        let data = try await get("/rest/agile/1.0/board", query: [
            .init(name: "projectLocation", value: projectKey),
            .init(name: "maxResults", value: "15"),
            .init(name: "orderBy", value: "name"),
            .init(name: "overrideFilterPermissions", value: "true"),
            .init(name: "startAt", value: "0")
        ])
        return try JSONDecoder().decode(Response.self, from: data).values
    }

    func boards(projectKeys: [String]) async -> [JiraBoard] {
        await withTaskGroup(of: [JiraBoard].self) { group in
            for key in projectKeys {
                group.addTask { (try? await self.boards(projectKey: key)) ?? [] }
            }
            var all: [JiraBoard] = []
            for await boards in group { all.append(contentsOf: boards) }
            return all
        }
    }

    // MARK: - Issues

    /// `assigneeId` entra na própria JQL: o board segue sendo o escopo, então o
    /// resultado é o mesmo subconjunto que a carga completa traria para a pessoa.
    func issues(boardId: Int, assigneeId: String? = nil) async throws -> [JiraIssue] {
        let fieldId = await flaggedFieldId()
        let jql = assigneeId.map { "statusCategory != Done AND assignee = \"\($0)\"" }
            ?? "statusCategory != Done"
        let fields = "assignee,status,summary,\(fieldId),issuetype,parent"

        func page(startAt: Int) async throws -> JiraIssuePage {
            let data = try await get("/rest/agile/1.0/board/\(boardId)/issue", query: [
                .init(name: "jql", value: jql),
                .init(name: "fields", value: fields),
                .init(name: "orderBy", value: "rank"),
                .init(name: "startAt", value: String(startAt)),
                .init(name: "maxResults", value: String(Self.pageSize))
            ])
            return try decoder(flaggedFieldId: fieldId).decode(JiraIssuePage.self, from: data)
        }

        let first = try await page(startAt: 0)
        guard first.total > Self.pageSize else { return first.issues }

        let remaining = await withTaskGroup(of: [JiraIssue].self) { group in
            for index in 1...((first.total - 1) / Self.pageSize) {
                group.addTask {
                    (try? await page(startAt: index * Self.pageSize))?.issues ?? []
                }
            }
            var collected: [JiraIssue] = []
            for await issues in group { collected.append(contentsOf: issues) }
            return collected
        }
        return first.issues + remaining
    }

    /// Issues de todos os boards informados, deduplicadas: um card pode aparecer
    /// em mais de um board do mesmo projeto.
    func issues(boards: [JiraBoard], assigneeId: String? = nil) async -> [JiraIssue] {
        let collected = await withTaskGroup(of: [JiraIssue].self) { group in
            for board in boards {
                group.addTask {
                    (try? await self.issues(boardId: board.id, assigneeId: assigneeId)) ?? []
                }
            }
            var all: [JiraIssue] = []
            for await issues in group { all.append(contentsOf: issues) }
            return all
        }

        var seen = Set<String>()
        return collected.filter { seen.insert($0.key).inserted }
    }
}

// MARK: - Dados para as preferências

extension JiraClient {

    /// Confere a credencial em uma chamada barata, que de quebra traz o nome da conta.
    func verify() async -> JiraCheck {
        do {
            struct Me: Decodable { let displayName: String }
            let data = try await get("/rest/api/3/myself")
            let me = try JSONDecoder().decode(Me.self, from: data)
            return .ok(name: me.displayName)
        } catch let error as JiraError {
            guard case .http(let status) = error else { return .unauthorized }
            return switch status {
            case 401: .unauthorized
            case 403: .forbidden
            case 404: .notFound
            default: .server(status)
            }
        } catch {
            return .offline
        }
    }

    /// Projetos a que a conta tem acesso, paginados.
    func projects() async -> [JiraProject] {
        struct Page: Decodable {
            let values: [Entry]
            let isLast: Bool
            struct Entry: Decodable {
                let key: String
                let name: String
                let projectCategory: Category?
                struct Category: Decodable { let name: String }
            }
        }

        var collected: [JiraProject] = []
        var startAt = 0

        while true {
            guard let data = try? await get("/rest/api/3/project/search", query: [
                .init(name: "startAt", value: String(startAt)),
                .init(name: "maxResults", value: "100"),
                .init(name: "orderBy", value: "name")
            ]), let page = try? JSONDecoder().decode(Page.self, from: data) else { break }

            collected += page.values.map {
                JiraProject(key: $0.key, name: $0.name, category: $0.projectCategory?.name)
            }

            if page.isLast || page.values.isEmpty { break }
            startAt += page.values.count
        }
        return collected
    }

    /// Quem tem card em aberto nos boards — a lista de onde sai o time da daily.
    func assignees(boards: [JiraBoard]) async -> [JiraPerson] {
        let issues = await issues(boards: boards)

        var people: [String: JiraPerson] = [:]
        for issue in issues {
            guard let id = issue.assigneeId, people[id] == nil else { continue }
            people[id] = JiraPerson(id: id,
                                    name: issue.assigneeName ?? id,
                                    avatarURL: issue.assigneeAvatarURL)
        }
        return people.values.sorted { $0.name < $1.name }
    }
}

// MARK: - O que mudou

extension JiraClient {

    /// Transições de status acontecidas desde `since` nos boards informados.
    ///
    /// A JQL faz o filtro no servidor: pedir o changelog de tudo custaria 2,4 MB por
    /// board (5x o payload da carga normal) para descartar quase tudo no cliente.
    /// Filtrando antes, são as poucas que mudaram — 1 KB para descobrir quais.
    func changes(boards: [JiraBoard], since: Date) async -> [StatusChange] {
        let field = await flaggedFieldId()
        let collected = await withTaskGroup(of: [StatusChange].self) { group in
            for board in boards {
                group.addTask {
                    (try? await self.changes(boardId: board.id,
                                             since: since,
                                             flaggedFieldId: field)) ?? []
                }
            }
            var all: [StatusChange] = []
            for await changes in group { all.append(contentsOf: changes) }
            return all
        }
        // O mesmo card aparece em mais de um board; a transição é a mesma.
        return Array(Set(collected)).sorted { $0.at > $1.at }
    }

    func changes(boardId: Int,
                 since: Date,
                 flaggedFieldId: String) async throws -> [StatusChange] {
        let jql = """
            statusCategory != Done AND status CHANGED AFTER "\(Self.jqlDate.string(from: since))"
            """
        let data = try await get("/rest/agile/1.0/board/\(boardId)/issue", query: [
            .init(name: "jql", value: jql),
            .init(name: "fields", value: "summary,assignee,\(flaggedFieldId)"),
            .init(name: "expand", value: "changelog"),
            .init(name: "maxResults", value: String(Self.pageSize))
        ])
        let decoder = JSONDecoder()
        decoder.userInfo[.flaggedFieldId] = flaggedFieldId
        return try decoder.decode(ChangelogPage.self, from: data).changes(since: since)
    }

    /// O Jira espera a data local no formato "yyyy/MM/dd HH:mm" dentro da JQL.
    private static let jqlDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy/MM/dd HH:mm"
        return formatter
    }()
}

/// Resposta de `expand=changelog`, decodificada só até o que a daily usa.
private struct ChangelogPage: Decodable {
    let issues: [Issue]

    struct Issue: Decodable {
        let key: String
        let fields: Fields
        let changelog: Changelog?

        struct Fields: Decodable {
            let summary: String
            let assignee: Assignee?
            let isFlagged: Bool

            struct Assignee: Decodable { let accountId: String }
            private struct FlagOption: Decodable { let value: String? }
            private enum Keys: String, CodingKey { case summary, assignee }
            private struct AnyKey: CodingKey {
                var stringValue: String
                var intValue: Int? { nil }
                init?(stringValue: String) { self.stringValue = stringValue }
                init?(intValue: Int) { nil }
                init(_ name: String) { self.stringValue = name }
            }

            init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: Keys.self)
                summary = (try? container.decode(String.self, forKey: .summary)) ?? ""
                assignee = try? container.decode(Assignee.self, forKey: .assignee)

                // A flag chega como lista de opções; vazia ou ausente é sem flag.
                guard let field = decoder.userInfo[.flaggedFieldId] as? String,
                      let dynamic = try? decoder.container(keyedBy: AnyKey.self),
                      let options = try? dynamic.decodeIfPresent([FlagOption].self,
                                                                 forKey: AnyKey(field))
                else { isFlagged = false; return }
                isFlagged = !options.isEmpty
            }
        }

        struct Changelog: Decodable {
            let histories: [History]
            struct History: Decodable {
                let created: String
                let author: Author?
                let items: [Item]
                struct Author: Decodable { let displayName: String? }
                struct Item: Decodable {
                    let field: String
                    let fromString: String?
                    let toString: String?
                }
            }
        }
    }

    func changes(since: Date) -> [StatusChange] {
        issues.flatMap { issue in
            (issue.changelog?.histories ?? []).flatMap { history -> [StatusChange] in
                guard let at = Self.timestamp.date(from: history.created), at > since else { return [] }
                return history.items.compactMap { item in
                    guard item.field == "status",
                          let from = item.fromString, let to = item.toString else { return nil }
                    return StatusChange(issueKey: issue.key,
                                        summary: issue.fields.summary,
                                        assigneeId: issue.fields.assignee?.accountId,
                                        from: from,
                                        to: to,
                                        at: at,
                                        authorName: history.author?.displayName,
                                        isFlagged: issue.fields.isFlagged)
                }
            }
        }
    }

    /// O Jira devolve "2026-11-30T09:03:12.345-0300": offset sem dois-pontos, que o
    /// ISO8601DateFormatter não aceita.
    private static let timestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        return formatter
    }()
}
