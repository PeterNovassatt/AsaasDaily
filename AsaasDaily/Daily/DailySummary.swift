import Foundation

/// O que a daily foi, em números, e o texto que vai para o canal.
///
/// A reunião acaba e alguém precisa contar para quem faltou. Hoje isso é escrito
/// à mão, de memória, ou simplesmente não é escrito — e a informação já está toda
/// aqui no fim da rodada.
struct DailySummary: Equatable, Sendable {
    let date: Date
    let duration: TimeInterval?
    let people: Int
    let advanced: Int
    let regressed: Int
    let enteredReview: Int
    let flagged: Int

    init(date: Date = .now,
         duration: TimeInterval? = nil,
         people: Int,
         changes: [StatusChange]) {
        self.date = date
        self.duration = duration
        self.people = people
        advanced = changes.advanced
        regressed = changes.regressed
        enteredReview = changes.enteredReview
        flagged = changes.flagged + changes.blocked
    }

    /// "11 minutos". Abaixo de um minuto não vale arredondar para zero — uma daily
    /// de 40 segundos aconteceu, e dizer "0 minutos" pareceria defeito.
    var durationText: String? {
        guard let duration, duration >= 1 else { return nil }
        let minutes = Int(duration / 60)
        guard minutes >= 1 else { return "menos de um minuto" }
        return "\(minutes) \(minutes == 1 ? "minuto" : "minutos")"
    }

    var headline: String {
        var parts = [date.formatted(.dateTime.weekday(.wide).day().month(.wide))]
        if let durationText { parts.append(durationText) }
        parts.append("\(people) \(people == 1 ? "pessoa" : "pessoas")")
        return parts.joined(separator: " · ")
    }

    /// O texto para colar no canal.
    ///
    /// Sem emoji e sem marcação de nenhuma ferramenta: ele é colado no Slack, mas
    /// também em comentário de card, em e-mail e em documento, e marcação que a
    /// ferramenta de destino não entende aparece crua para quem lê.
    var text: String {
        var lines = ["Daily de \(headline)"]

        let counts = [(advanced, "cards avançaram"),
                      (enteredReview, "entraram em review"),
                      (regressed, "voltaram atrás"),
                      (flagged, "seguem impedidos")]
            .filter { $0.0 > 0 }
            .map { "\($0.0) \($0.1)" }

        // Uma daily sem movimento nenhum também é notícia, e precisa de uma linha
        // que diga isso em vez de terminar o texto no título.
        lines.append(counts.isEmpty ? "Nenhum card mudou de status no período."
                                    : counts.joined(separator: ", ") + ".")
        return lines.joined(separator: "\n")
    }
}
