import Foundation

/// O que se sabe da última vez que o app falou com o Jira.
///
/// Fica guardado para a tela de preferências abrir já respondendo "estou
/// conectado?", em vez de pedir que a pessoa clique em testar para descobrir o
/// que o app descobriu na última carga.
struct ConnectionState: Codable, Equatable, Sendable {
    var accountName: String?
    var projectCount: Int?
    var checkedAt: Date?
    /// Guardado como texto porque o motivo da falha é o que a tela mostra, e ele
    /// já vem pronto do `JiraCheck`.
    var failure: String?

    var isOK: Bool { accountName != nil && failure == nil }

    static let unknown = ConnectionState()

    /// "há 2 minutos", "agora mesmo" — a precisão exata não interessa, o que
    /// interessa é se a informação é de hoje ou de semana passada.
    var checkedDescription: String? {
        guard let checkedAt else { return nil }
        if Date.now.timeIntervalSince(checkedAt) < 60 { return "verificado agora mesmo" }
        return "última verificação \(checkedAt.formatted(.relative(presentation: .named)))"
    }
}

/// Como o app se identifica: versão e build saem do bundle, não de uma constante
/// no código, para não haver duas verdades quando uma delas for esquecida.
enum AppBuild {
    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }

    static var build: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
    }

    static let repository = URL(string: "https://github.com/PeterNovassatt/AsaasDaily")!
}
