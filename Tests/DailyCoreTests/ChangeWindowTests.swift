import Foundation
import Testing
@testable import DailyCore

@Suite("Período de comparação da abertura")
struct ChangeWindowTests {

    private func store() -> UserDefaults {
        UserDefaults(suiteName: "testes.\(UUID().uuidString)")!
    }

    @Test("A semana conta do começo do dia, não da hora em que o app abriu")
    func semanaIgnoraHora() throws {
        let manha = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                            day: 11, hour: 9, minute: 5)))
        let tarde = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                            day: 11, hour: 17, minute: 40)))

        let deManha = ChangeWindow.week.since(now: manha, calendar: calendario, store: store())
        let deTarde = ChangeWindow.week.since(now: tarde, calendar: calendario, store: store())

        #expect(deManha == deTarde)
    }

    @Test("A semana volta sete dias")
    func semanaVoltaSeteDias() throws {
        let quarta = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                             day: 11, hour: 9)))
        let corte = ChangeWindow.week.since(now: quarta, calendar: calendario, store: store())

        let esperado = try #require(calendario.date(from: .init(year: 2026, month: 3, day: 4)))
        #expect(corte == esperado)
    }

    @Test("Sem histórico, a última daily cai no último dia útil")
    func ultimaDailySemHistorico() throws {
        let segunda = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                              day: 9, hour: 9)))
        let corte = ChangeWindow.lastDaily.since(now: segunda,
                                                 calendar: calendario,
                                                 store: store())

        let sexta = try #require(calendario.date(from: .init(year: 2026, month: 3, day: 6)))
        #expect(corte == sexta)
    }

    @Test("A última daily é mais recente que a semana quando o time se falou ontem")
    func ultimaDailyVenceASemana() throws {
        let deposito = store()
        let hoje = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                           day: 11, hour: 9)))
        let ontem = try #require(calendario.date(from: .init(year: 2026, month: 3,
                                                            day: 10, hour: 9, minute: 15)))
        DailyHistory.recordRound(at: ontem, in: deposito)

        let perto = ChangeWindow.lastDaily.since(now: hoje, calendar: calendario, store: deposito)
        let longe = ChangeWindow.week.since(now: hoje, calendar: calendario, store: deposito)

        #expect(perto > longe)
        #expect(perto == ontem)
    }
}
