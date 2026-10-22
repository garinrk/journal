import SwiftUI

extension Color {
    /// Soft, warm paper tone rather than stark white.
    static let paper = Color(red: 0.953, green: 0.937, blue: 0.902)
    /// Primary text color: a warm near-black.
    static let ink = Color(red: 0.200, green: 0.196, blue: 0.188)
    /// Muted text for dates, excerpts, and prompts.
    static let inkSecondary = Color.ink.opacity(0.55)
    /// Small marker beside the selected entry.
    static let selectionDot = Color(red: 0.42, green: 0.50, blue: 0.37)

    // Field Notes memo book
    /// Brown kraft card stock of the cover.
    static let kraft = Color(red: 0.722, green: 0.553, blue: 0.376)
    /// Dark brown-black ink printed on the kraft.
    static let kraftInk = Color(red: 0.165, green: 0.133, blue: 0.106)
    /// Bright, slightly warm white of the inner pages.
    static let notebookPaper = Color(red: 0.985, green: 0.980, blue: 0.970)
    /// Pale rule printed on the inner pages.
    static let ruleLine = Color(red: 0.70, green: 0.72, blue: 0.74)
}
