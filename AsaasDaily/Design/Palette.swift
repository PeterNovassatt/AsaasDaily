import SwiftUI

/// A cor de cada status do board.
///
/// Cor aqui só existe quando carrega informação: é o que permite reconhecer a
/// coluna sem ler o rótulo. Os onze tons saem do Atlas, afastados entre si o
/// bastante para não se confundirem, e cada um vem com um ícone — quem não
/// distingue verde de laranja ainda lê a coluna.
///
/// Superfície nunca é tingida com cor de status. A cor aparece no ícone, no texto
/// da pílula e num preenchimento a 12%; borda de 1px só em bloqueado e em
/// card-gatilho, que são os dois casos que pedem atenção imediata.
enum StatusPalette {

    /// Preenchimento das pílulas e dos contadores. Acima disto a superfície começa
    /// a competir com o texto por cima dela.
    static let fillOpacity = 0.12

    private static let colors: [String: (dark: Int, light: Int)] = [
        "backlog":        (0x9AA4B3, 0x64748B),
        "in refinement":  (0xAF73DD, 0x8B5CF6),
        "in preparation": (0x70BCBA, 0x0D9488),
        "prioritized":    (0xFF86A8, 0xEC4899),
        "to do":          (0x488AF5, 0x1F61FF),
        "in progress":    (0x75B798, 0x10B981),
        "code review":    (0xEDA268, 0xF97316),
        "product review": (0xE8B2F6, 0xC026D3),
        "rollout":        (0xBBD983, 0x84CC16)
    ]

    /// Bloqueado e card-gatilho não são colunas do board: são marcações que podem
    /// cair sobre um card de qualquer status.
    static let blocked = Atlas.dynamic(dark: 0xEA868F, light: 0xEF4444)
    static let trigger = Atlas.dynamic(dark: 0xFDB246, light: 0xF59E0B)

    static func accent(_ status: String) -> Color {
        guard let pair = colors[status.lowercased()] else { return Atlas.textTertiary }
        return Atlas.dynamic(dark: pair.dark, light: pair.light)
    }

    /// Ícone junto da cor: quem não distingue verde de laranja ainda lê a coluna.
    private static let symbols: [String: String] = [
        "backlog":        "tray.full",
        "in refinement":  "slider.horizontal.3",
        "in preparation": "pencil.and.list.clipboard",
        "prioritized":    "arrow.up.circle",
        "to do":          "circle.dashed",
        "in progress":    "circle.lefthalf.filled",
        "code review":    "chevron.left.forwardslash.chevron.right",
        "product review": "eye.circle",
        "rollout":        "shippingbox"
    ]

    static func symbol(_ status: String) -> String {
        symbols[status.lowercased()] ?? "circle"
    }
}
