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
}
