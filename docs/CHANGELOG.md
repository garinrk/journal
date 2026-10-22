# Changelog

## Unreleased

### Changed

- Renamed the Xcode project, target, and source folder from the template
  defaults (`Untitled Project` / `MyApp`) to `Journal`.

## 2026-10-22 — Initial prototype

First working version of the journal.

### Added

- Closed-phone composer with a blinking caret, a prompt that shrinks and rises
  while writing, auto-scroll, and a **commit** button.
- Open-phone two-page layout: table of contents beside an entry, the composer,
  or settings.
- Table of contents grouped by month, with the selected entry highlighted.
- Entry detail page with date, title, paragraphs, and a closing rule.
- Rotating writing prompts on the open phone, paused while composing.
- SwiftData `Entry` model; the first line of composer text becomes the title.
- Optional iCloud (CloudKit) sync, with a local-only fallback if CloudKit
  setup fails.
- Settings for table of contents side (left/right) and iCloud sync, with an
  iCloud status message.
- Example entries on first launch that are never saved or synced.
- Paper and ink color theme; Dynamic Type scaling for composer titles.

### Known gaps

- The iCloud capability isn't added to the target yet, so sync is local-only.
- Entries can't be edited or deleted.
- No automated tests yet.
