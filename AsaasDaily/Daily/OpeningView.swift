import SwiftUI

/// A tela de abertura: o que o board andou desde a última vez que o time se falou.
///
/// É a primeira coisa que o app mostra, antes de alguém começar a falar. A daily
/// não é sobre os cards abertos — são centenas —, é sobre os poucos que se
/// mexeram, e essa lista costuma caber numa tela.
struct OpeningView: View {
    let daily: DailyModel
    @Binding var window: ChangeWindow

    private var changes: [StatusChange] { daily.changes }

    /// As mudanças agrupadas por responsável, na ordem da fila da daily: quem vai
    /// falar primeiro aparece primeiro, para a leitura acompanhar a reunião.
    private var groups: [(person: JiraPerson, changes: [StatusChange])] {
        let byPerson = changes.byAssignee()
        return daily.participants.compactMap { participant in
            guard let theirs = byPerson[participant.person.id], !theirs.isEmpty else { return nil }
            return (participant.person, theirs)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                counters
                if changes.isEmpty { empty } else { list }
            }
            .padding(24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .task(id: "\(window.rawValue)·\(daily.hasBoards)") {
            await daily.loadChanges(window: window)
        }
    }

    // MARK: Topo

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Text("O que mudou desde a última daily")
                        .scaledFont(size: 24, weight: .semibold)
                        .foregroundStyle(Atlas.textPrimary)

                    if !changes.isEmpty {
                        Text("\(changes.count) \(changes.count == 1 ? "alteração" : "alterações")")
                            .scaledFont(size: 11, weight: .medium)
                            .foregroundStyle(Atlas.accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Atlas.accent.opacity(StatusPalette.fillOpacity),
                                        in: .capsule)
                    }
                }

                Text(subtitle)
                    .scaledFont(size: 13)
                    .foregroundStyle(Atlas.textSecondary)
            }

            Spacer(minLength: 16)

            Picker("Período", selection: $window) {
                ForEach(ChangeWindow.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            .help("De quando comparar")
        }
    }

    private var subtitle: String {
        var parts: [String] = []
        if let since = daily.changesSince {
            parts.append("desde \(since.formatted(.dateTime.weekday(.wide).day().month(.wide)))")
        }
        parts.append("\(daily.totalCount) \(daily.totalCount == 1 ? "pessoa" : "pessoas")")
        parts.append("\(daily.boardCardCount) cards no quadro")
        return parts.joined(separator: " · ")
    }

    private var counters: some View {
        HStack(spacing: 12) {
            ChangeCounter(value: changes.advanced, label: "avançaram", note: "no fluxo",
                          symbol: "arrow.right", tint: StatusPalette.accent("in progress"))
            ChangeCounter(value: changes.enteredReview, label: "entraram", note: "em review",
                          symbol: "chevron.left.forwardslash.chevron.right",
                          tint: StatusPalette.accent("code review"))
            ChangeCounter(value: changes.regressed, label: "voltou atrás", note: "atenção",
                          symbol: "arrow.down", tint: StatusPalette.trigger,
                          needsAttention: true)
            // A flag, e não um status "Blocked": é assim que o time sinaliza
            // impedimento, e o board deles nem tem essa coluna.
            ChangeCounter(value: changes.flagged + changes.blocked,
                          label: "impedidos", note: "com flag",
                          symbol: "flag.fill", tint: StatusPalette.blocked,
                          needsAttention: true)
        }
    }

    // MARK: Lista

    private var list: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(groups, id: \.person.id) { group in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Avatar(person: group.person, size: 22)
                        Text(group.person.displayName)
                            .scaledFont(size: 13, weight: .semibold)
                            .foregroundStyle(Atlas.textPrimary)
                    }
                    .padding(.bottom, 2)

                    ForEach(group.changes) { ChangeRow(change: $0) }
                }
            }
        }
    }

    @ViewBuilder
    private var empty: some View {
        if daily.isLoadingChanges {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Lendo o histórico do board…").foregroundStyle(Atlas.textSecondary)
            }
            .scaledFont(size: 13)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 40)
        } else {
            // Sem mudança nenhuma a daily não deixa de acontecer: ela só não tem
            // pauta vinda do board, e isso em si já é uma informação.
            ContentUnavailableView {
                Label("Nada se mexeu no período", systemImage: "pause.circle")
            } description: {
                Text("Nenhum card mudou de status desde o corte. A daily segue — só não há pauta vinda do quadro.")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        }
    }

}

