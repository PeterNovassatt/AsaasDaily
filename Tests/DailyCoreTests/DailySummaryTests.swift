import Foundation
import Testing
@testable import DailyCore

@Suite("Resumo do fim da daily")
struct DailySummaryTests {

    private func resumo(duration: TimeInterval? = 660,
                        changes: [StatusChange] = []) -> DailySummary {
        DailySummary(date: Date(timeIntervalSince1970: 1_764_547_200),
                     duration: duration, people: 8, changes: changes)
    }

    @Test("A duração vira minutos inteiros")
    func duracaoEmMinutos() {
        #expect(resumo(duration: 660).durationText == "11 minutos")
        #expect(resumo(duration: 60).durationText == "1 minuto")
    }

    @Test("Uma daily curta não vira zero minutos")
    func dailyCurtaNaoZera() {
        #expect(resumo(duration: 40).durationText == "menos de um minuto")
    }

    @Test("Sem medição, a duração some do texto em vez de aparecer vazia")
    func semDuracao() throws {
        let semMedir = resumo(duration: nil)

        #expect(semMedir.durationText == nil)
        #expect(!semMedir.headline.contains("·  ·"))
        #expect(semMedir.headline.contains("8 pessoas"))
    }

    @Test("Só aparecem os números que aconteceram")
    func zerosFicamDeFora() {
        let mudancas = [mudanca("A-1", de: "To Do", para: "In Progress", em: .now),
                        mudanca("A-2", de: "In Progress", para: "Code Review", em: .now)]

        let texto = resumo(changes: mudancas).text

        #expect(texto.contains("2 cards avançaram"))
        #expect(texto.contains("1 entraram em review"))
        #expect(!texto.contains("voltaram atrás"))
        #expect(!texto.contains("impedidos"))
    }

    @Test("Uma daily sem movimento nenhum ainda diz alguma coisa")
    func semMovimentoTemLinha() {
        let texto = resumo(changes: []).text

        #expect(texto.contains("Nenhum card mudou de status"))
        #expect(texto.split(separator: "\n").count == 2)
    }

    @Test("O texto não leva marcação de ferramenta nenhuma")
    func textoSemMarcacao() {
        let mudancas = [mudanca("A-1", de: "Done", para: "To Do", em: .now)]
        let texto = resumo(changes: mudancas).text

        for simbolo in ["*", "_", "`", "#", "•", ":"] {
            #expect(!texto.contains(simbolo), "o texto usa \(simbolo)")
        }
    }
}
