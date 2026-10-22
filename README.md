# Journal

A quiet, paper-like journaling app for iPhone, designed around a foldable phone.
Closed, it's a single page asking *"what do you want to remember today?"*.
Open, it becomes a book: a table of contents on one page and the entry you're
reading — or writing — on the other.

Built with SwiftUI and SwiftData, with optional iCloud sync.

> **Status:** early prototype. The Xcode project and target are still named
> `Untitled Project` / `MyApp`.

## Features

- **Closed-phone composer** — a single writing page with a blinking `_` caret.
  Tap to write; the prompt shrinks and rises so it stays visible as your text
  grows. Tap **commit** to save.
- **Open-phone two-page layout** — on a regular-width size class the app shows
  a table of contents beside a content page (an entry, the composer, or
  settings).
- **Rotating prompts** — the open layout cycles through gentle writing prompts
  every 8 seconds, pausing while you're writing.
- **Table of contents** — entries grouped by month, newest first, each showing
  date, title, and the first sentence of the body.
- **Entry pages** — date, title, and body laid out like a printed page.
- **Handedness setting** — put the table of contents on the left or right page.
- **iCloud sync toggle** — mirror entries to the private CloudKit database, or
  keep them on-device only.
- **First-launch examples** — sample entries fill the journal until you write
  your first one. They're never saved or synced.
- **Dynamic Type** — composer title sizes scale with the user's text size.

## Requirements

| Item | Version |
| --- | --- |
| Xcode | 27 or later |
| iOS deployment target | 27.0 |
| Swift | 5 language mode |

The target also lists macOS and visionOS as supported platforms, but the
design is built and tested for iPhone.

## Getting started

1. Clone the repo and open `Untitled Project.xcodeproj` in Xcode.
2. Select the `MyApp` scheme and an iPhone simulator or device.
3. Build and run (⌘R).

To try the open-phone layout without a foldable, run on an iPad simulator or
use any environment with a **regular** horizontal size class.

### Turning on iCloud sync

The code is ready for CloudKit, but the capability isn't added yet, so the
store currently stays local even with the sync toggle on. To turn it on:

1. Set your development team and a real bundle identifier in **Signing &
   Capabilities**.
2. Add the **iCloud** capability, enable **CloudKit**, and choose or create a
   container.
3. Add **Background Modes → Remote notifications** so changes arrive promptly.

## Project structure

```
MyApp/
├── MyApp.swift            App entry point; JournalRoot owns the model container
├── ContentView.swift      Chooses closed vs. open layout and routes between pages
├── ComposerView.swift     The writing page
├── EntriesListView.swift  Table of contents (prompt, months, entries, settings link)
├── EntryDetailView.swift  A single entry rendered as a page
├── SettingsView.swift     Handedness and iCloud sync settings
├── Entry.swift            SwiftData model, text parsing, sample entries
├── JournalStorage.swift   Model container setup and month grouping
├── Prompts.swift          Outer and rotating writing prompts
├── Settings.swift         UserDefaults keys and the TableOfContentsSide enum
├── Theme.swift            Paper and ink colors
└── Assets.xcassets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how the pieces fit
together and [docs/CHANGELOG.md](docs/CHANGELOG.md) for what's been built so far.

## Roadmap ideas

- Rename the project and target from the template defaults.
- Add the iCloud capability and verify sync across devices.
- Edit and delete entries.
- Unit tests (Swift Testing) for `Entry(text:)`, `excerpt`, and
  `MonthSection.group`.
- A dark "night paper" theme.

## License

No license has been chosen yet. All rights reserved until one is added.
