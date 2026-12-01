import SwiftUI

/// Quem conduz a daily hoje.
///
/// A escala do time vivia numa mensagem fixada no Slack, e todo dia alguém
/// precisava voltar lá para saber de quem era a vez. Esta é a resposta no lugar
/// onde a daily já acontece.
///
/// A ação chama "Trocar com <próximo>" de propósito, e não "pular": pular existe
/// na barra de ferramentas e manda quem está falando para o fim da fila. Aqui
/// ninguém perde a vez — duas pessoas trocam de lugar, e quem faltou conduz na
/// daily seguinte.
struct ConductorCard: View {
    let conductor: JiraPerson
    let next: JiraPerson?
    let onSwap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONDUZ HOJE")
                .scaledFont(size: 10, weight: .semibold)
                .foregroundStyle(Atlas.accent)
                .tracking(0.6)

            HStack(spacing: 8) {
                Avatar(person: conductor, size: 26)
                Text(conductor.displayName)
                    .scaledFont(size: 15, weight: .semibold)
                    .foregroundStyle(Atlas.textPrimary)
                    .lineLimit(1)
            }

            if let next {
                Text("amanhã \(next.displayName)")
                    .scaledFont(size: 11)
                    .foregroundStyle(Atlas.textTertiary)
                    .lineLimit(1)

                Button(action: onSwap) {
                    Text("Ausente hoje? Trocar com \(next.displayName)")
                        .scaledFont(size: 11, weight: .medium)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.link)
                .help("As duas trocam de lugar: \(conductor.displayName) conduz na próxima daily")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Atlas.accent.opacity(StatusPalette.fillOpacity), in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Atlas.accent.opacity(0.35), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Conduz hoje: \(conductor.displayName)")
    }
}
