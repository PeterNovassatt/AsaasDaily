import SwiftUI

/// A tela do fim: o que a daily foi, em três números, e o texto pronto para quem
/// faltou.
///
/// Antes a rodada acabava num aviso de "todo mundo falou" e a reunião terminava
/// sem registro nenhum. Os números já estavam todos no app — faltava mostrá-los
/// no único momento em que o time inteiro ainda está olhando.
struct SummaryStage: View {
    let summary: DailySummary
    /// Projetado na sala ou dentro da janela. Muda o que sai da frente: na
    /// projeção existe uma saída, na janela não há de onde sair.
    var isPresenting = false
    var onRestart: () -> Void = {}
    var onExit: () -> Void = {}

    @State private var copied = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            Image(systemName: "checkmark")
                .scaledFont(size: 26, weight: .medium)
                .foregroundStyle(Atlas.accent)
                .frame(width: 66, height: 66)
                .overlay { Circle().strokeBorder(Atlas.accent.opacity(0.5), lineWidth: 2) }

            Text("Daily encerrada")
                .scaledFont(size: 44, weight: .semibold)
                .foregroundStyle(Atlas.textPrimary)
                .padding(.top, 22)

            Text(summary.headline)
                .scaledFont(size: 17)
                .foregroundStyle(Atlas.textSecondary)
                .padding(.top, 6)

            numbers
                .padding(.top, 44)

            actions
                .padding(.top, 44)

            if isPresenting {
                Button("esc para sair", action: onExit)
                    .buttonStyle(.plain)
                    .scaledFont(.caption)
                    .foregroundStyle(Atlas.textTertiary)
                    .keyboardShortcut(.cancelAction)
                    .padding(.top, 18)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            MeshGradient(width: 3, height: 3, points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.5, 0.5], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ], colors: [
                Atlas.accent.opacity(0.16), Atlas.accent.opacity(0.08), Atlas.accent.opacity(0.12),
                Atlas.accent.opacity(0.05), .clear, .clear,
                .clear, .clear, Atlas.accent.opacity(0.07)
            ])
            .background(Atlas.window)
            .ignoresSafeArea()
        }
    }

    /// Três números, não sete: no fim da reunião ninguém lê uma tabela. Os que
    /// ficaram são os que mudam o que alguém faz a seguir.
    private var numbers: some View {
        HStack(alignment: .top, spacing: 64) {
            Number(value: summary.advanced, label: "cards andaram",
                   tint: StatusPalette.accent("in progress"))
            Number(value: summary.regressed, label: "voltaram atrás",
                   tint: StatusPalette.blocked)
            Number(value: summary.enteredReview, label: "entraram em review",
                   tint: StatusPalette.accent("code review"))
        }
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(summary.text, forType: .string)
                withAnimation(.smooth) { copied = true }
            } label: {
                Label(copied ? "Resumo copiado" : "Copiar resumo",
                      systemImage: copied ? "checkmark" : "doc.on.doc")
                    .scaledFont(size: 13)
                    .frame(minWidth: 130)
            }
            .controlSize(.large)
            .help("Copia o texto do resumo para colar no canal do time")

            Button(action: onRestart) {
                Text("Nova rodada")
                    .scaledFont(size: 13, weight: .semibold)
                    .frame(minWidth: 90)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private struct Number: View {
        let value: Int
        let label: String
        let tint: Color

        var body: some View {
            VStack(spacing: 6) {
                Text(value, format: .number)
                    .scaledFont(size: 52, weight: .semibold)
                    .foregroundStyle(value == 0 ? Atlas.textTertiary : tint)
                    .monospacedDigit()
                    .contentTransition(.numericText())

                Text(label.uppercased())
                    .scaledFont(size: 11, weight: .medium)
                    .kerning(0.8)
                    .foregroundStyle(Atlas.textSecondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(value) \(label)")
        }
    }
}
