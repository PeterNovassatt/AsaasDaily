import Testing
import Foundation
@testable import DailyCore

@Suite("O que mudou desde a última daily")
struct StatusChangeTests {

    // MARK: Direção

    @Test("Avançar na ordem do board é avanço")
    func avanco() {
        #expect(mudanca("MB-1", de: "In Progress", para: "Code Review",
                        em: data(2026, 11, 30)).direction == .forward)
    }

    @Test("Voltar na ordem do board é retrocesso")
    func retrocesso() {
        #expect(mudanca("MB-1", de: "Code Review", para: "In Progress",
                        em: data(2026, 11, 30)).direction == .backward)
    }

    @Test("Status fora da ordem conhecida não vira avanço nem retrocesso")
    func statusDesconhecido() {
        #expect(mudanca("MB-1", de: "In Progress", para: "Aguardando cliente",
                        em: data(2026, 11, 30)).direction == .lateral)
    }

    // MARK: Agrupamento

    @Test("Dois movimentos do mesmo card viram uma linha, do primeiro ao último status")
    func doisMovimentosViramUm() {
        // Caso real: MB-670 foi de Backlog a In Progress em dois minutos.
        let colapsado = [
            mudanca("MB-670", de: "Backlog", para: "To Do", em: data(2026, 11, 30, 9, 10)),
            mudanca("MB-670", de: "To Do", para: "In Progress", em: data(2026, 11, 30, 9, 12)),
        ].collapsed()

        #expect(colapsado.count == 1)
        #expect(colapsado[0].from == "Backlog")
        #expect(colapsado[0].to == "In Progress")
        #expect(colapsado[0].steps == 2)
        #expect(colapsado[0].direction == .forward)
    }

    @Test("Quem voltou atrás no meio do caminho fica marcado, mesmo terminando à frente")
    func voltouEseguiu() {
        // Caso real: MB-633 voltou do code review e depois seguiu. O saldo líquido
        // esconderia isso, e é justamente o que a daily precisa ver.
        let colapsado = [
            mudanca("MB-633", de: "Code Review", para: "In Progress", em: data(2026, 11, 30, 9, 0)),
            mudanca("MB-633", de: "In Progress", para: "Code Review", em: data(2026, 11, 30, 15, 0)),
        ].collapsed()

        #expect(colapsado.count == 1)
        #expect(colapsado[0].hadSetback)
        #expect(colapsado[0].isRoundTrip)
        #expect(colapsado[0].direction == .lateral)
    }

    @Test("Um card que só andou uma vez não é ida e volta")
    func semIdaEVolta() {
        let colapsado = [
            mudanca("MB-1", de: "To Do", para: "In Progress", em: data(2026, 11, 30))
        ].collapsed()

        #expect(colapsado[0].steps == 1)
        #expect(!colapsado[0].isRoundTrip)
        #expect(!colapsado[0].hadSetback)
    }

    @Test("Cards diferentes continuam em linhas diferentes, do mais recente ao mais antigo")
    func cardsDiferentes() {
        let colapsado = [
            mudanca("MB-1", de: "To Do", para: "In Progress", em: data(2026, 11, 30, 9, 0)),
            mudanca("MB-2", de: "To Do", para: "In Progress", em: data(2026, 11, 30, 17, 0)),
        ].collapsed()

        #expect(colapsado.map(\.issueKey) == ["MB-2", "MB-1"])
    }

    // MARK: Contagens

    @Test("O retrocesso conta quem andou para trás em algum momento, não só quem terminou atrás")
    func contagemDeRetrocesso() {
        let colapsado = [
            mudanca("MB-1", de: "In Progress", para: "Code Review", em: data(2026, 11, 30, 9, 0)),
            mudanca("MB-2", de: "Code Review", para: "In Progress", em: data(2026, 11, 30, 10, 0)),
            mudanca("MB-3", de: "Code Review", para: "In Progress", em: data(2026, 11, 30, 11, 0)),
            mudanca("MB-3", de: "In Progress", para: "Rollout", em: data(2026, 11, 30, 12, 0)),
        ].collapsed()

        #expect(colapsado.advanced == 2)   // MB-1 e MB-3, que terminou à frente
        #expect(colapsado.regressed == 2)  // MB-2, e MB-3 por ter recuado no meio
    }

    @Test("Entrar em review é contado por qualquer coluna terminada em review")
    func entradaEmReview() {
        let lista = [
            mudanca("MB-1", de: "In Progress", para: "Code Review", em: data(2026, 11, 30)),
            mudanca("MB-2", de: "In Progress", para: "Product Review", em: data(2026, 11, 30)),
            mudanca("MB-3", de: "In Progress", para: "Rollout", em: data(2026, 11, 30)),
        ]

        #expect(lista.enteredReview == 2)
    }

    @Test("O agrupamento por pessoa ignora card sem responsável")
    func agrupamentoPorPessoa() {
        let porPessoa = [
            mudanca("MB-1", de: "To Do", para: "In Progress", em: data(2026, 11, 30, 9, 0), assignee: "u1"),
            mudanca("MB-2", de: "To Do", para: "In Progress", em: data(2026, 11, 30, 10, 0), assignee: "u1"),
            mudanca("MB-3", de: "To Do", para: "In Progress", em: data(2026, 11, 30), assignee: "u2"),
            mudanca("MB-4", de: "To Do", para: "In Progress", em: data(2026, 11, 30), assignee: nil),
        ].byAssignee()

        #expect(porPessoa.keys.sorted() == ["u1", "u2"])
        #expect(porPessoa["u1"]?.map(\.issueKey) == ["MB-2", "MB-1"])
    }
}

