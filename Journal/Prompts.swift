import Foundation

/// Writing prompts shown above the composer.
enum Prompts {
    /// The fixed prompt on the closed (outer) display.
    static let outside: LocalizedStringResource = "what do you want to remember today?"

    /// Prompts that rotate on the open (inner) display.
    static let rotating: [LocalizedStringResource] = [
        "what made you smile today?",
        "who were you thinking about today?",
        "what small thing felt big today?",
        "what would you tell your future self?",
        "what moment would you live again?",
        "what do you never want to forget?",
        "where did your mind wander today?",
        "what are you grateful for right now?",
    ]
}
