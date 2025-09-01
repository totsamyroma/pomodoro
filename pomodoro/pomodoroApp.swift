import SwiftUI

@main
struct SimpleTimerApp_macOS: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We don't create a WindowGroup here
        Settings { EmptyView() } // optional preferences window
    }
}
