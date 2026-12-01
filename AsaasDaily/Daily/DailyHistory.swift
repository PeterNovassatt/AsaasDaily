import Foundation

/// Quando o time rodou a daily. Serve para responder "o que mudou desde a última
/// vez" sem perguntar nada a ninguém.
///
/// Todas as funções recebem o repositório de preferências e o calendário por
/// parâmetro: sem isso, testar a regra do fim de semana significaria escrever nas
/// preferências reais de quem está rodando os testes.
enum DailyHistory {
    static let key = "daily.rounds"
    /// Guardar mais do que isso não serve a nada hoje, e mantém a preferência pequena.
    private static let limit = 60

    /// As rodadas registradas, da mais recente para a mais antiga.
    static func rounds(in store: UserDefaults = .standard) -> [Date] {
        let stored = store.array(forKey: key) as? [Double] ?? []
        return stored.map(Date.init(timeIntervalSince1970:)).sorted(by: >)
    }

    static func recordRound(at date: Date = .now, in store: UserDefaults = .standard) {
        let updated = ([date] + rounds(in: store)).prefix(limit).map(\.timeIntervalSince1970)
        store.set(Array(updated), forKey: key)
    }

    /// A última rodada anterior a hoje. Rodar a daily duas vezes no mesmo dia não
    /// pode fazer a segunda comparar com a primeira: o que interessa é o intervalo
    /// desde que o time se falou, não desde que alguém reabriu o app.
    static func lastRoundBeforeToday(now: Date = .now,
                                     calendar: Calendar = .current,
                                     in store: UserDefaults = .standard) -> Date? {
        rounds(in: store).first { !calendar.isDate($0, inSameDayAs: now) && $0 < now }
    }

    /// De quando comparar. Sem histórico — a primeira vez que alguém usa o app —
    /// vale o começo do último dia útil, senão numa segunda a tela viria vazia por
    /// causa do fim de semana.
    static func defaultSince(now: Date = .now,
                             calendar: Calendar = .current,
                             in store: UserDefaults = .standard) -> Date {
        lastRoundBeforeToday(now: now, calendar: calendar, in: store)
            ?? startOfPreviousWorkday(before: now, calendar: calendar)
    }

    static func startOfPreviousWorkday(before date: Date, calendar: Calendar = .current) -> Date {
        var day = calendar.startOfDay(for: date)
        repeat {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        } while calendar.isDateInWeekend(day)
        return day
    }
}
