import Foundation
import Testing
@testable import DailyCore

@Suite("Frase de quem está sem pauta")
struct QuipTests {

    @Test("A mesma pessoa vê a mesma frase durante toda a daily")
    func fraseNaoTrocaSozinha() {
        let primeira = Quip.line(personId: "u1", projectKeys: ["MB"],
                                 on: .now, calendar: calendario)
        let segunda = Quip.line(personId: "u1", projectKeys: ["MB"],
                                on: .now, calendar: calendario)

        #expect(primeira == segunda)
    }

    @Test("Pessoas diferentes no mesmo dia não ficam presas à mesma frase")
    func pessoasVariam() {
        let frases = Set((1...12).map {
            Quip.line(personId: "u\($0)", projectKeys: ["PIX"], on: .now, calendar: calendario)
        })

        #expect(frases.count > 1)
    }

    @Test("A área sai do projeto em que a pessoa tem card")
    func areaVemDoProjeto() {
        #expect(Quip.Topic.matching(projectKey: "MBT") == .mobile)
        #expect(Quip.Topic.matching(projectKey: "mb") == .mobile)
        #expect(Quip.Topic.matching(projectKey: "PIX") == .payments)
        #expect(Quip.Topic.matching(projectKey: "CHK") == .checkout)
        #expect(Quip.Topic.matching(projectKey: "ZZZ") == nil)
    }

    @Test("Sem projeto conhecido, a frase é genérica e existe")
    func semProjetoUsaGenerica() {
        let frase = Quip.line(personId: "u1", projectKeys: [], on: .now, calendar: calendario)

        #expect(!frase.isEmpty)
    }

    @Test("Toda área tem frase: nenhuma lista fica vazia")
    func todasAsAreasTemFrase() {
        for topic in Quip.Topic.allCases {
            let chave = switch topic {
            case .mobile: "MB"
            case .payments: "PIX"
            case .checkout: "CHK"
            case .core: "CORE"
            case .finance: "FIN"
            case .api: "API"
            case .general: "ZZZ"
            }
            #expect(!Quip.line(personId: "u1", projectKeys: [chave],
                               on: .now, calendar: calendario).isEmpty)
        }
    }

    @Test("A frase muda de um dia para o outro")
    func fraseMudaDeDia() throws {
        var vistas: Set<String> = []
        for dia in 1...20 {
            let data = try #require(calendario.date(from: .init(year: 2026, month: 3, day: dia)))
            vistas.insert(Quip.line(personId: "u1", projectKeys: ["FIN"],
                                    on: data, calendar: calendario))
        }

        #expect(vistas.count > 1)
    }

    @Test("Nenhuma frase fala da pessoa: o alvo é a ferramenta ou o domínio")
    func nenhumaFraseFalaDaPessoa() throws {
        // Guarda o que o código não consegue garantir sozinho. Se alguém somar uma
        // frase com estas palavras, ela está mirando em quem está na tela.
        let proibidas = ["preguiç", "vagabund", "folgad", "esconde", "suspeit",
                         "devagar", "lerd", "atras", "incompet", "culpa"]

        for dia in 1...40 {
            let data = try #require(calendario.date(from: .init(year: 2026, month: 1, day: dia % 28 + 1)))
            for chave in ["MB", "PIX", "CHK", "CORE", "FIN", "API", "ZZZ"] {
                for pessoa in 1...8 {
                    let frase = Quip.line(personId: "u\(pessoa)", projectKeys: [chave],
                                          on: data, calendar: calendario).lowercased()
                    for palavra in proibidas {
                        #expect(!frase.contains(palavra), "\(frase) usa \"\(palavra)\"")
                    }
                }
            }
        }
    }
}
