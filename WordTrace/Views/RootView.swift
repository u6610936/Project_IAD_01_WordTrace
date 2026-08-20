import SwiftUI

enum Route: Hashable {
    case difficulty
    case game(Difficulty)
    case result(GameSummary)
    case settings
}

struct RootView: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(
                onPlay: { path.append(.difficulty) },
                onSettings: { path.append(.settings) }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .difficulty:
                    DifficultyView { difficulty in
                        path.append(.game(difficulty))
                    }

                case .game(let difficulty):
                    GameView(difficulty: difficulty) { summary in
                        path.append(.result(summary))
                    }

                case .result(let summary):
                    ResultView(
                        summary: summary,
                        onPlayAgain: { path = [.difficulty] },
                        onHome: { path = [] }
                    )

                case .settings:
                    SettingsView()
                }
            }
        }
        .tint(Theme.accent)
    }
}

#Preview {
    RootView().environment(AppSettings())
}