/// Uma transição: de onde para onde, o card, e quando.
///
/// O destaque fica no que pede conversa — voltar atrás e bloquear —, não em cada
/// avanço: se tudo chamar atenção, nada chama.
struct ChangeRow: View {
    let change: StatusChange

    private var isBlocked: Bool { change.isFlagged || change.to.lowercased() == "blocked" }
    private var isSetback: Bool { change.direction == .backward || change.hadSetback }

    private var tint: Color? {
        if isBlocked { return StatusPalette.blocked }
        if isSetback { return StatusPalette.trigger }
        return nil
    }

    /// O que aconteceu de errado, quando aconteceu.
    ///
    /// Um card pode terminar o período adiante de onde começou e ainda assim ter
    /// voltado atrás no caminho — é o caso do review reprovado e refeito. Dizer
    /// "voltou para Code Review" nessa situação afirmaria algo que não ocorreu:
    /// o saldo foi de avanço, o recuo ficou no meio.
    private var setbackNote: String? {
        if change.isRoundTrip { return "Saiu e voltou para \(change.to)" }
        if change.direction == .backward { return "Voltou para \(change.to)" }
        if change.hadSetback { return "Voltou atrás no caminho" }
        return nil
    }

    var body: some View {
        HStack(spacing: 10) {
            StatusPill(status: change.from)

            // O card que saiu e voltou ao mesmo lugar ganha o símbolo de ida e
            // volta: a seta sozinha faria parecer que ele andou.
            Image(systemName: change.isRoundTrip ? "arrow.triangle.2.circlepath"
                                                 : (isSetback ? "arrow.down" : "arrow.right"))
                .scaledFont(size: 11, weight: .semibold)
                .foregroundStyle(isSetback ? StatusPalette.trigger : Atlas.textTertiary)

            StatusPill(status: change.to, isBlocked: change.to.lowercased() == "blocked")

            if change.isFlagged {
                Image(systemName: "flag.fill")
                    .scaledFont(size: 10)
                    .foregroundStyle(StatusPalette.blocked)
                    .help("Card com flag no Jira")
            }

            Text(change.summary)
                .scaledFont(size: 13)
                .foregroundStyle(Atlas.textPrimary)
                .lineLimit(1)

            Spacer(minLength: 8)

            if let note = setbackNote {
                Text(note)
                    .scaledFont(size: 11, weight: .medium)
                    .foregroundStyle(StatusPalette.trigger)
            }

            Text(change.issueKey)
                .scaledFont(size: 11, design: .monospaced)
                .foregroundStyle(Atlas.textTertiary)

            Text(moment)
                .scaledFont(size: 11, design: .monospaced)
                .foregroundStyle(Atlas.textTertiary)
                .frame(width: 92, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Atlas.card, in: .rect(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(tint?.opacity(0.5) ?? Atlas.cardBorder, lineWidth: 1)
        }
    }

    /// "hoje 09:03", "ontem 18:22", "sexta 17:40" — o dia da semana basta dentro
    /// da janela que a tela cobre, e lê mais rápido que uma data.
    private var moment: String {
        let calendar = Calendar.current
        let hour = change.at.formatted(.dateTime.hour().minute())
        if calendar.isDateInToday(change.at) { return "hoje \(hour)" }
        if calendar.isDateInYesterday(change.at) { return "ontem \(hour)" }
        return "\(change.at.formatted(.dateTime.weekday(.abbreviated))) \(hour)"
    }
}