@Suite("Cards que pararam")
struct BlockedTests {

    @Test("Bloquear não é avançar nem voltar atrás")
    func bloqueioFicaDeFora() {
        let mudancas = [mudanca("PIX-1", de: "In Progress", para: "Blocked", em: .now),
                        mudanca("PIX-2", de: "In Progress", para: "Code Review", em: .now)]

        #expect(mudancas.blocked == 1)
        #expect(mudancas.advanced == 1)
        #expect(mudancas.regressed == 0)
    }

    @Test("O status fora da ordem do board não desloca as contagens")
    func statusDesconhecidoNaoConta() {
        let mudancas = [mudanca("PIX-3", de: "Blocked", para: "In Progress", em: .now)]

        #expect(mudancas.blocked == 0)
        #expect(mudancas.advanced == 0)
    }
}

@Suite("Saída de produção")
struct DoneTests {

    @Test("Tirar de Done e devolver para To Do é recuo, não movimento lateral")
    func saidaDeDoneEhRecuo() {
        let volta = mudanca("MBT-5302", de: "Done", para: "To Do", em: .now)

        #expect(volta.direction == .backward)
        #expect([volta].regressed == 1)
        #expect([volta].advanced == 0)
    }

    @Test("Chegar em Done é o avanço mais longo do fluxo")
    func chegarEmDoneAvanca() {
        let entrega = mudanca("MBT-1", de: "Rollout", para: "Done", em: .now)

        #expect(entrega.direction == .forward)
        #expect([entrega].regressed == 0)
    }
}

@Suite("Impedimento pela flag")
struct FlaggedTests {

    @Test("A flag sobrevive a somar os movimentos do card numa linha só")
    func flagSobreviveAoColapso() throws {
        let cedo = Date(timeIntervalSince1970: 1_000)
        let tarde = Date(timeIntervalSince1970: 2_000)
        var primeiro = mudanca("MB-1", de: "To Do", para: "In Progress", em: cedo)
        primeiro.isFlagged = true
        var segundo = mudanca("MB-1", de: "In Progress", para: "Code Review", em: tarde)
        segundo.isFlagged = true

        let linha = try #require([primeiro, segundo].collapsed().first)

        #expect(linha.steps == 2)
        #expect(linha.isFlagged)
        #expect([linha].flagged == 1)
    }

    @Test("Card sem flag não entra na conta dos impedidos")
    func semFlagNaoConta() {
        #expect([mudanca("MB-2", de: "To Do", para: "In Progress", em: .now)].flagged == 0)
    }
}
