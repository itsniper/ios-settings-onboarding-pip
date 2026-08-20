import SwiftUI

@main
struct SettingsOverlayApp: App {
    @StateObject private var pipController = PipGuideController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(pipController)
                .onAppear {
                    pipController.prepareIfNeeded()
                    KeyboardStatus.refresh()
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        KeyboardStatus.refresh()
                    }
                }
        }
    }
}
