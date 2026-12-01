import Testing
import Foundation
@testable import DailyCore

@Suite("Regra pai e filho")
struct ParticipantTests {

    @Test("Com o pai e o filho na mesma pessoa, só a folha conta")
    func paiEFilhoJuntos() {
        let participante = Participant(person: pessoa(), cards: [
            card("MB-100", status: "In Progress"),
            card("MB-101", status: "In Progress", parent: "MB-100"),
        ])

        #expect(participante.cards.map(\.key) == ["MB-101"])
    }

    @Test("O pai continua quando o filho não está na lista dessa pessoa")
    func paiSozinho() {
        let participante = Participant(person: pessoa(), cards: [
            card("MB-100", status: "In Progress"),
            card("MB-200", status: "In Progress", parent: "MB-999"),
        ])

        #expect(Set(participante.cards.map(\.key)) == ["MB-100", "MB-200"])
    }

    @Test("A comparação entre pai e filho ignora maiúsculas")
    func paiComCaixaDiferente() {
        let participante = Participant(person: pessoa(), cards: [
            card("mb-100"),
            card("MB-101", parent: "MB-100"),
        ])

        #expect(participante.cards.map(\.key) == ["MB-101"])
    }

    @Test("Code review vem primeiro, depois progresso, e os épicos por último")
    func ordemDosCards() {
        let participante = Participant(person: pessoa(), cards: [
            card("MB-1", status: "Backlog"),
            card("MB-2", status: "Epic", type: "Epic"),
            card("MB-3", status: "In Progress"),
            card("MB-4", status: "Code Review"),
        ])

        #expect(participante.cards.map(\.key) == ["MB-4", "MB-3", "MB-1", "MB-2"])
    }

    @Test("O nome exibido usa o apelido quando existe")
    func apelido() {
        var person = pessoa("u1", "Beatriz de Souza")
        #expect(Participant(person: person).name == "Beatriz de Souza")

        person.nickname = "Bia"
        #expect(Participant(person: person).name == "Bia")
    }
}
