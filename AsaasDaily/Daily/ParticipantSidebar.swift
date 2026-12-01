import SwiftUI

/// Barra lateral no padrão do sistema: quem fala agora, quem vem depois e quem já
/// falou. A seleção é livre — dá para espiar os cards de qualquer pessoa sem mexer
/// na rodada.
struct ParticipantSidebar: View {
    let daily: DailyModel
    let settings: AppSettings
    @Binding var selection: Participant.ID?
    let onStart: () -> Void

    var body: some View {
        List(selection: $selection) {
            if let speaker = daily.speaker {
                Section("Falando agora") {
                    Row(participant: speaker, isSpeaking: true)
                }
            }

            if !upcoming.isEmpty {
                Section("A seguir") {
                    ForEach(upcoming) { Row(participant: $0) }
                }
            }

            if !finished.isEmpty {
                Section("Já falaram") {
                    ForEach(finished) { Row(participant: $0) }
                }
            }
        }
        .listStyle(.sidebar)
        // Antes de a daily começar, o topo responde de quem é a vez de conduzir e
        // o rodapé oferece a única ação que importa nesse momento.
        .safeAreaInset(edge: .top) { conductor }
        .safeAreaInset(edge: .bottom) { starter }
        // A lista do sistema traz o próprio fundo; escondê-lo é o que deixa a
        // superfície do Atlas aparecer sem cobrir a seleção nem o foco.
        .scrollContentBackground(.hidden)
        .background(Atlas.sidebar)
        .navigationSplitViewColumnWidth(min: 220, ideal: 260, max: 320)
    }

    @ViewBuilder
    private var conductor: some View {
        if daily.isOpening, let person = settings.conductor {
            ConductorCard(conductor: person,
                          next: settings.nextConductor,
                          onSwap: { withAnimation(.smooth) { settings.skipConductor() } })
                .padding(.horizontal, 10)
                .padding(.top, 10)
        }
    }

    @ViewBuilder
    private var starter: some View {
        if daily.isOpening && !daily.participants.isEmpty {
            Button(action: onStart) {
                Label("Iniciar daily", systemImage: "play.fill")
                    .scaledFont(size: 13, weight: .semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.space, modifiers: [])
            .padding(10)
        }
    }

    private var upcoming: [Participant] {
        daily.participants.filter { !$0.hasTalked && $0.id != daily.speaker?.id }
    }

    private var finished: [Participant] {
        daily.participants.filter { $0.hasTalked && $0.id != daily.speaker?.id }
    }

    private struct Row: View {
        let participant: Participant
        var isSpeaking = false

        var body: some View {
            HStack(spacing: 8) {
                Avatar(person: participant.person, size: 22)

                Text(participant.name)
                    .lineLimit(1)

                Spacer(minLength: 4)

                if participant.hasTalked {
                    Image(systemName: "checkmark")
                        .scaledFont(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Counter(value: participant.flaggedCards.count, color: Color.red)
                    Counter(value: participant.codeReviewCards.count,
                            color: StatusPalette.accent("code review"))
                    Counter(value: participant.inProgressCards.count,
                            color: StatusPalette.accent("in progress"))
                }
            }
            .tag(participant.id)
            .badge(isSpeaking ? Text("") : nil)
        }

        private struct Counter: View {
            let value: Int
            let color: Color

            var body: some View {
                if value > 0 {
                    Text("\(value)")
                        .scaledFont(.caption2, weight: .semibold)
                        .foregroundStyle(color)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }
        }
    }
}
