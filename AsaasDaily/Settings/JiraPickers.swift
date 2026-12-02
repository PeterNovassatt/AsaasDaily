import SwiftUI

/// Seleção de projetos e de participantes. São os mesmos controles nas preferências e no
/// setup inicial — quem já passou pelo setup reencontra a tela que conhece em ⌘,.

/// Os projetos do Jira que alimentam a daily.
///
/// São algumas centenas, e por muito tempo chegavam numa lista única, ordenada
/// pela chave, com os escolhidos empurrados para o topo e a busca solta acima.
/// Duas coisas consertam isso: o que já está escolhido sai da lista e vira um
/// bloco próprio, que cabe na tela inteira sem rolagem; e o que sobra se separa
/// pela categoria que o próprio Jira já dá.
struct ProjectPicker: View {
    @Bindable var settings: AppSettings

    @State private var projects: [JiraProject] = []
    @State private var search = ""
    @State private var isLoading = false
    @FocusState private var isSearching: Bool

    private var selected: [JiraProject] {
        let keys = Set(settings.projectKeys)
        return projects.filter { keys.contains($0.key) }.sorted { $0.key < $1.key }
    }

    /// O que a busca deixa passar, já sem os escolhidos: eles estão logo acima e
    /// repeti-los aqui faria a mesma linha aparecer duas vezes na tela.
    private var available: [JiraProject] {
        let keys = Set(settings.projectKeys)
        return projects.filter { project in
            guard !keys.contains(project.key) else { return false }
            guard !search.isEmpty else { return true }
            return project.key.localizedCaseInsensitiveContains(search)
                || project.name.localizedCaseInsensitiveContains(search)
        }
    }

    /// Agrupado pela categoria do Jira, em ordem alfabética, com os sem categoria
    /// por último. Se nenhuma categoria estiver preenchida na instância, o
    /// agrupamento não acontece: um cabeçalho único sobre a lista inteira não
    /// diria nada.
    private var groups: [(name: String?, projects: [JiraProject])] {
        let byCategory = Dictionary(grouping: available) { $0.category }
        guard byCategory.count > 1 || byCategory.keys.first.flatMap({ $0 }) != nil else {
            return [(nil, available.sorted { $0.key < $1.key })]
        }
        return byCategory
            .map { (name: $0.key, projects: $0.value.sorted { $0.key < $1.key }) }
            .sorted { lhs, rhs in
                switch (lhs.name, rhs.name) {
                case (nil, _): false
                case (_, nil): true
                case let (left?, right?): left.localizedStandardCompare(right) == .orderedAscending
                }
            }
    }

    var body: some View {
        VStack(spacing: 0) {
            searchField
            chosen

            List {
                ForEach(groups, id: \.name) { group in
                    Section {
                        ForEach(group.projects) { project in
                            ProjectRow(project: project, isOn: binding(for: project))
                        }
                    } header: {
                        if let name = group.name {
                            Text(name)
                                .scaledFont(size: 10, weight: .semibold)
                                .tracking(0.5)
                                .foregroundStyle(Atlas.textTertiary)
                        }
                    }
                }
            }
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .overlay { status }

            footer
        }
        .settingsSurface()
        .task { await load() }
    }

    // MARK: Busca

    /// O campo estava solto no topo, sem moldura, encostado na lista: parecia
    /// texto da tela até alguém clicar nele por acaso.
    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .scaledFont(size: 11)
                .foregroundStyle(Atlas.textTertiary)

            TextField("", text: $search,
                      prompt: Text("Buscar por chave ou nome")
                          .foregroundStyle(Atlas.textTertiary))
                .textFieldStyle(.plain)
                .focused($isSearching)
                .scaledFont(size: 12)
                .foregroundStyle(Atlas.textPrimary)
                .onSubmit { isSearching = false }

            if !search.isEmpty {
                Button {
                    search = ""
                    isSearching = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .scaledFont(size: 11)
                        .foregroundStyle(Atlas.textTertiary)
                }
                .buttonStyle(.plain)
                .help("Limpar a busca")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Atlas.card, in: .rect(cornerRadius: 7))
        .overlay {
            RoundedRectangle(cornerRadius: 7)
                .strokeBorder(isSearching ? Atlas.accent : Atlas.cardBorder, lineWidth: 1)
        }
        .animation(.smooth(duration: 0.15), value: isSearching)
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    // MARK: Escolhidos

