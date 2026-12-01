import Foundation
import Observation

/// Configuração do app: credenciais, projetos e time. O token mora no Keychain;
/// o resto em UserDefaults.
@MainActor
@Observable
final class AppSettings {

    var credentials: JiraCredentials
    var projectKeys: [String]
    var people: [JiraPerson]
    var speechEnabled: Bool
    var textScale: TextScale {
        didSet { UserDefaults.standard.set(textScale.rawValue, forKey: Self.textScaleKey) }
    }
    var cardsViewMode: CardsViewMode {
        didSet { UserDefaults.standard.set(cardsViewMode.rawValue, forKey: Self.viewModeKey) }
    }
    var appearance: AppAppearance {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: Self.appearanceKey) }
    }

    /// A linha do card pai nos cards. Entra desligada: no quadro ela come uma das três
    /// linhas úteis do card e costuma repetir o mesmo épico card a card.
    /// Mostrar uma frase no lugar de "sem cards em review ou em progresso".
    /// Ligado por padrão, e desligável: nem todo time quer piada na reunião, e a
    /// tela é projetada para todo mundo.
    var quipsEnabled: Bool {
        didSet { UserDefaults.standard.set(quipsEnabled, forKey: Self.quipsKey) }
    }

    var showsParent: Bool {
        didSet { UserDefaults.standard.set(showsParent, forKey: Self.showsParentKey) }
    }

    /// Marcado quando a pessoa termina o setup inicial. Quem já usava o app entra
    /// configurado e nunca vê a folha.
    var setupCompleted: Bool {
        didSet { UserDefaults.standard.set(setupCompleted, forKey: Self.setupKey) }
    }

    /// Uma folha de cada vez. Duas `.sheet` irmãs no mesmo view fazem o SwiftUI
    /// reapresentar a segunda quando a primeira fecha — por isso um destino só.
    var sheet: OnboardingSheet?

    private static let projectsKey = "jira.projectKeys"
    private static let peopleKey = "jira.people"
    private static let speechKey = "daily.speechEnabled"
    private static let importedKey = "daily.didImportLegacy"
    private static let appearanceKey = "daily.appearance"
    private static let viewModeKey = "daily.cardsViewMode"
    private static let textScaleKey = "daily.textScale"
    private static let setupKey = "daily.setupCompleted"
    private static let showsParentKey = "daily.showsParent"
    private static let rotationKey = "daily.rotation"
    private static let connectionKey = "jira.connection"
    private static let quipsKey = "daily.quips"

    /// O que se sabe da última conversa com o Jira. Atualizado pelo teste de
    /// conexão e lido pela tela de preferências.
    var connection: ConnectionState = .unknown {
        didSet { saveConnection() }
    }

    var isConfigured: Bool {
        credentials.isComplete && !projectKeys.isEmpty && people.contains(where: \.isSelected)
    }

    var selectedPeople: [JiraPerson] { people.filter { $0.isActive && $0.isSelected } }

    // MARK: Condução da daily

    /// A volta em andamento. A ordem base é a da lista de time; o que muda aqui é
    /// de quem é a vez e as trocas por ausência, que valem só até a volta fechar.
    private(set) var rotation = DailyRotation()

    /// Quem entra no rodízio, na ordem das configurações.
    var conductorOrder: [String] { selectedPeople.filter(\.isConductor).map(\.id) }

    var conductor: JiraPerson? { person(rotation.currentId) }
    var nextConductor: JiraPerson? { person(rotation.nextId(base: conductorOrder)) }

    private func person(_ id: String?) -> JiraPerson? {
        id.flatMap { wanted in people.first { $0.id == wanted } }
    }

    /// Quem conduziria hoje não veio: troca de lugar com o próximo e conduz na
    /// daily seguinte.
    func skipConductor() {
        rotation.skip(base: conductorOrder)
        saveRotation()
    }

    /// A daily acabou: a vez passa para o próximo.
    func completeRotation(at date: Date = .now) {
        rotation.completeRound(at: date, base: conductorOrder)
        saveRotation()
    }

    /// Acerta a volta com o time atual. Chamado toda vez que o time é salvo,
    /// porque alguém pode ter entrado, saído ou deixado o rodízio.
    private func syncRotation() {
        let base = conductorOrder
        if rotation.cycle.isEmpty {
            rotation = .starting(from: base)
        } else {
            rotation.reconcile(with: base)
        }
    }

    private func saveConnection() {
        guard let data = try? JSONEncoder().encode(connection) else { return }
        UserDefaults.standard.set(data, forKey: Self.connectionKey)
    }

    private func saveRotation() {
        guard let data = try? JSONEncoder().encode(rotation) else { return }
        UserDefaults.standard.set(data, forKey: Self.rotationKey)
    }

    /// O setup aparece só para quem nunca configurou nada: quem já tem credencial e
    /// time (inclusive vindo do app anterior) começa direto na daily.
    var needsSetup: Bool { !setupCompleted && !isConfigured }

    init() {
        let defaults = UserDefaults.standard
        credentials = CredentialsStore.load()
        projectKeys = defaults.stringArray(forKey: Self.projectsKey) ?? []
        speechEnabled = defaults.bool(forKey: Self.speechKey)
        textScale = TextScale(rawValue: defaults.integer(forKey: Self.textScaleKey)) ?? .padrao
        cardsViewMode = (defaults.string(forKey: Self.viewModeKey))
            .flatMap(CardsViewMode.init(rawValue:)) ?? .list
        setupCompleted = defaults.bool(forKey: Self.setupKey)
        showsParent = defaults.bool(forKey: Self.showsParentKey)
        // Ausente nas preferências de quem já usa o app significa ligado, não
        // desligado: `bool(forKey:)` devolve false para chave que nunca existiu.
        quipsEnabled = defaults.object(forKey: Self.quipsKey) as? Bool ?? true
        appearance = (defaults.string(forKey: Self.appearanceKey))
            .flatMap(AppAppearance.init(rawValue:)) ?? .dark
        people = (defaults.data(forKey: Self.peopleKey))
            .flatMap { try? JSONDecoder().decode([JiraPerson].self, from: $0) } ?? []

        connection = (defaults.data(forKey: Self.connectionKey))
            .flatMap { try? JSONDecoder().decode(ConnectionState.self, from: $0) } ?? .unknown

        rotation = (defaults.data(forKey: Self.rotationKey))
            .flatMap { try? JSONDecoder().decode(DailyRotation.self, from: $0) } ?? DailyRotation()

        if !defaults.bool(forKey: Self.importedKey) { importLegacyIfNeeded() }
        if !setupCompleted && isConfigured { setupCompleted = true }
        syncRotation()
    }

    func save() {
        let defaults = UserDefaults.standard
        CredentialsStore.save(credentials)
        defaults.set(projectKeys, forKey: Self.projectsKey)
        defaults.set(speechEnabled, forKey: Self.speechKey)
        if let data = try? JSONEncoder().encode(people) {
            defaults.set(data, forKey: Self.peopleKey)
        }
        syncRotation()
        saveRotation()
    }

    /// Uma única vez: puxa o que já estava configurado no app anterior.
    private func importLegacyIfNeeded() {
        guard LegacyImport.isAvailable, let payload = LegacyImport.read() else { return }

        if !credentials.isComplete, let imported = payload.credentials { credentials = imported }
        if projectKeys.isEmpty { projectKeys = payload.projectKeys }
        if people.isEmpty { people = payload.people }
        speechEnabled = payload.speechEnabled

        if let fieldId = payload.flaggedFieldId {
            UserDefaults.standard.set(fieldId, forKey: "jira.flaggedFieldId")
        }

        UserDefaults.standard.set(true, forKey: Self.importedKey)
        save()
    }
}
