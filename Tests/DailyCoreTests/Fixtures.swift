import Foundation
@testable import DailyCore

// Atalhos para montar os dados dos testes sem repetir dez parâmetros por linha.

func card(_ key: String,
          _ summary: String = "card",
          status: String = "In Progress",
          type: String = "Task",
          assignee: String? = "u1",
          parent: String? = nil,
          flagged: Bool = false) -> JiraIssue {
    JiraIssue(key: key,
              summary: summary,
              status: status,
              issueType: type,
              assigneeId: assignee,
              assigneeName: assignee.map { "Pessoa \($0)" },
              assigneeAvatarURL: nil,
              parentKey: parent,
              parentSummary: parent.map { "Resumo de \($0)" },
              isFlagged: flagged)
}

func pessoa(_ id: String = "u1", _ name: String = "Beatriz") -> JiraPerson {
    JiraPerson(id: id, name: name)
}

/// Calendário fixo: sem isso, a regra do fim de semana mudaria de resultado
/// conforme o fuso e a região de quem roda os testes.
let calendario: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
    calendar.locale = Locale(identifier: "pt_BR")
    return calendar
}()

func data(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 10, _ minute: Int = 0) -> Date {
    calendario.date(from: DateComponents(year: year, month: month, day: day,
                                         hour: hour, minute: minute))!
}

func mudanca(_ key: String,
             de from: String,
             para to: String,
             em at: Date,
             assignee: String? = "u1") -> StatusChange {
    StatusChange(issueKey: key, summary: "card \(key)", assigneeId: assignee,
                 from: from, to: to, at: at, authorName: "Autor")
}
