import SwiftUI

/// The "table of contents": the writing prompt pinned at the top, entries
/// grouped by month beneath it, and a settings link pinned at the bottom.
struct EntriesListView: View {
    let sections: [MonthSection]
    let selectedEntryID: Entry.ID?
    /// The rotating writing prompt pinned at the top.
    let prompt: LocalizedStringResource
    var onSelectEntry: (Entry.ID) -> Void
    var onCompose: () -> Void
    var onOpenSettings: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(sections) { section in
                    Text(section.id, format: .dateTime.month(.wide).year())
                        .font(.callout)
                        .foregroundStyle(Color.inkSecondary)
                        .padding(.top, 24)
                        .padding(.bottom, 12)

                    ForEach(section.entries) { entry in
                        Button {
                            onSelectEntry(entry.id)
                        } label: {
                            EntryRow(entry: entry, isSelected: entry.id == selectedEntryID)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .top) {
            Button(action: onCompose) {
                Text(prompt)
                    .font(.title2)
                    .foregroundStyle(Color.inkSecondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // New identity per prompt so each change crossfades.
                    .id(prompt.key)
                    .transition(.opacity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 32)
            .padding(.top, 40)
            .padding(.bottom, 16)
            .background(Color.paper)
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: onOpenSettings) {
                Text("settings")
                    .font(.largeTitle)
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 32)
            .padding(.vertical, 24)
            .background(Color.paper)
        }
    }
}

private struct EntryRow: View {
    let entry: Entry
    let isSelected: Bool

    /// Horizontal padding between the selection highlight and the row's text.
    static let contentInset: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.date, format: .dateTime.month(.abbreviated).day(.twoDigits))
                .textCase(.uppercase)
                .font(.caption.weight(.medium))
                .tracking(0.5)
                .foregroundStyle(Color.inkSecondary)

            Text(entry.title)
                .font(.title3)
                .foregroundStyle(Color.ink)

            if !entry.excerpt.isEmpty {
                Text(entry.excerpt)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Self.contentInset)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? Color.ink.opacity(0.05) : .clear)
        )
        .overlay(alignment: .topTrailing) {
            if isSelected {
                Circle()
                    .fill(Color.selectionDot)
                    .frame(width: 6, height: 6)
                    .padding(22)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    let entries = Entry.makeSamples()
    EntriesListView(
        sections: MonthSection.group(entries),
        selectedEntryID: entries[1].id,
        prompt: Prompts.rotating[0],
        onSelectEntry: { _ in },
        onCompose: {},
        onOpenSettings: {}
    )
    .background(Color.paper)
}
