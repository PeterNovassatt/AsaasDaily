import SwiftUI

/// O nome de um status, na cor dele.
///
/// O preenchimento fica em 12% para a pílula se separar do fundo sem disputar
/// atenção com o texto do card ao lado. Borda só em bloqueado, que é o único
/// estado desta tela que pede ação de alguém.
struct StatusPill: View {
    let status: String
    var isBlocked = false

    private var tint: Color {
        isBlocked ? StatusPalette.blocked : StatusPalette.accent(status)
    }

    var body: some View {
        HStack(spacing: 4) {
            if isBlocked {
                Image(systemName: "flag.fill").scaledFont(size: 9)
            }
            Text(status)
        }
        .scaledFont(size: 11, weight: .medium)
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(tint.opacity(StatusPalette.fillOpacity), in: .rect(cornerRadius: 6))
        .overlay {
            if isBlocked {
                RoundedRectangle(cornerRadius: 6).strokeBorder(tint, lineWidth: 1)
            }
        }
    }
}

/// Um dos quatro números do topo da abertura: quanto andou, quanto entrou em
/// review, quanto voltou atrás e quanto parou.
struct ChangeCounter: View {
    let value: Int
    let label: String
    /// Qualifica o número sem precisar de uma segunda linha: "12 avançaram **no fluxo**".
    let note: String
    let symbol: String
    let tint: Color
    /// Destaca o cartão inteiro. Reservado ao que precisa de alguém: recuo e bloqueio.
    var needsAttention = false

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(value, format: .number)
                    .scaledFont(size: 26, weight: .semibold)
                    .foregroundStyle(value == 0 ? Atlas.textTertiary : tint)
                    .contentTransition(.numericText())

                HStack(spacing: 4) {
                    Text(label).foregroundStyle(Atlas.textSecondary)
                    Text(note).foregroundStyle(Atlas.textTertiary)
                }
                .scaledFont(size: 11, weight: .medium)
            }

            Spacer(minLength: 8)

            Image(systemName: symbol)
                .scaledFont(size: 13, weight: .semibold)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(StatusPalette.fillOpacity), in: .rect(cornerRadius: 8))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Atlas.card, in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(needsAttention && value > 0 ? tint.opacity(0.5) : Atlas.cardBorder,
                              lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label) \(note)")
    }
}
