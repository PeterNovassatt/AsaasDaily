import Foundation

/// De quando comparar na tela de abertura.
///
/// O padrão é a última daily, que é a pergunta que o time realmente faz. A semana
/// existe para a segunda-feira depois de um feriado, ou para quem faltou alguns
/// dias e quer se situar — nesses casos "desde a última daily" devolve pouca coisa
/// justamente quando se precisa de mais.
enum ChangeWindow: String, CaseIterable, Identifiable, Sendable {
    case lastDaily, week

    var id: String { rawValue }

    var label: String {
        switch self {
        case .lastDaily: "Desde a última daily"
        case .week: "7 dias"
        }
    }

    /// O instante de corte. A semana conta a partir do começo do dia, e não da hora
    /// atual: senão a tela mudaria de conteúdo ao longo da manhã, deixando de fora
    /// o que apareceu na sexta à tarde conforme a daily atrasasse.
    func since(now: Date = .now,
               calendar: Calendar = .current,
               store: UserDefaults = .standard) -> Date {
        switch self {
        case .lastDaily:
            DailyHistory.defaultSince(now: now, calendar: calendar, in: store)
        case .week:
            calendar.date(byAdding: .day, value: -7, to: calendar.startOfDay(for: now))
                ?? now
        }
    }
}