    /// Quem já foi escolhido fica à vista e sai com um clique. Antes era preciso
    /// achar a linha de novo no meio das centenas para desmarcá-la.
    @ViewBuilder
    private var chosen: some View {
        if !selected.isEmpty {
            VStack(alignment: .leading, spacing: 7) {
                Text("NA DAILY")
                    .scaledFont(size: 10, weight: .semibold)
                    .tracking(0.6)
                    .foregroundStyle(Atlas.textTertiary)

                FlowLayout(spacing: 6) {
                    ForEach(selected) { project in
                        ProjectChip(project: project) {
                            withAnimation(.smooth(duration: 0.2)) {
                                binding(for: project).wrappedValue = false
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }

    // MARK: Moldura

    @ViewBuilder
    private var status: some View {
        if isLoading && projects.isEmpty {
            ProgressView()
        } else if projects.isEmpty {
            ContentUnavailableView("Nenhum projeto", systemImage: "square.grid.2x2",
                                   description: Text("Confira o e-mail e o token do Jira."))
        } else if available.isEmpty && !search.isEmpty {
            ContentUnavailableView.search(text: search)
        } else if available.isEmpty {
            ContentUnavailableView("Todos escolhidos", systemImage: "checkmark.circle",
                                   description: Text("Os \(projects.count) projetos visíveis já estão na daily."))
        }
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Image(systemName: "square.grid.2x2")
                .scaledFont(size: 10)
                .foregroundStyle(Atlas.textTertiary)
            Text("\(settings.projectKeys.count)")
                .scaledFont(size: 12, weight: .semibold)
                .foregroundStyle(Atlas.textPrimary)
                .contentTransition(.numericText())
            Text(settings.projectKeys.count == 1 ? "projeto na daily" : "projetos na daily")
                .scaledFont(size: 11)
                .foregroundStyle(Atlas.textTertiary)

            Spacer(minLength: 8)

            if isLoading && !projects.isEmpty { ProgressView().controlSize(.small) }
            Button("Recarregar") { Task { await load() } }
                .disabled(isLoading)
                .help("Busca de novo os projetos que este acesso enxerga no Jira.")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Atlas.card)
        .overlay(alignment: .top) {
            Rectangle().fill(Atlas.cardBorder).frame(height: 1)
        }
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

/// Uma linha da lista de projetos. A chave vem numa pílula monoespaçada porque é
/// por ela que as pessoas reconhecem o projeto — é o prefixo que aparece em todo
/// card.
private struct ProjectRow: View {
    let project: JiraProject
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 9) {
                Text(project.key)
                    .scaledFont(size: 11, weight: .semibold, design: .monospaced)
                    .foregroundStyle(Atlas.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Atlas.hover, in: .rect(cornerRadius: 4))

                Text(project.name)
                    .scaledFont(size: 12)
                    .foregroundStyle(Atlas.textPrimary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 1)
    }
}

/// Um projeto já escolhido, com o X para tirá-lo.
private struct ProjectChip: View {
    let project: JiraProject
    let onRemove: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 5) {
            Text(project.key)
                .scaledFont(size: 11, weight: .semibold, design: .monospaced)
                .foregroundStyle(Atlas.accent)

            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .scaledFont(size: 8, weight: .bold)
                    .foregroundStyle(isHovering ? Atlas.accent : Atlas.textTertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Atlas.accent.opacity(StatusPalette.fillOpacity), in: .capsule)
        .overlay {
            Capsule().strokeBorder(Atlas.accent.opacity(isHovering ? 0.5 : 0), lineWidth: 1)
        }
        .onHover { isHovering = $0 }
        .animation(.smooth(duration: 0.15), value: isHovering)
        .help("Tirar \(project.name) da daily")
    }
}

/// Dispõe os filhos em linha e quebra para a próxima quando não cabem. O
/// `HStack` não quebra e o `Grid` daria colunas iguais, que não é o caso de
/// pílulas com larguras diferentes.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        let rows = arrange(subviews: subviews, in: width)
        let height = rows.map(\.height).reduce(0, +)
            + spacing * CGFloat(max(0, rows.count - 1))
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(subviews: subviews, in: bounds.width) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2),
                                      proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(subviews: Subviews, in width: CGFloat) -> [Row] {
        var rows: [Row] = []
        var current = Row()

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = current.indices.isEmpty ? size.width : current.width + spacing + size.width

            if needed > width, !current.indices.isEmpty {
                rows.append(current)
                current = Row()
            }

            current.width = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }

        if !current.indices.isEmpty { rows.append(current) }
        return rows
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
