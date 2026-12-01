import SwiftUI

/// Preferências no padrão do sistema: abas, ⌘, para abrir.
struct SettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        TabView {
            AccountSettings(settings: settings)
                .tabItem { Label("Conta", systemImage: "person.crop.circle") }

            ProjectPicker(settings: settings)
                .tabItem { Label("Projetos", systemImage: "square.grid.2x2") }

            TeamPicker(settings: settings)
                .tabItem { Label("Time", systemImage: "person.3") }
        }
        .frame(width: 620, height: 540)
    }
}

// MARK: - Conta

private struct AccountSettings: View {
    @Bindable var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var isTesting = false
    @State private var isEditingToken = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                credentials
                connection
                daily
                about
            }
            .padding(16)
        }
        .settingsSurface()
        .onChange(of: settings.credentials.email) { _, _ in settings.save() }
        .onChange(of: settings.credentials.apiToken) { _, _ in settings.save() }
    }

    // MARK: Credenciais

    private var credentials: some View {
        SettingsSection("Credenciais do Jira Cloud", accessory: AnyView(authState)) {
            SettingsRow(label: "E-mail") {
                TextField("", text: $settings.credentials.email,
                          prompt: Text("nome@asaas.com.br"))
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.trailing)
                    .scaledFont(size: 12, design: .monospaced)
                    .foregroundStyle(Atlas.textSecondary)
            }

            RowDivider()

            SettingsRow(label: "API token") {
                if isEditingToken {
                    SecureField("", text: $settings.credentials.apiToken,
                                prompt: Text("Token gerado em id.atlassian.com"))
                        .textFieldStyle(.plain)
                        .multilineTextAlignment(.trailing)
                        .scaledFont(size: 12)
                        .onSubmit { isEditingToken = false }
                } else {
                    // O token não volta à tela depois de salvo: o que aparece é só
                    // a confirmação de que existe um.
                    SettingsValue(text: String(repeating: "•", count: 24))
                    Button("Editar") { isEditingToken = true }
                        .buttonStyle(.link)
                        .scaledFont(size: 12)
                }
            }

            RowDivider()

            SettingsRow(label: "Site do Jira") {
                Link(destination: settings.credentials.site) {
                    HStack(spacing: 4) {
                        SettingsValue(text: settings.credentials.site.host() ?? "—")
                        Image(systemName: "arrow.up.forward.square").scaledFont(size: 10)
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Atlas.accent)
            }
        }
    }

    @ViewBuilder
    private var authState: some View {
        Text(settings.credentials.isComplete ? "autenticação ativa" : "falta credencial")
            .scaledFont(size: 10, weight: .medium)
            .foregroundStyle(settings.credentials.isComplete ? Atlas.accent : StatusPalette.trigger)
    }

    // MARK: Conexão

    private var connection: some View {
        SettingsSection("Estado da conexão") {
            HStack(spacing: 12) {
                badge

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .scaledFont(size: 13, weight: .semibold)
                        .foregroundStyle(Atlas.textPrimary)
                    Text(detail)
                        .scaledFont(size: 11)
                        .foregroundStyle(Atlas.textTertiary)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                Button {
                    Task { await test() }
                } label: {
                    Label("Testar conexão", systemImage: "arrow.triangle.2.circlepath")
                        .scaledFont(size: 12)
                }
                .disabled(!settings.credentials.isComplete || isTesting)

                if isTesting { ProgressView().controlSize(.small) }
            }
            .padding(12)
        }
    }

    /// As iniciais de quem está conectado, com um sinal do estado por cima. O
    /// sinal é a resposta rápida; o texto ao lado é o detalhe.
    private var badge: some View {
        let state = settings.connection
        let tint = state.isOK ? StatusPalette.accent("in progress")
            : (state.failure == nil ? Atlas.textTertiary : StatusPalette.blocked)

        return ZStack(alignment: .bottomTrailing) {
            Circle()
                .fill(Atlas.accent.opacity(StatusPalette.fillOpacity))
                .frame(width: 36, height: 36)
                .overlay {
                    Text(initials)
                        .scaledFont(size: 12, weight: .semibold)
                        .foregroundStyle(Atlas.accent)
                }

            Image(systemName: state.isOK ? "checkmark.circle.fill"
                                         : (state.failure == nil ? "questionmark.circle.fill"
                                                                 : "exclamationmark.circle.fill"))
                .scaledFont(size: 12)
                .foregroundStyle(tint)
                .background(Atlas.card, in: .circle)
        }
    }

    private var initials: String {
        let name = settings.connection.accountName ?? settings.credentials.email
        let words = name.split(whereSeparator: { " .@".contains($0) }).prefix(2)
        let letters = words.compactMap { $0.first.map(String.init) }.joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }

    private var title: String {
        if let name = settings.connection.accountName { return "Conectado como \(name)" }
        if settings.connection.failure != nil { return "Sem conexão com o Jira" }
        return "Ainda não verificado"
    }

    private var detail: String {
        if let failure = settings.connection.failure { return failure }

        var parts: [String] = []
        if let count = settings.connection.projectCount {
            parts.append("\(count) \(count == 1 ? "projeto visível" : "projetos visíveis")")
        }
        if let when = settings.connection.checkedDescription { parts.append(when) }
        return parts.isEmpty ? "Toque em testar para conferir o acesso." :
            parts.joined(separator: " · ")
    }

    private func test() async {
        isTesting = true
        defer { isTesting = false }

        let client = JiraClient(credentials: settings.credentials)
        let check = await client.verify()

        guard case .ok(let name) = check else {
            settings.connection = ConnectionState(accountName: nil,
                                                  projectCount: nil,
                                                  checkedAt: .now,
                                                  failure: check.message)
            return
        }

        settings.connection = ConnectionState(accountName: name,
                                              projectCount: await client.projects().count,
                                              checkedAt: .now,
                                              failure: nil)
    }

    // MARK: Na daily

    private var daily: some View {
        SettingsSection("Na daily") {
            SettingsRow(label: "Frases para quem está sem pauta") {
                Toggle("", isOn: $settings.quipsEnabled)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .controlSize(.small)
            }

            RowDivider()

            HStack(spacing: 8) {
                Image(systemName: "quote.opening")
                    .scaledFont(size: 11)
                    .foregroundStyle(Atlas.textTertiary)
                Text(example)
                    .scaledFont(size: 11)
                    .foregroundStyle(Atlas.textTertiary)
                    .italic()
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
        }
    }

    /// Um exemplo real, do mesmo catálogo que a tela usa: assim a escolha é feita
    /// vendo o tom, e não imaginando.
    private var example: String {
        guard settings.quipsEnabled else {
            return "A linha aparece sem complemento: \"Sem cards em review ou em progresso\"."
        }
        let quip = Quip.line(personId: settings.people.first?.id ?? "exemplo",
                             projectKeys: settings.projectKeys)
        return "Sem cards em review ou em progresso (\(quip))"
    }

    // MARK: Sobre

    private var about: some View {
        SettingsSection("Sobre") {
            SettingsRow(label: "Versão do aplicativo") {
                HStack(spacing: 6) {
                    SettingsValue(text: "AsaasDaily \(AppBuild.version)", isMonospaced: false)
                    Text("Build \(AppBuild.build)")
                        .scaledFont(size: 10, design: .monospaced)
                        .foregroundStyle(Atlas.textTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Atlas.hover, in: .rect(cornerRadius: 4))
                }
            }

            RowDivider()

            SettingsRow(label: "Repositório e notas da versão") {
                Link(destination: AppBuild.repository) {
                    HStack(spacing: 4) {
                        Text("Ver no GitHub").scaledFont(size: 12)
                        Image(systemName: "arrow.up.forward.square").scaledFont(size: 10)
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Atlas.accent)
            }

            RowDivider()

            SettingsRow(label: "Refazer configuração…", isDestructive: true) {
                Button {
                    // O wizard vive na janela principal; as preferências saem da
                    // frente para ele não abrir atrás desta janela.
                    settings.sheet = .setup
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Text("Reiniciar wizard inicial").scaledFont(size: 12)
                        Image(systemName: "chevron.right").scaledFont(size: 10)
                    }
                    .foregroundStyle(Atlas.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
