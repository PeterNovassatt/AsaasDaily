import Foundation

/// Uma transição de status acontecida no Jira desde um instante de corte.
///
/// A daily não é sobre os cards abertos, é sobre os que andaram: num board de 234
/// cards em aberto, 17 mudaram de status numa semana e 1 em um dia. É pouca coisa
/// de propósito — cabe numa tela, sem recortar.
struct StatusChange: Identifiable, Hashable, Sendable {
    let issueKey: String
    let summary: String
    /// Responsável pelo card, que é por quem a daily agrupa. Nem sempre é quem moveu.
    let assigneeId: String?
    let from: String
    let to: String
    let at: Date
    /// Quem fez a transição, quando o Jira informa.
    let authorName: String?
    /// O card está marcado com a flag do Jira. É assim que o time sinaliza
    /// impedimento — não movendo o card para um status "Blocked", que a maioria
    /// dos boards nem tem.
    var isFlagged = false
    /// Quantos movimentos foram somados nesta linha. Ver `collapsed()`.
    var steps: Int = 1
    /// O card andou para trás em algum momento do período, mesmo que o saldo
    /// final seja de avanço. Voltar do code review é assunto de daily e sumiria
    /// no movimento líquido.
    var hadSetback = false

    var id: String { "\(issueKey)·\(at.timeIntervalSince1970)" }

    /// Para onde o card foi na ordem do board. Voltar atrás é o sinal mais forte:
    /// quase sempre é review reprovado ou algo que não passou.
    enum Direction: Sendable {
        case forward, backward, lateral
    }

    var direction: Direction {
        guard let origin = KanbanColumn.boardIndex(of: from),
              let destination = KanbanColumn.boardIndex(of: to)
        else { return .lateral }

        if destination > origin { return .forward }
        if destination < origin { return .backward }
        return .lateral
    }

    /// Saiu e voltou para o mesmo status no período: nada mudou no saldo, mas
    /// alguma coisa aconteceu.
    var isRoundTrip: Bool { steps > 1 && from.lowercased() == to.lowercased() }

    /// Entrar em review ou em rollout é o que costuma virar assunto na reunião.
    var isNoteworthy: Bool {
        ["code review", "product review", "rollout"].contains(to.lowercased())
    }
}

extension [StatusChange] {

    /// Um card que andou duas vezes no período vira uma linha só, do primeiro
    /// status ao último. Sem isso, um card movido de Backlog para To Do e logo
    /// depois para In Progress ocuparia duas linhas dizendo quase a mesma coisa —
    /// aconteceu de verdade, com dois minutos de diferença.
    func collapsed() -> [StatusChange] {
        Dictionary(grouping: self, by: \.issueKey).values.compactMap { group -> StatusChange? in
            let ordered = group.sorted { $0.at < $1.at }
            guard let first = ordered.first, let last = ordered.last else { return nil }
            return StatusChange(issueKey: first.issueKey,
                                summary: first.summary,
                                assigneeId: first.assigneeId,
                                from: first.from,
                                to: last.to,
                                at: last.at,
                                authorName: last.authorName,
                                isFlagged: first.isFlagged,
                                steps: ordered.count,
                                hadSetback: ordered.contains { $0.direction == .backward })
        }
        .sorted { $0.at > $1.at }
    }

    /// Agrupa por responsável, na ordem em que a fila da daily usa as pessoas.
    func byAssignee() -> [String: [StatusChange]] {
        Dictionary(grouping: compactMap { change in
            change.assigneeId.map { (id: $0, change: change) }
        }, by: \.id).mapValues { $0.map(\.change).sorted { $0.at > $1.at } }
    }

    var advanced: Int { count { $0.direction == .forward } }
    /// Conta quem andou para trás em algum momento, não só quem terminou atrás.
    var regressed: Int { count { $0.direction == .backward || $0.hadSetback } }
    var enteredReview: Int { count { $0.to.lowercased().hasSuffix("review") } }

    /// "Blocked" é um status do board como os outros, mas fica fora da ordem do
    /// fluxo de propósito: um card bloqueado não avançou nem voltou, ele parou.
    /// Por isso é contado à parte, e não entra em `advanced` nem em `regressed`.
    var blocked: Int { count { $0.to.lowercased() == "blocked" } }

    /// Cards que se mexeram no período e estão com a flag levantada. É o que a
    /// daily precisa destravar: alguém mexeu nele e ele continua impedido.
    var flagged: Int { count(where: \.isFlagged) }
}
