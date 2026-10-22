import SwiftUI

/// A single entry laid out like a page: date, title, then the body.
struct EntryDetailView: View {
    let entry: Entry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.date, format: .dateTime.weekday(.wide).month(.wide).day().year())
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)

                Text(entry.title)
                    .font(.largeTitle)
                    .foregroundStyle(Color.ink)
                    .padding(.top, 8)
                    .padding(.bottom, 28)

                VStack(alignment: .leading, spacing: 22) {
                    // Paragraphs are static text, so their position is a stable identity.
                    ForEach(Array(entry.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .font(.body)
                            .lineSpacing(8)
                            .foregroundStyle(Color.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                // A short closing rule marks the end of the entry.
                Rectangle()
                    .fill(Color.ink.opacity(0.15))
                    .frame(width: 40, height: 1)
                    .padding(.top, 48)
            }
            .padding(.horizontal, 40)
            .padding(.top, 48)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    EntryDetailView(entry: Entry.makeSamples()[1])
        .background(Color.paper)
}
