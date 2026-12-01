import SwiftUI

/// As peças das preferências, no Atlas.
///
/// A janela e a barra de abas continuam do macOS — é o que faz ⌘, abrir onde
/// todo mundo espera. O que está aqui é só o conteúdo, que antes vinha do `Form`
/// agrupado do sistema e destoava do resto do app depois que ele ganhou
/// superfície própria.

/// Um bloco com título, como "CREDENCIAIS DO JIRA CLOUD".
struct SettingsSection<Content: View>: View {
    let title: String
    /// Um complemento à direita do título: estado, contagem, um atalho.
    var accessory: AnyView?
    @ViewBuilder var content: Content

    init(_ title: String,
         accessory: AnyView? = nil,
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.accessory = accessory
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title.uppercased())
                    .scaledFont(size: 10, weight: .semibold)
                    .tracking(0.6)
                    .foregroundStyle(Atlas.textTertiary)
                Spacer()
                accessory
            }
            .padding(.horizontal, 2)

            VStack(spacing: 0) { content }
                .background(Atlas.card, in: .rect(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Atlas.cardBorder, lineWidth: 1)
                }
        }
    }
}

/// Uma linha dentro de um bloco: rótulo à esquerda, valor ou controle à direita.
struct SettingsRow<Trailing: View>: View {
    let label: String
    var isDestructive = false
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .scaledFont(size: 13)
                .foregroundStyle(isDestructive ? StatusPalette.blocked : Atlas.textPrimary)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
    }
}

/// O separador entre linhas do mesmo bloco. Recuado à esquerda para a linha não
/// parecer cortada na borda do cartão.
struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(Atlas.cardBorder)
            .frame(height: 1)
            .padding(.leading, 12)
    }
}

/// Valor que não se edita: o site do Jira, a versão, o build.
struct SettingsValue: View {
    let text: String
    var isMonospaced = true

    var body: some View {
        Text(text)
            .scaledFont(size: 12, design: isMonospaced ? .monospaced : .default)
            .foregroundStyle(Atlas.textSecondary)
            .textSelection(.enabled)
    }
}

extension View {
    /// O fundo das três abas. Aplicado na aba, e não na janela, porque a janela de
    /// preferências é do sistema.
    func settingsSurface() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Atlas.window)
    }
}
