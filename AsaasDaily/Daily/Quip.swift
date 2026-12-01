import Foundation

/// O complemento bem-humorado de "sem cards em review ou em progresso".
///
/// A informação continua inteira; a piada entra entre parênteses, logo depois:
/// "Sem cards em review ou em progresso (ou esqueceu de mover os cards)". Quem
/// não tem pauta no quadro aparece projetado na TV com uma linha que soa como
/// erro, quando não é erro nenhum — e quem não gosta desliga nas preferências.
///
/// Regra do conteúdo, num app que roda em reunião de trabalho: a piada é sobre a
/// ferramenta, sobre o domínio ou sobre o deslize que todo mundo comete — o
/// Gradle, a conciliação, esquecer de arrastar o card. Nunca sobre quem está na
/// tela. Ela está projetada na frente do time inteiro e não tem como responder,
/// e do outro lado da sala a ironia chega sem a voz: nada que insinue preguiça,
/// lentidão ou pouco trabalho, nem em tom de brincadeira.
enum Quip {

    /// A área de quem fala, tirada do projeto em que a pessoa tem card. É uma
    /// classificação melhor do que um campo de cadastro: diz o que ela faz agora,
    /// não o que escreveram quando ela entrou.
    enum Topic: String, CaseIterable, Sendable {
        case mobile, payments, checkout, core, finance, api, general

        /// O prefixo da chave do card é a pista. "MBT-5341" e "MB-679" são mobile;
        /// "PIX-1042" é pagamentos.
        static func matching(projectKey: String) -> Topic? {
            switch projectKey.uppercased() {
            case let key where key.hasPrefix("MB"): .mobile
            case let key where key.hasPrefix("PIX"): .payments
            case let key where key.hasPrefix("CHK"): .checkout
            case let key where key.hasPrefix("CORE"): .core
            case let key where key.hasPrefix("FIN"): .finance
            case let key where key.hasPrefix("API"): .api
            default: nil
            }
        }
    }

    private static let lines: [Topic: [String]] = [
        .general: [
            "ou esqueceu de mover os cards",
            "ou o quadro resolveu dar uma folga hoje",
            "ou o código nasceu pronto",
            "ou hoje a daily acaba no horário"
        ],
        .mobile: [
            "ou o Gradle ainda está compilando",
            "ou o Xcode ainda está indexando",
            "ou a review da loja ainda não saiu",
            "ou esqueceu de mover os cards entre dois builds"
        ],
        .payments: [
            "ou liquidou tudo em D0",
            "ou o Pix foi mais rápido que o quadro",
            "ou já estava tudo conciliado",
            "ou esqueceu de mover os cards"
        ],
        .checkout: [
            "ou a conversão foi de 100%",
            "ou nenhum carrinho foi abandonado",
            "ou foi tudo em um clique",
            "ou esqueceu de mover os cards no meio do funil"
        ],
        .core: [
            "ou o batch da madrugada resolveu",
            "ou deu commit e ninguém viu",
            "ou o saldo bateu de primeira",
            "ou esqueceu de mover os cards"
        ],
        .finance: [
            "ou fechou o mês",
            "ou as duas pontas bateram no centavo",
            "ou a planilha já tinha previsto",
            "ou esqueceu de mover os cards antes da conciliação"
        ],
        .api: [
            "ou devolveu 204 No Content",
            "ou está tudo no OpenAPI",
            "ou respondeu em 12 milissegundos",
            "ou esqueceu de mover os cards"
        ]
    ]

    /// O complemento de alguém, num dia. Vem sem parênteses: quem monta a linha
    /// decide como encaixar.
    ///
    /// Determinística de propósito: a mesma pessoa vê a mesma frase durante toda a
    /// daily, porque a tela se redesenha a cada avanço e uma frase que troca
    /// sozinha pareceria defeito. No dia seguinte muda.
    static func line(personId: String,
                     projectKeys: [String],
                     on date: Date = .now,
                     calendar: Calendar = .current) -> String {
        let topic = projectKeys.compactMap(Topic.matching(projectKey:)).first ?? .general
        let pool = lines[topic] ?? lines[.general]!
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0

        return pool[stableHash(personId + "·\(day)") % pool.count]
    }

    /// O `hashValue` do Swift usa uma semente aleatória por execução: a frase
    /// mudaria a cada vez que o app abrisse, no mesmo dia. Este hash é sempre o
    /// mesmo para a mesma entrada.
    private static func stableHash(_ text: String) -> Int {
        var hash = 5_381
        for byte in text.utf8 {
            hash = (hash &* 33 &+ Int(byte)) & 0x7FFF_FFFF
        }
        return hash
    }
}

import SwiftUI

/// A linha de quem não tem card em review nem em progresso.
///
/// O fato vem primeiro e inteiro; a piada entra depois, entre parênteses, e some
/// quando as frases estão desligadas nas preferências.
struct EmptyBoardLine: View {
    let participant: Participant
    let showsQuip: Bool

    var body: some View {
        Text(text)
            .foregroundStyle(Atlas.textSecondary)
    }

    private var text: String {
        let fact = "Sem cards em review ou em progresso"
        guard showsQuip else { return fact }

        let quip = Quip.line(personId: participant.id, projectKeys: participant.projectKeys)
        return "\(fact) (\(quip))"
    }
}
