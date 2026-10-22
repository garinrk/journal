import Foundation
import SwiftData

/// A month's worth of entries, used to group the table of contents.
struct MonthSection: Identifiable {
    /// The first day of the month.
    let id: Date
    let entries: [Entry]

    /// Groups entries by month, newest month and newest entry first.
    static func group(_ entries: [Entry]) -> [MonthSection] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: entries) { entry in
            calendar.dateInterval(of: .month, for: entry.date)?.start ?? entry.date
        }
        return grouped
            .map { MonthSection(id: $0.key, entries: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.id > $1.id }
    }
}

enum JournalStorage {
    /// Opens the on-device journal store, mirrored to the user's private
    /// iCloud database when `syncWithICloud` is on.
    ///
    /// Sync uses the first iCloud container in the app's entitlements. Until the
    /// iCloud (CloudKit) capability is added, the store stays local-only.
    static func makeContainer(syncWithICloud: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(
            "Journal",
            cloudKitDatabase: syncWithICloud ? .automatic : .none
        )
        do {
            return try ModelContainer(for: Entry.self, configurations: configuration)
        } catch {
            // If CloudKit setup fails, keep the journal usable on this device.
            let localOnly = ModelConfiguration("Journal", cloudKitDatabase: .none)
            do {
                return try ModelContainer(for: Entry.self, configurations: localOnly)
            } catch {
                fatalError("Unable to open the journal store: \(error)")
            }
        }
    }
}

/// An in-memory store filled with sample entries, for SwiftUI previews.
@MainActor
enum PreviewData {
    static let container: ModelContainer = {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        do {
            let container = try ModelContainer(for: Entry.self, configurations: configuration)
            Entry.makeSamples().forEach { container.mainContext.insert($0) }
            return container
        } catch {
            fatalError("Unable to create the preview store: \(error)")
        }
    }()
}
