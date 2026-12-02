import SwiftUI

/// Seleção de projetos e de participantes. São os mesmos controles nas preferências e no
/// setup inicial — quem já passou pelo setup reencontra a tela que conhece em ⌘,.

struct ProjectPicker: View {
    @Bindable var settings: AppSettings

    @State private var projects: [JiraProject] = []
    @State private var search = ""
    @State private var isLoading = false

    /// Com algumas centenas de projetos, quem já está marcado precisa ficar à vista —
    /// senão a pessoa não consegue conferir o que escolheu sem rolar a lista inteira.
    private var filtered: [JiraProject] {
        let matching = search.isEmpty ? projects : projects.filter {
            $0.key.localizedCaseInsensitiveContains(search)
                || $0.name.localizedCaseInsensitiveContains(search)
        }
        let selected = Set(settings.projectKeys)
        return matching.sorted { lhs, rhs in
            let left = selected.contains(lhs.key), right = selected.contains(rhs.key)
            return left == right ? lhs.key < rhs.key : left
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Buscar projeto", text: $search)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)

            Divider()

            List {
                ForEach(filtered) { project in
                    Toggle(isOn: binding(for: project)) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(project.key).scaledFont(.body, weight: .medium)
                            Text(project.name)
                                .scaledFont(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .overlay {
                if isLoading { ProgressView() }
                else if projects.isEmpty {
                    ContentUnavailableView("Nenhum projeto", systemImage: "square.grid.2x2",
                                           description: Text("Confira o e-mail e o token do Jira."))
                }
            }

            Divider()

            HStack {
                Text("\(settings.projectKeys.count) selecionados")
                    .scaledFont(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Recarregar") { Task { await load() } }
                    .disabled(isLoading)
            }
            .padding(10)
        }
        .settingsSurface()
        .task { await load() }
    }

    private func binding(for project: JiraProject) -> Binding<Bool> {
        Binding(
            get: { settings.projectKeys.contains(project.key) },
            set: { isOn in
                if isOn { settings.projectKeys.append(project.key) }
                else { settings.projectKeys.removeAll { $0 == project.key } }
                settings.save()
            }
        )
    }

    private func load() async {
        guard settings.credentials.isComplete, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        projects = await JiraClient(credentials: settings.credentials).projects()
    }
}

/// O time da daily: quem fala, como é chamado e em que ordem conduz.
///
/// A aba decide três coisas, e elas são independentes. Entrar na daily é o
/// interruptor à direita. Conduzir é o botão do megafone, que só faz sentido
/// para quem fala — por isso ele apaga junto. E a posição na escala é a ordem
/// da lista, que se arrasta pelo punho à esquerda.
struct TeamPicker: View {
    @Bindable var settings: AppSettings

    /// No setup a lista começa vazia e buscar é o passo seguinte; nas preferências o
    /// time já está salvo e buscar de novo é opcional.
    var loadsAutomatically = false

    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 0) {
            explanation

            List {
                ForEach($settings.people) { $person in
                    TeamRow(person: $person,
                            place: place(of: person),
                            isConductingToday: person.id == settings.conductor?.id)
                }
                .onMove { source, destination in
                    settings.people.move(fromOffsets: source, toOffset: destination)
                    settings.save()
                }
            }
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .overlay {
                if isLoading { ProgressView() }
                else if settings.people.isEmpty { empty }
            }

            footer
        }
        .settingsSurface()
        .onChange(of: settings.people) { _, _ in settings.save() }
        .task {
            guard loadsAutomatically, settings.people.isEmpty else { return }
            await load()
        }
    }

    /// A posição na escala. Quem não conduz não tem posição: a linha mostra um
    /// traço, para a vaga existir sem entrar na conta.
    private func place(of person: JiraPerson) -> Int? {
        settings.conductorOrder.firstIndex(of: person.id).map { $0 + 1 }
    }

    // MARK: Moldura

    private var explanation: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "info.circle")
                .scaledFont(size: 11)
                .foregroundStyle(Atlas.textTertiary)
            Text("A busca traz quem é responsável por um card em aberto nos projetos escolhidos. A ordem desta lista é a escala de condução.")
                .scaledFont(size: 11)
                .foregroundStyle(Atlas.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Atlas.card)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Atlas.cardBorder).frame(height: 1)
        }
    }

    private var empty: some View {
        ContentUnavailableView {
            Label("Nenhum participante", systemImage: "person.3")
        } description: {
            Text("A busca traz quem está como responsável por um card em aberto nos projetos selecionados. Se a lista vier vazia, nenhum card desses projetos tem responsável atribuído.")
        }
    }

    /// As duas contagens que a tela decide, lado a lado. Quem fala e quem conduz
    /// quase nunca são o mesmo número, e ver os dois juntos é o que mostra isso.
    private var footer: some View {
        HStack(spacing: 14) {
            tally(settings.selectedPeople.count, "na daily", symbol: "person.2.wave.2")
            tally(settings.conductorOrder.count, "no rodízio", symbol: "megaphone")

            Spacer(minLength: 8)

            if isLoading { ProgressView().controlSize(.small) }
            Button("Buscar do Jira") { Task { await load() } }
                .disabled(settings.projectKeys.isEmpty || isLoading)
                .help("Procura responsáveis nos projetos escolhidos. Apelidos, ordem e marcações são preservados.")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Atlas.card)
        .overlay(alignment: .top) {
            Rectangle().fill(Atlas.cardBorder).frame(height: 1)
        }
    }

    private func tally(_ value: Int, _ label: String, symbol: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .scaledFont(size: 10)
                .foregroundStyle(Atlas.textTertiary)
            Text("\(value)")
                .scaledFont(size: 12, weight: .semibold)
                .foregroundStyle(Atlas.textPrimary)
                .contentTransition(.numericText())
            Text(label)
                .scaledFont(size: 11)
                .foregroundStyle(Atlas.textTertiary)
        }
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        let client = JiraClient(credentials: settings.credentials)
        let boards = await client.boards(projectKeys: settings.projectKeys)
        let found = await client.assignees(boards: boards)

        settings.people = settings.people.merged(withFound: found)
        settings.save()
    }
}

