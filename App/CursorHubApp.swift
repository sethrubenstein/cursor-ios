import SwiftUI

@main
struct CursorHubApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isAuthenticated {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environment(appState)
        }
    }
}
