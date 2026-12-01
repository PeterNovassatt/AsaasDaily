import Foundation

extension [JiraPerson] {

    /// Reconcilia o time salvo com o que o Jira acabou de devolver.
    ///
    /// A ordem desta lista é a escala de condução que o time combinou, e buscar do
    /// Jira não pode embaralhá-la: quem já estava fica onde estava, e quem chegou
    /// entra no fim, sem furar a fila de quem já esperava a vez.
    ///
    /// O que o Jira manda são nome e foto, que mudam lá; apelido, participação na
    /// daily e participação no rodízio são escolhas feitas aqui e sobrevivem à
    /// busca. Quem sumiu dos projetos sai da lista.
    func merged(withFound found: [JiraPerson]) -> [JiraPerson] {
        let saved = Dictionary(uniqueKeysWithValues: map { ($0.id, $0) })
        let incoming = Dictionary(uniqueKeysWithValues: found.map { ($0.id, $0) })

        let kept = compactMap { person -> JiraPerson? in
            guard var fresh = incoming[person.id] else { return nil }
            fresh.nickname = person.nickname
            fresh.isSelected = person.isSelected
            fresh.conducts = person.conducts
            return fresh
        }

        return kept + found.filter { saved[$0.id] == nil }
    }
}
