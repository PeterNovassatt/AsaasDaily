import Testing
import Foundation
@testable import DailyCore

@Suite("De quando comparar")
struct DailyHistoryTests {

    /// Preferências próprias e descartáveis: os testes não encostam nas do app.
    private func cofre() -> UserDefaults {
        let store = UserDefaults(suiteName: "testes.\(UUID().uuidString)")!
        store.removeObject(forKey: DailyHistory.key)
        return store
    }

    @Test("Sem histórico, numa segunda a comparação volta para a sexta")
    func segundaVoltaParaSexta() {
        // 30/11/2026 é uma segunda-feira. Sem a regra do fim de semana, a tela
        // viria vazia toda segunda.
        let desde = DailyHistory.defaultSince(now: data(2026, 11, 30, 9, 30),
                                              calendar: calendario,
                                              in: cofre())

        #expect(calendario.dateComponents([.year, .month, .day], from: desde)
                == DateComponents(year: 2026, month: 11, day: 27))
    }

    @Test("Sem histórico, nos outros dias a comparação volta um dia")
    func tercaVoltaParaSegunda() {
        let desde = DailyHistory.defaultSince(now: data(2026, 12, 1, 9, 30),
                                              calendar: calendario,
                                              in: cofre())

        #expect(calendario.dateComponents([.year, .month, .day], from: desde)
                == DateComponents(year: 2026, month: 11, day: 30))
    }

    @Test("Com histórico, vale a última rodada anterior a hoje")
    func usaAUltimaRodada() {
        let store = cofre()
        DailyHistory.recordRound(at: data(2026, 11, 27, 9, 15), in: store)

        let desde = DailyHistory.defaultSince(now: data(2026, 11, 30, 9, 30),
                                              calendar: calendario,
                                              in: store)

        #expect(desde == data(2026, 11, 27, 9, 15))
    }

    @Test("Uma rodada de hoje não vira o ponto de corte")
    func rodadaDeHojeNaoConta() {
        // Reabrir o app à tarde não pode transformar a comparação em "desde a manhã".
        let store = cofre()
        DailyHistory.recordRound(at: data(2026, 11, 27, 9, 15), in: store)
        DailyHistory.recordRound(at: data(2026, 11, 30, 9, 20), in: store)

        let desde = DailyHistory.defaultSince(now: data(2026, 11, 30, 15, 0),
                                              calendar: calendario,
                                              in: store)

        #expect(desde == data(2026, 11, 27, 9, 15))
    }

    @Test("As rodadas ficam guardadas da mais recente para a mais antiga")
    func ordemDoHistorico() {
        let store = cofre()
        DailyHistory.recordRound(at: data(2026, 11, 26), in: store)
        DailyHistory.recordRound(at: data(2026, 11, 30), in: store)
        DailyHistory.recordRound(at: data(2026, 11, 27), in: store)

        #expect(DailyHistory.rounds(in: store) == [data(2026, 11, 30),
                                                   data(2026, 11, 27),
                                                   data(2026, 11, 26)])
    }
}
