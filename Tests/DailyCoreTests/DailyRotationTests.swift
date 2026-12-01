import Testing
import Foundation
@testable import DailyCore

@Suite("Rodízio de quem conduz")
struct DailyRotationTests {

    private let time = ["ana", "bruno", "caio", "duda"]

    private func diaSeguinte(_ rotation: inout DailyRotation, _ day: Int) {
        rotation.completeRound(at: data(2026, 12, day), calendar: calendario, base: time)
    }

    // MARK: A volta normal

    @Test("A volta segue a ordem das configurações")
    func ordemBase() {
        var rodizio = DailyRotation.starting(from: time)

        #expect(rodizio.currentId == "ana")
        #expect(rodizio.nextId(base: time) == "bruno")

        diaSeguinte(&rodizio, 1)
        #expect(rodizio.currentId == "bruno")

        diaSeguinte(&rodizio, 2)
        #expect(rodizio.currentId == "caio")
    }

    @Test("Fechada a volta, a próxima recomeça do topo")
    func voltaRecomeca() {
        var rodizio = DailyRotation.starting(from: time)
        for dia in 1...4 { diaSeguinte(&rodizio, dia) }

        #expect(rodizio.currentId == "ana")
        #expect(rodizio.nextId(base: time) == "bruno")
    }

    @Test("No fim da volta, o próximo é quem abre a volta seguinte")
    func proximoNaVirada() {
        var rodizio = DailyRotation.starting(from: time)
        for dia in 1...3 { diaSeguinte(&rodizio, dia) }

        #expect(rodizio.currentId == "duda")
        #expect(rodizio.nextId(base: time) == "ana")
    }

    @Test("Concluir a daily duas vezes no mesmo dia não consome duas vezes")
    func mesmoDiaNaoAvancaDuasVezes() {
        var rodizio = DailyRotation.starting(from: time)
        rodizio.completeRound(at: data(2026, 12, 1, 9, 30), calendar: calendario, base: time)
        rodizio.completeRound(at: data(2026, 12, 1, 16, 0), calendar: calendario, base: time)

        #expect(rodizio.currentId == "bruno")
    }

    @Test("Um dia sem daily não consome a vez de ninguém")
    func diaSemDailyNaoAvanca() {
        // Feriado no meio da semana: ninguém rodou nada, então a vez continua de pé.
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)

        #expect(rodizio.currentId == "bruno")
        // Nenhuma chamada em 2 e 3 de dezembro.
        diaSeguinte(&rodizio, 4)
        #expect(rodizio.currentId == "caio")
    }

    // MARK: Ausência

    @Test("Quem faltou troca de lugar com o próximo e conduz na daily seguinte")
    func ausenteTrocaDeLugar() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)
        #expect(rodizio.currentId == "bruno")

        rodizio.skip(base: time)

        #expect(rodizio.currentId == "caio")
        #expect(rodizio.nextId(base: time) == "bruno")

        diaSeguinte(&rodizio, 2)
        #expect(rodizio.currentId == "bruno")
        diaSeguinte(&rodizio, 3)
        #expect(rodizio.currentId == "duda")
    }

    @Test("A troca por ausência morre quando a volta fecha")
    func trocaNaoSobreviveAVolta() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)
        rodizio.skip(base: time)           // ana, caio, bruno, duda

        for dia in 2...4 { diaSeguinte(&rodizio, dia) }

        #expect(rodizio.cycle == time)
        #expect(rodizio.currentId == "ana")
        #expect(rodizio.nextId(base: time) == "bruno")
    }

    @Test("Faltar dois dias seguidos empurra a pessoa duas posições")
    func ausenciaRepetida() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)

        rodizio.skip(base: time)           // ana, caio, bruno, duda  → hoje caio
        rodizio.skip(base: time)           // ana, bruno, caio, duda  → hoje bruno

        #expect(rodizio.currentId == "bruno")
    }

    @Test("Quem falta no fim da volta abre a volta seguinte, logo atrás de quem assumiu")
    func ausenteNoFimDaVolta() {
        var rodizio = DailyRotation.starting(from: time)
        for dia in 1...3 { diaSeguinte(&rodizio, dia) }
        #expect(rodizio.currentId == "duda")

        rodizio.skip(base: time)

        #expect(rodizio.currentId == "ana")
        #expect(rodizio.nextId(base: time) == "duda")
        #expect(rodizio.cycle == ["ana", "duda", "bruno", "caio"])
    }

    @Test("Com uma pessoa só na escala não há para quem passar a vez")
    func escalaDeUm() {
        var rodizio = DailyRotation.starting(from: ["ana"])
        rodizio.skip(base: ["ana"])

        #expect(rodizio.currentId == "ana")
    }

    // MARK: Mudanças no time

    @Test("Quem sai do time some da volta sem atrapalhar a vez de quem está conduzindo")
    func pessoaSai() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)
        #expect(rodizio.currentId == "bruno")

        rodizio.reconcile(with: ["ana", "bruno", "duda"])   // caio saiu

        #expect(rodizio.currentId == "bruno")
        #expect(rodizio.nextId(base: ["ana", "bruno", "duda"]) == "duda")
    }

    @Test("Quem chega entra no fim da volta, sem furar a fila")
    func pessoaChega() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)

        let maior = time + ["elisa"]
        rodizio.reconcile(with: maior)

        #expect(rodizio.currentId == "bruno")
        #expect(rodizio.cycle == ["ana", "bruno", "caio", "duda", "elisa"])
    }

    @Test("Se quem estava conduzindo sai do time, a vez passa para quem ficou na posição")
    func condutorSai() {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)
        #expect(rodizio.currentId == "bruno")

        rodizio.reconcile(with: ["ana", "caio", "duda"])

        #expect(rodizio.currentId == "caio")
    }

    @Test("Sem ninguém na escala não há condutor")
    func escalaVazia() {
        var rodizio = DailyRotation.starting(from: time)
        rodizio.reconcile(with: [])

        #expect(rodizio.currentId == nil)
    }

    @Test("O rodízio sobrevive a ser salvo e lido de novo")
    func persistencia() throws {
        var rodizio = DailyRotation.starting(from: time)
        diaSeguinte(&rodizio, 1)
        rodizio.skip(base: time)

        let data = try JSONEncoder().encode(rodizio)
        #expect(try JSONDecoder().decode(DailyRotation.self, from: data) == rodizio)
    }
}

@Suite("Compatibilidade com o time já salvo")
struct JiraPersonCompatibilidadeTests {

    @Test("O time salvo antes do rodízio continua sendo lido, e todos conduzem")
    func pessoaSemCampoDeConducao() throws {
        // Exatamente o que está gravado hoje nas preferências de quem já usa o app.
        let salvo = Data(#"[{"id":"u1","name":"Beatriz","isActive":true,"isSelected":true}]"#.utf8)

        let time = try JSONDecoder().decode([JiraPerson].self, from: salvo)

        #expect(time.count == 1)
        #expect(time[0].isConductor)
    }

    @Test("Quem foi tirado do rodízio continua no time")
    func pessoaForaDoRodizio() throws {
        var pessoa = pessoa("u1")
        pessoa.isSelected = true
        pessoa.conducts = false

        let lida = try JSONDecoder().decode(JiraPerson.self,
                                            from: JSONEncoder().encode(pessoa))

        #expect(!lida.isConductor)
        #expect(lida.isSelected)
    }
}
