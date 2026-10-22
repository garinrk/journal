import Foundation
import SwiftData

@Model
final class Entry {
    // CloudKit sync requires every attribute to have a default value and
    // doesn't support unique constraints.
    var id: UUID = UUID()
    var date: Date = Date.now
    var title: String = ""
    var body: String = ""

    init(id: UUID = UUID(), date: Date = .now, title: String, body: String) {
        self.id = id
        self.date = date
        self.title = title
        self.body = body
    }

    /// Builds an entry from composer text: the first line becomes the title
    /// and anything after it becomes the body.
    convenience init?(text: String, date: Date = .now) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let lines = trimmed.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: true)
        let title = String(lines[0]).trimmingCharacters(in: .whitespaces)
        let body = lines.count > 1
            ? String(lines[1]).trimmingCharacters(in: .whitespacesAndNewlines)
            : ""
        self.init(date: date, title: title, body: body)
    }
}

extension Entry {
    /// The first sentence of the body, shown beneath the title in the list.
    var excerpt: String {
        var first = ""
        body.enumerateSubstrings(in: body.startIndex..., options: .bySentences) { sentence, _, _, stop in
            first = sentence?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            stop = true
        }
        return first
    }

    /// Body split into paragraphs on blank or single line breaks.
    var paragraphs: [String] {
        body.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}

// MARK: - Example entries (first launch and previews)

extension Entry {
    /// Fresh sample entries. A new set is made on each call because a model
    /// instance can belong to only one model context.
    static func makeSamples() -> [Entry] {
        [
            Entry(
                date: sampleDate(daysAgo: 1),
                title: "A little more time",
                body: "We let the coffee go cold. Neither of us wanted to be the one to say it was time to go."
            ),
            Entry(
                date: sampleDate(daysAgo: 4),
                title: "The long way home",
                body: """
                We missed the turn on purpose. Neither of us said it, but when the road split, you kept going toward the water and I didn’t point it out.

                The windows were down just enough to let the cold in. You put on that album we used to play in the old apartment, and for a while we sang the wrong words with complete confidence.

                We stopped where the road ends. The sea was almost the same color as the sky. You poured the last of the coffee into the flask lid and handed it to me like it was something precious.

                There wasn’t a big conversation. Just your shoulder against mine, a dog chasing nothing along the beach, and the feeling that we had nowhere else to be.

                I want to remember this: how an ordinary Sunday became a day I didn’t want to end. How the long way home was exactly where I wanted to be.
                """
            ),
            Entry(
                date: sampleDate(daysAgo: 7),
                title: "Her kitchen, again",
                body: "The recipe was never written down. I measured by memory and by the way the dough felt in my hands."
            ),
            Entry(
                date: sampleDate(daysAgo: 10),
                title: "Before the city woke",
                body: "Just me, the river, and the rain. The bridges were empty and every light was still on."
            ),
            Entry(
                date: sampleDate(daysAgo: 14),
                title: "Something worth keeping",
                body: "A note tucked inside my book. Your handwriting, three words, no date."
            ),
            Entry(
                date: sampleDate(daysAgo: 19),
                title: "Dinner ran late",
                body: "Nobody wanted to be first to leave. The candles burned down and we kept talking anyway."
            ),
        ]
    }

    /// Dates relative to today so the examples always look recent.
    private static func sampleDate(daysAgo: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
    }
}
