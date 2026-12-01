import SwiftUI

/// As cores do Atlas Design System, como o Stitch as especificou para este app.
///
/// Aqui o AsaasDaily se afasta de propósito do AsaasDeck e do AsaasCapture, que
/// deixam o macOS pintar tudo: a decisão foi dar ao app uma superfície própria.
/// O custo é esta tabela, que passa a ser mantida à mão nos dois temas — por isso
/// cada valor aparece uma vez só, e a tela sempre pede a cor por nome.
///
/// Os valores vêm de `design/atlas-tokens.md`, na raiz do repositório.
enum Atlas {

    // MARK: Superfícies

    /// Fundo da janela. Azul-marinho profundo no escuro — nunca preto puro, que
    /// faria as bordas de 1px sumirem.
    static let window = dynamic(dark: 0x000A2B, light: 0xF8FAFC)

    /// Barra lateral. Entra translúcida sobre o fundo, como a `NavigationSplitView`
    /// do sistema faz com os materiais.
    static let sidebar = dynamic(dark: 0x020C44, light: 0xFFFFFF)

    /// Card e qualquer superfície elevada. No escuro é branco a 5%: a camada vem da
    /// luz acumulada, não de sombra projetada.
    static let card = dynamic(dark: .white, darkOpacity: 0.05, light: 0xFFFFFF)
    static let cardBorder = dynamic(dark: .white, darkOpacity: 0.10, light: 0xE2E8F0)

    /// Estado de passagem do mouse, pressionado e foco.
    static let hover = dynamic(dark: .white, darkOpacity: 0.08, light: 0xF1F5F9)
    static let hoverBorder = dynamic(dark: .white, darkOpacity: 0.10, light: 0xCBD5E1)

    // MARK: Texto

    static let textPrimary = dynamic(dark: 0xFCFCFD, light: 0x0F172A)
    static let textSecondary = dynamic(dark: 0xB8C0CB, light: 0x475569)
    static let textTertiary = dynamic(dark: 0x7A8696, light: 0x64748B)

    // MARK: Destaque

    /// Linha selecionada, botão primário e anel de progresso. Nunca decorativo:
    /// se o destaque não diz "é aqui que você age", ele não entra.
    static let accent = dynamic(dark: 0x488AF5, light: 0x1F61FF)

    // MARK: Construção

    /// Uma cor que o próprio sistema resolve conforme o tema em vigor, inclusive
    /// quando o app força claro ou escuro pelas preferências.
    static func dynamic(dark: Int, light: Int) -> Color {
        dynamic(dark: Color(hex: dark), light: Color(hex: light))
    }

    private static func dynamic(dark: Color, darkOpacity: Double, light: Int) -> Color {
        dynamic(dark: dark.opacity(darkOpacity), light: Color(hex: light))
    }

    private static func dynamic(dark: Color, light: Color) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(isDark ? dark : light)
        })
    }
}

extension Color {
    /// Hexadecimal de seis dígitos, no espaço sRGB — o mesmo em que os valores do
    /// Atlas foram especificados.
    init(hex: Int) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
