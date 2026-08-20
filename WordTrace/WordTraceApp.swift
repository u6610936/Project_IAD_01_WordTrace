import SwiftUI

@main
struct WordTraceApp: App {
    @State private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
                .preferredColorScheme(.light)
        }
    }
}
