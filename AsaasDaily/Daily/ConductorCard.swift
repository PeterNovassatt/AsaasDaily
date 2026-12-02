import SwiftUI

/// Quem conduz a daily hoje.
///
/// A escala do time vivia numa mensagem fixada no Slack, e todo dia alguém
/// precisava voltar lá para saber de quem era a vez. Esta é a resposta no lugar
/// onde a daily já acontece.
///
/// A troca chama "trocar" de propósito, e não "pular": pular existe na barra de
/// ferramentas e manda quem está falando para o fim da fila. Aqui ninguém perde
/// a vez — duas pessoas trocam de lugar, e quem faltou conduz na daily seguinte.
struct ConductorCard: View {
    let conductor: JiraPerson
    let next: JiraPerson?
    let onSwap: () -> Void

    @State private var isHoveringSwap = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            today
            if let next { upcoming(next) }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        // O cartão inteiro era pintado de azul, e no azul da lateral ele quase
        // sumia. A superfície normal destaca mais: o que marca o bloco é a borda
        // e o rótulo, não o preenchimento.
        .background(Atlas.card, in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Atlas.accent.opacity(0.35), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Conduz hoje: \(conductor.displayName)")
    }

    // MARK: Topo

    /// O rótulo e a troca dividem a linha. A troca é a ação mais rara do cartão —
    /// ocupava duas linhas em azul e era a primeira coisa que o olho pegava.
    private var header: some View {
        HStack(spacing: 6) {
            Text("CONDUZ HOJE")
                .scaledFont(size: 10, weight: .semibold)
                .tracking(0.6)
                .foregroundStyle(Atlas.accent)

            Spacer(minLength: 4)

            if let next { swapButton(next) }
        }
    }

    private func swapButton(_ next: JiraPerson) -> some View {
        Button(action: onSwap) {
            Image(systemName: "arrow.left.arrow.right")
                .scaledFont(size: 10, weight: .semibold)
                .foregroundStyle(isHoveringSwap ? Atlas.accent : Atlas.textTertiary)
                .frame(width: 22, height: 18)
                .background {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Atlas.accent.opacity(StatusPalette.fillOpacity))
                        .opacity(isHoveringSwap ? 1 : 0)
                }
        }
        .buttonStyle(.plain)
        .onHover { isHoveringSwap = $0 }
        .animation(.smooth(duration: 0.15), value: isHoveringSwap)
        .help("\(conductor.displayName) não veio? Troca com \(next.displayName), e \(conductor.displayName) conduz na próxima.")
        .accessibilityLabel("Trocar com \(next.displayName) por ausência")
    }

    // MARK: Hoje

    private var today: some View {
        HStack(spacing: 9) {
            Avatar(person: conductor, size: 32)
                .overlay {
                    Circle().strokeBorder(Atlas.accent.opacity(0.5), lineWidth: 1.5)
                }

            Text(conductor.displayName)
                .scaledFont(size: 16, weight: .semibold)
                .foregroundStyle(Atlas.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.top, 9)
    }

    // MARK: Depois

    /// "amanhã" só é verdade de segunda a quinta: na sexta a próxima daily é na
    /// segunda, e feriado quebra qualquer dia da semana. "Depois" não promete
    /// data nenhuma e nunca fica errado.
    private func upcoming(_ next: JiraPerson) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(Atlas.cardBorder)
                .frame(height: 1)
                .padding(.vertical, 9)

            HStack(spacing: 7) {
                Text("DEPOIS")
                    .scaledFont(size: 9, weight: .semibold)
                    .tracking(0.5)
                    .foregroundStyle(Atlas.textTertiary)

                Avatar(person: next, size: 18).opacity(0.85)

                Text(next.displayName)
                    .scaledFont(size: 12)
                    .foregroundStyle(Atlas.textSecondary)
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
        }
    }
}
