import SwiftUI
import SwiftData

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            JournalRoot()
        }
    }
}

/// Owns the journal's model container and reopens it when the iCloud sync
/// setting changes.
private struct JournalRoot: View {
    @AppStorage(SettingsKey.syncWithICloud) private var syncWithICloud = true
    @State private var container: ModelContainer?

    var body: some View {
        Group {
            if let container {
                ContentView()
                    .modelContainer(container)
            } else {
                Color.paper.ignoresSafeArea()
            }
        }
        .task(id: syncWithICloud) {
            container = JournalStorage.makeContainer(syncWithICloud: syncWithICloud)
        }
    }
}
