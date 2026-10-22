# Architecture

The app is a small SwiftUI app with a single SwiftData model. There are no
view models; views read the store with `@Query` and settings with
`@AppStorage`.

## App launch and storage

`MyApp` shows `JournalRoot`, which builds the `ModelContainer` in a
`.task(id: syncWithICloud)`. Changing the iCloud setting re-runs the task and
reopens the store with the new configuration.

`JournalStorage.makeContainer(syncWithICloud:)`:

1. Opens a store named `"Journal"` with `cloudKitDatabase: .automatic` when sync
   is on, or `.none` when it's off.
2. If that fails (for example, CloudKit isn't set up), falls back to a
   local-only store so the journal still works.
3. Only crashes if even the local store can't be opened.

Because CloudKit mirroring is supported, the `Entry` model follows its rules:
every attribute has a default value and there are no unique constraints.

## Data model

```swift
@Model final class Entry {
    var id: UUID
    var date: Date
    var title: String
    var body: String
}
```

- `Entry(text:)` turns composer text into an entry. The first line becomes the
  title and the rest becomes the body. It returns `nil` for blank text.
- `excerpt` is the first sentence of the body, shown in the table of contents.
- `paragraphs` splits the body on line breaks for the detail page.
- `makeSamples()` returns a fresh set of example entries dated relative to
  today. A new set is made on each call because a model object can only belong
  to one context.

`MonthSection.group(_:)` groups entries by calendar month, newest first.

## Layout: closed vs. open

`ContentView` uses the horizontal size class to stand in for the fold state:

| Size class | Device state | Shows |
| --- | --- | --- |
| compact | Closed | `ComposerView` with the fixed outer prompt |
| regular | Open | Table of contents + content page side by side |

In the open layout, the content page is driven by `ContentView.Page`:

| Page | Content |
| --- | --- |
| `.entry(id)` | `EntryDetailView` for that entry |
| `.composer` | `ComposerView` with the current rotating prompt |
| `.settings` | `SettingsView` |
| `nil` | The newest entry, or the composer if there are none |

After a commit from the open composer, the page switches to the new entry.
The `tableOfContentsSide` setting decides whether the table of contents is on
the left or right.

## Example entries

Until the first commit, `ContentView` shows sample entries held in `@State`.
They're never inserted into the store, so they don't persist or sync. They go
away when either:

- the user commits an entry (`hasWrittenFirstEntry` is set), or
- real entries arrive from another device via iCloud.

## Prompts

- `Prompts.outside` — the fixed closed-phone prompt.
- `Prompts.rotating` — prompts for the open phone. `ContentView` advances the
  index every 8 seconds with a crossfade, but skips while the composer is
  showing so the title doesn't change mid-thought.

## Composer behavior

- A borderless, centered, multi-line `TextField` so text appears right on the
  page.
- A blinking `_` overlay (530 ms step blink, like a terminal caret) invites the
  first tap.
- When writing starts, the title shrinks, fades slightly, and rises to about a
  quarter of the screen height using `onGeometryChange` measurements, so the
  prompt stays visible above the keyboard.
- The view auto-scrolls to keep the current line visible.
- The **commit** button slides up from the bottom while writing and is
  disabled for blank text.
- Title sizes use `@ScaledMetric` so they follow Dynamic Type.

## Settings

Stored in `UserDefaults` via `@AppStorage`, with keys in `SettingsKey`:

| Key | Type | Default | Purpose |
| --- | --- | --- | --- |
| `tableOfContentsSide` | `TableOfContentsSide` | `.left` | Which page the table of contents sits on |
| `syncWithICloud` | `Bool` | `true` | Use CloudKit mirroring |
| `hasWrittenFirstEntry` | `Bool` | `false` | Hides the example entries |

`SettingsView` reports iCloud status by checking
`FileManager.default.ubiquityIdentityToken`.

## Visual design

Defined in `Theme.swift`:

| Color | Use |
| --- | --- |
| `paper` | Warm off-white background |
| `ink` | Warm near-black text |
| `inkSecondary` | `ink` at 55% for dates, excerpts, prompts |
| `selectionDot` | Muted green dot on the selected entry |

The app forces light appearance and uses lowercase UI copy for a calm,
handwritten feel.

## Previews

`PreviewData.container` is an in-memory store filled with sample entries.
`ContentView` has a populated preview and a "First launch" preview with an
empty store.
