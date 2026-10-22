import SwiftUI
import SwiftData

struct ContentView: View {
    /// What the content page shows when the phone is open.
    enum Page: Hashable {
        case entry(Entry.ID)
        case composer
        case settings
    }

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]
    @AppStorage(SettingsKey.tableOfContentsSide) private var tableOfContentsSide: TableOfContentsSide = .left
    @AppStorage(SettingsKey.hasWrittenFirstEntry) private var hasWrittenFirstEntry = false

    /// Examples shown until the first real entry. They're never inserted into
    /// the store, so they don't persist or sync to iCloud.
    @State private var exampleEntries = Entry.makeSamples()

    @State private var page: Page?
    @State private var promptIndex = Int.random(in: Prompts.rotating.indices)

    /// Saved entries, or the examples while the journal is still untouched.
    /// Entries synced from another device also replace the examples.
    private var displayedEntries: [Entry] {
        entries.isEmpty && !hasWrittenFirstEntry ? exampleEntries : entries
    }

    private var currentPrompt: LocalizedStringResource {
        Prompts.rotating[promptIndex]
    }

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                openLayout
            } else {
                // Closed phone: just the writing page.
                ComposerView { text in
                    addEntry(from: text)
                }
            }
        }
        .background(Color.paper.ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    /// Open phone: table of contents on one page, content on the other,
    /// with the side chosen in settings.
    private var openLayout: some View {
        HStack(spacing: 0) {
            if tableOfContentsSide == .left {
                tableOfContents
                contentPage
            } else {
                contentPage
                tableOfContents
            }
        }
        .animation(.smooth(duration: 0.25), value: page)
        .animation(.smooth(duration: 0.35), value: tableOfContentsSide)
        .task {
            // Rotate the inside prompt, holding it steady while the user is
            // writing so the composer's title doesn't change under them.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(8))
                guard page != .composer else { continue }
                withAnimation(.easeInOut(duration: 0.6)) {
                    promptIndex = (promptIndex + 1) % Prompts.rotating.count
                }
            }
        }
    }

    private var tableOfContents: some View {
        EntriesListView(
            sections: MonthSection.group(displayedEntries),
            selectedEntryID: selectedEntry?.id,
            prompt: currentPrompt,
            onSelectEntry: { page = .entry($0) },
            onCompose: { page = .composer },
            onOpenSettings: { page = .settings }
        )
        .frame(maxWidth: .infinity)
    }

    /// The entry being shown; defaults to the newest when nothing is chosen.
    private var selectedEntry: Entry? {
        switch page {
        case .entry(let id): displayedEntries.first { $0.id == id }
        case .composer, .settings: nil
        case nil: displayedEntries.first
        }
    }

    @ViewBuilder
    private var contentPage: some View {
        Group {
            // Composing, or no entries yet, shows the writing page.
            if page == .settings {
                SettingsView()
                    .transition(.opacity)
            } else if let entry = selectedEntry {
                EntryDetailView(entry: entry)
                    .id(entry.id)
                    .transition(.opacity)
            } else {
                ComposerView(prompt: currentPrompt) { text in
                    if let entry = addEntry(from: text) {
                        page = .entry(entry.id)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @discardableResult
    private func addEntry(from text: String) -> Entry? {
        guard let entry = Entry(text: text) else { return nil }
        modelContext.insert(entry)
        hasWrittenFirstEntry = true
        return entry
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}

#Preview("First launch") {
    ContentView()
        .modelContainer(for: Entry.self, inMemory: true)
}
