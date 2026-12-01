import Foundation

/// O rodízio de quem conduz a daily.
///
/// A ordem base vem das configurações e é do time. O que esta estrutura guarda é
/// a volta em andamento: quem já conduziu, de quem é a vez e as trocas feitas por
/// ausência, que valem só até a volta fechar.
struct DailyRotation: Equatable, Codable, Sendable {
    /// A ordem efetiva da volta atual, já com as trocas aplicadas.
    private(set) var cycle: [String] = []
    /// Em que posição da volta estamos.
    private(set) var position: Int = 0
    /// Quando a última daily foi concluída. Serve para não consumir duas vezes a
    /// vez de alguém quando o app roda de novo no mesmo dia.
    private(set) var lastCompleted: Date?

    static func starting(from base: [String]) -> DailyRotation {
        DailyRotation(cycle: base, position: 0, lastCompleted: nil)
    }

    /// Quem conduz hoje.
    var currentId: String? {
        cycle.indices.contains(position) ? cycle[position] : nil
    }

    /// Quem conduz na próxima daily. No fim da volta, é quem abre a volta seguinte.
    func nextId(base: [String]) -> String? {
        if cycle.indices.contains(position + 1) { return cycle[position + 1] }
        return base.first
    }

    /// Acerta a volta quando o time muda no meio dela. Quem saiu some; quem chegou
    /// entra no fim da volta, sem furar a fila de quem já estava esperando.
    mutating func reconcile(with base: [String]) {
        guard !base.isEmpty else {
            cycle = []
            position = 0
            return
        }

        let person = currentId
        let allowed = Set(base)
        var updated = cycle.filter { allowed.contains($0) }
        updated.append(contentsOf: base.filter { !updated.contains($0) })

        cycle = updated
        // A vez continua sendo de quem já era, mesmo que a posição dela na lista
        // tenha mudado.
        position = person.flatMap { updated.firstIndex(of: $0) }
            ?? min(position, max(updated.count - 1, 0))
    }

    /// Quem conduziria hoje está ausente: troca de lugar com quem vem a seguir.
    /// Não é pular a vez, é adiá-la para a próxima daily.
    mutating func skip(base: [String]) {
        guard cycle.indices.contains(position), cycle.count > 1 else { return }

        if cycle.indices.contains(position + 1) {
            cycle.swapAt(position, position + 1)
            return
        }

        // Ausente no fim da volta: não há com quem trocar aqui dentro, então a
        // troca atravessa a fronteira. A volta nova começa agora, e quem faltou
        // fica logo atrás de quem assumiu no lugar dele.
        let absent = cycle[position]
        var next = base.filter { $0 != absent }
        guard !next.isEmpty else { return }
        next.insert(absent, at: min(1, next.count))
        cycle = next
        position = 0
    }

    /// A daily acabou: a vez passa. Rodar o app de novo no mesmo dia não consome
    /// a vez de mais ninguém.
    mutating func completeRound(at date: Date = .now,
                                calendar: Calendar = .current,
                                base: [String]) {
        if let lastCompleted, calendar.isDate(lastCompleted, inSameDayAs: date) { return }
        self.lastCompleted = date

        position += 1
        guard position >= cycle.count else { return }

        // A volta fechou: a próxima recomeça da ordem das configurações, e as
        // trocas por ausência morrem aqui.
        cycle = base
        position = 0
    }
}