/// Uma pessoa na lista do time.
private struct TeamRow: View {
    @Binding var person: JiraPerson
    let place: Int?
    let isConductingToday: Bool

    @FocusState private var isEditingNickname: Bool
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 10) {
            handle
            position
            Avatar(person: person, size: 28).opacity(person.isSelected ? 1 : 0.5)

            VStack(alignment: .leading, spacing: 2) {
                name
                nickname
            }

            Spacer(minLength: 8)

            conductorToggle

            Toggle("", isOn: $person.isSelected)
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.mini)
                .help(person.isSelected ? "Fala na daily" : "Fora da daily")
        }
        .padding(.vertical, 3)
        .contentShape(.rect)
        .onHover { isHovering = $0 }
        .contextMenu {
            Toggle("Fala na daily", isOn: $person.isSelected)
            Toggle("Entra no rodízio de condução", isOn: conducts)
        }
    }

    /// O punho de arrastar. Só aparece sob o cursor: a lista inteira ganharia um
    /// risco vertical de ícones repetidos se ele ficasse sempre à vista.
    private var handle: some View {
        Image(systemName: "line.3.horizontal")
            .scaledFont(size: 10)
            .foregroundStyle(Atlas.textTertiary)
            .opacity(isHovering ? 1 : 0)
            .frame(width: 12)
            .help("Arraste para mudar a ordem da condução")
            .accessibilityHidden(true)
    }

    private var position: some View {
        Text(place.map(String.init) ?? "–")
            .scaledFont(size: 11, weight: place == nil ? .regular : .semibold,
                        design: .monospaced)
            .foregroundStyle(place == nil ? Atlas.textTertiary : Atlas.textSecondary)
            .frame(width: 18, alignment: .trailing)
            .accessibilityLabel(place.map { "posição \($0) na condução" } ?? "fora do rodízio")
    }

    private var name: some View {
        HStack(spacing: 6) {
            Text(person.name)
                .scaledFont(size: 13, weight: .medium)
                .foregroundStyle(person.isSelected ? Atlas.textPrimary : Atlas.textTertiary)
                .lineLimit(1)

            if isConductingToday {
                Text("CONDUZ HOJE")
                    .scaledFont(size: 9, weight: .semibold)
                    .tracking(0.5)
                    .foregroundStyle(Atlas.accent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Atlas.accent.opacity(StatusPalette.fillOpacity), in: .capsule)
            }
        }
    }

    /// O apelido é o nome que o time usa de verdade. Era um campo sem moldura no
    /// meio da linha, indistinguível de legenda: ninguém descobria que dava para
    /// editar. Agora ele se acende ao passar o cursor e ganha caixa ao receber o
    /// foco — o resto do tempo continua discreto.
    private var nickname: some View {
        TextField("", text: Binding(
            get: { person.nickname ?? "" },
            set: { person.nickname = $0.isEmpty ? nil : $0 }
        ), prompt: Text("apelido").foregroundStyle(Atlas.textTertiary))
            .textFieldStyle(.plain)
            .focused($isEditingNickname)
            .scaledFont(size: 11)
            .foregroundStyle(Atlas.textSecondary)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background {
                RoundedRectangle(cornerRadius: 5)
                    .fill(isEditingNickname ? Atlas.card : Atlas.hover)
                    .opacity(isEditingNickname || isHovering ? 1 : 0)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .strokeBorder(Atlas.accent, lineWidth: 1)
                    .opacity(isEditingNickname ? 1 : 0)
            }
            .padding(.leading, -5)
            .animation(.smooth(duration: 0.15), value: isHovering)
            .animation(.smooth(duration: 0.15), value: isEditingNickname)
            .accessibilityLabel("Apelido de \(person.name)")
    }

    /// Participar da daily e conduzi-la são coisas diferentes: quem entrou no time
    /// esta semana fala, mas ainda não puxa a reunião. Era um item escondido no
    /// menu de contexto — ninguém clica com o botão direito numa lista de
    /// preferências, então a marcação existia sem ser encontrada.
    private var conductorToggle: some View {
        Button {
            conducts.wrappedValue.toggle()
        } label: {
            Image(systemName: person.isConductor ? "megaphone.fill" : "megaphone")
                .scaledFont(size: 12)
                .foregroundStyle(person.isConductor && person.isSelected
                                 ? Atlas.accent : Atlas.textTertiary)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 24, height: 22)
                .background {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Atlas.accent.opacity(StatusPalette.fillOpacity))
                        .opacity(person.isConductor && person.isSelected ? 1 : 0)
                }
        }
        .buttonStyle(.plain)
        // Quem não fala na daily não tem como conduzi-la. O botão apaga junto
        // para a escala não prometer uma vez que nunca vai chegar.
        .disabled(!person.isSelected)
        .opacity(person.isSelected ? 1 : 0.4)
        .help(person.isConductor ? "Entra no rodízio de condução"
                                 : "Fora do rodízio de condução")
    }

    private var conducts: Binding<Bool> {
        Binding(get: { person.isConductor }, set: { person.conducts = $0 })
    }
}
