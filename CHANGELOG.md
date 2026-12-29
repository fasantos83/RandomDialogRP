## 4.3.2 - 2026-12-29

### Added

- Create a character-named profile on first login, detecting the character's
  race and supported class while preserving existing profiles.

### Changed

- Fall back to Say for Group chat when solo and for Whisper without a target.
- Remember each character's selected profile and allow profiles to be shared.
- Refactored settings controls and their tests.

### Fixed

- Avoid saving wildcard settings when the manager refreshes their fields.

## 4.3.1 - 2026-12-09

### Added

- Added a Group chat option that selects instance, raid, or party chat.

### Changed

- Reorganized phrase, emote, and group logic and improved manager tab structure.
- Updated the copy script to remember the last successful destination.

## 4.3.0 - 2026-12-04

### Added

- Added peer-based version notifications for party, raid, and guild, with an
  optional shared update channel.
- Added friendly, enemy, and all target settings for categories.
- Added a main-panel switch between category actions and configured emotes.

### Changed

- Moved category management to its own tab with a new add and edit workflow.
- Organized manager controls with section dividers and updated the tutorial.
- Split manager UI modules and tests, and made the local copy script portable.

## 4.2.1 - 2026-12-02

### Added

- Added a Wildcards tab for configuring a profile's no-target term and
  optional Shift, Ctrl, and Alt alternatives.

### Changed

- Reordered the phrase manager tabs to Phrases, Wheel, Wildcards, and Settings.
- Updated the tutorial with wildcard configuration instructions.

## 4.2.0 - 2026-11-26

### Added

- Added a bindable, movable emote wheel with category actions, standalone
  emotes, category icons, tooltips, and ten buttons per page.
- Added a Wheel tab for choosing and ordering buttons per personality or
  profile, and settings for the opening view and remembering selected pages.
- Added click-outside dismissal while allowing normal mouse interaction.

### Changed

- Updated the tutorial with wheel instructions.

### Fixed

- Corrected unsupported emote tokens and mapped saved slash aliases to their
  WoW Forever equivalents.

## 4.1.1 - 2026-11-26

### Changed

- Internal development improvements.

## 4.1.0 - 2026-11-26

### Added

- Added a profile-specific minimap button visibility setting and `/rp minimap`
  command to show the button again.
- Added quick-action tooltips with available phrase counts and a class/race
  breakdown.
- Added a No emote option for individual phrases and help for the `%s` target
  name placeholder.

### Changed

- Redesigned the tutorial with scrollable sections and examples, and made it
  reappear for major/minor releases and tutorial feature updates.
- Improved settings window layering, Escape behavior, and emote picker
  appearance and dismissal.
- Positioned the minimap button along the minimap's outer rim.

### Fixed

- Prevented renaming a category to its existing name from reporting a change
  or deleting a custom category.

## 4.0.0 - 2026-11-13

### Added

- Added a first-use tutorial explaining the phrase hierarchy and addon workflow,
  with a Tutorial button in Settings to reopen it.
- Added personality, category, race, and class selectors to phrase management.

### Changed

- Reorganized the manager into Phrases and Settings tabs, moving personality
  and category management into Settings alongside profiles and language.
- Refreshed the main and manager panels with an opaque, Leatrix Plus-inspired
  style and made Personality the first main-panel selector.
- Expanded phrase selection to favor class-specific phrases while retaining
  race-wide phrases for variety and when class phrases are unavailable.
