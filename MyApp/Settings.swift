import Foundation

/// UserDefaults keys for app settings, read with `@AppStorage`.
enum SettingsKey {
    static let tableOfContentsSide = "tableOfContentsSide"
    static let syncWithICloud = "syncWithICloud"
    /// Set once the user commits their first entry; hides the example entries.
    static let hasWrittenFirstEntry = "hasWrittenFirstEntry"
}

/// Which page the table of contents sits on when the phone is open.
enum TableOfContentsSide: String, CaseIterable, Identifiable {
    case left
    case right

    var id: Self { self }

    var label: LocalizedStringResource {
        switch self {
        case .left: "left"
        case .right: "right"
        }
    }
}
