// swift-tools-version: 6.0
import PackageDescription

// Este pacote existe só para testar as regras do app fora da interface. O
// aplicativo continua sendo compilado pelo AsaasDaily.xcodeproj; aqui entram
// apenas os arquivos de lógica, que não dependem de janela nem de rede.
//
// Rode com: swift test
let package = Package(
    name: "DailyCore",
    platforms: [.macOS(.v15)],
    targets: [
        .target(
            name: "DailyCore",
            path: "AsaasDaily",
            sources: [
                "Jira/JiraModels.swift",
                "Jira/StatusChange.swift",
                "Jira/TeamMerge.swift",
                "Daily/Participant.swift",
                "Daily/KanbanColumn.swift",
                "Daily/ViewMode.swift",
                "Daily/DailyHistory.swift",
                "Daily/ChangeWindow.swift",
                "Daily/Quip.swift",
                "Daily/DailySummary.swift",
                "Daily/DailyRotation.swift",
                "Design/Atlas.swift",
                "Design/Palette.swift",
            ]
        ),
        .testTarget(
            name: "DailyCoreTests",
            dependencies: ["DailyCore"],
            path: "Tests/DailyCoreTests"
        ),
    ]
)
