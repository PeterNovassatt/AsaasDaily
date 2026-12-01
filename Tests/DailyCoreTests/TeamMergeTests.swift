import Foundation
import Testing
@testable import DailyCore

@Suite("Buscar o time sem desfazer a escala")
struct TeamMergeTests {

    @Test("A ordem combinada sobrevive à ordem que o Jira devolveu")
    func ordemCombinadaSobrevive() {
        let salvos = [pessoa("c", "Caio"),
                      pessoa("a", "Ana"),
                      pessoa("b", "Bruno")]
        let doJira = [pessoa("a", "Ana"),
                      pessoa("b", "Bruno"),
                      pessoa("c", "Caio")]

        #expect(salvos.merged(withFound: doJira).map(\.id) == ["c", "a", "b"])
    }

    @Test("Quem chegou entra no fim, sem furar a fila")
    func novaPessoaEntraNoFim() {
        let salvos = [pessoa("a"), pessoa("b")]
        let doJira = [pessoa("z", "Zoe"), pessoa("a"), pessoa("b")]

        #expect(salvos.merged(withFound: doJira).map(\.id) == ["a", "b", "z"])
    }

    @Test("Apelido, participação e condução são escolhas daqui e resistem à busca")
    func escolhasLocaisResistem() throws {
        var salvo = pessoa("a", "Ana Paula")
        salvo.nickname = "Aninha"
        salvo.isSelected = false
        salvo.conducts = false

        let doJira = [pessoa("a", "Ana Paula de Souza")]
        let resultado = try #require([salvo].merged(withFound: doJira).first)

        #expect(resultado.nickname == "Aninha")
        #expect(resultado.isSelected == false)
        #expect(resultado.isConductor == false)
        // O nome vem do Jira, porque é lá que ele muda.
        #expect(resultado.name == "Ana Paula de Souza")
    }

    @Test("Quem saiu dos projetos sai da lista")
    func quemSumiuSai() {
        let salvos = [pessoa("a"), pessoa("b")]

        #expect(salvos.merged(withFound: [pessoa("a")]).map(\.id) == ["a"])
    }

    @Test("Uma busca sem resultado nenhum esvazia em vez de duplicar")
    func buscaVaziaEsvazia() {
        #expect([pessoa("a"), pessoa("b")].merged(withFound: []).isEmpty)
    }
}
