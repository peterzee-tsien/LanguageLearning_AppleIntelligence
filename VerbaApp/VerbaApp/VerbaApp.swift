import SwiftUI
import VerbaCore

@main
struct VerbaApp: App {
    init() {
        Task {
            await ThermalAndMemoryGuard.shared.startMonitoring()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
