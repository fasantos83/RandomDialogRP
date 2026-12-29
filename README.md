# RandomDialogRP

RandomDialogRP is a World of Warcraft roleplay addon for sending race-themed or
custom dialogue with a chosen emote.

## Features

- Detects your character's race and includes themed phrases for supported races.
- Lets you optionally choose a class for class-specific phrases, while keeping
  race-wide phrases as a fallback.
- Lets you send phrases through Say, Yell, Whisper, or Group chat.
- Replaces `%s` in a phrase with your target's first name, or `friend` if you
  have no target. Configure the default no-target term and optional
  Shift/Ctrl/Alt alternatives in the **Wildcards** tab.
- Chooses a phrase at random and avoids immediate repeats when alternatives
  exist.
- Supports custom phrases, categories, category icons, and per-phrase emotes.
- Provides a bindable wheel for category actions and standalone emotes.
- Includes searchable phrases and multi-line previews for longer text.
- Organizes phrase, category, language, and profile controls in the phrase
  manager's tabs.
- Supports named profiles for saving different phrase collections and settings.
- Includes English and Brazilian Portuguese localization.
- Provides a movable main panel and draggable minimap button.
- Warns in chat when another addon user reports a newer version.

## Opening the Addon

- Click the RandomDialogRP button around the minimap.
- Use `/rp` to show or hide the main panel.
- Use `/rp config` or `/rp edit` to open the phrase manager.

The tutorial appears on first use and after a major or minor version update.
It can also appear after a feature update, and can always be reopened with
**Settings > Tutorial**.

## Version Notifications

The addon exchanges version numbers with other users in your party, raid, and
guild. If it hears a newer version, it shows your version and the reported
version once per login or UI reload. This is a peer report, not a direct check
of a download site; it only works when another user with this feature is
reachable. Check your usual addon download source for the update.

To reach more players on your realm, opt in under **Settings > Join shared
update channel**. This joins a shared chat channel for addon messages and shares
your installed version there. The setting is off by default and applies across
profiles; turn it off to leave the channel. The channel may be unavailable in
instances or if the game refuses the join.

## Sending Dialogue

1. Select a race and optionally a class from the main panel. Choose **None** to
   use race-wide phrases only.
2. Choose Say, Yell, Whisper, or Group as the chat channel. Group automatically
   uses instance, raid, or party chat, falling back to Say when you are solo.
   Whisper falls back to Say when you have no target selected.
3. Click a category button to send a random phrase from that category.

Dialogue is only sent when you click a quick action; the addon does not respond
automatically. Hover over an action to see the total available phrases and the
class/race breakdown for the current selection.

Use the view button beside the settings button to switch the main panel between
categories and standalone emotes. Emote buttons perform the selected WoW emote
without sending a phrase; use the arrows to change pages of up to ten emotes.
The panel uses the emotes configured in the **Wheel** tab. Its category view
continues to show all categories, even those omitted from the wheel.

When both class-specific and race-wide phrases are available, the addon chooses
from the class-specific phrases 80% of the time and from the race-wide phrases
20% of the time. The phrase manager has its own race and class selectors, so
you can edit another combination without changing the main panel selection.

For Say, Yell, and Group, `%s` is replaced with your target's name or, without a
target, the default no-target term from the **Wildcards** tab. Holding Shift,
Ctrl, or Alt while clicking an action uses that modifier's configured
alternative when one is set; blank alternatives use the default. If multiple
modifiers are held, Shift takes priority over Ctrl, then Alt. Wildcard terms
are saved per profile. A blank default still falls back to `friend`. Whisper
requires a player when a target is selected. The phrase's assigned emote is
performed automatically.

## Emote Wheel

Assign **Toggle Emote Wheel** in WoW's Key Bindings under RandomDialogRP.
The wheel shows up to ten options per page. Its center button displays the
current view and switches between categories and emotes; the side arrows
change pages. Category buttons show their configured icons and send a random
phrase using the current main-panel settings. Emote buttons perform the
selected WoW emote without a phrase. Hover over an option to see its full name.
Drag the wheel's title to move it; its position is saved per profile.
Press Escape or click outside the wheel to close it. Mouse input outside the
wheel remains available for normal movement and interaction.

Open the manager's **Wheel** tab to add, remove, and reorder buttons in each
view. Removing a button does not delete the category, its phrases, or the emote.
Category choices are saved per personality and new categories appear
automatically. Emote choices are shared by personalities within the profile.
The main panel and wheel share their current view; switching either one or using
the **Settings** tab changes both. The view is saved per profile. The wheel can
remember the last page where an option was selected separately for each view;
the main panel's emote page is independent.
Older saved `LOL`, `SORRY`, and `YES` selections use the equivalent WoW emotes.
Unsupported legacy wheel entries, such as `CHEST`, are omitted. For a phrase
using an unsupported emote, choose a replacement in the phrase picker.

## Managing Phrases and Categories

Open the phrase manager with `/rp config`. Its tabs and section dividers group
category, phrase, wheel, wildcard, and general settings.

- In **Phrases**, choose a category, search its phrases, and add, edit, or
  remove phrases. Select a personality, category, race, and optional class to
  manage that combination. Use **None** for race-wide phrases, and use the
  emote picker beside a phrase to change its emote.
- Longer phrases wrap in the list preview. When editing, use **Update** to save
  or **Cancel** to discard the edit.
- In **Categories**, select the active personality and a category to edit, or
  click **Add** to start a new one. Set its name, icon, and target, then click
  **Save** or **Update**. **Cancel** discards the draft, as does changing the
  category, personality, or profile. Built-in categories cannot be deleted.
  Deleting a custom category also deletes its phrases and requires confirmation.

In **Categories**, set the target type to **All**, **Friendly**, or **Enemy**.
New and existing categories default to All unless another target is saved.
Friendly and Enemy use the game's relationship to a player or NPC target;
neutral targets match neither. With a mismatched target, Say, Yell, and Group use the
configured no-target wildcard and skip the emote, while Whisper is blocked.
With no target, normal no-target behavior applies. These settings belong to
each personality and profile.

## Profiles and Settings

In the **Settings** tab, choose English or Brazilian Portuguese and manage
profiles. On first login after this feature is installed, each character gets
a new profile named `Character-Realm`, with its race and supported class
detected automatically. Existing profiles are preserved; if the name is
already in use, a numbered suffix is added. Each character remembers its
selected profile, and profiles can still be shared by loading them manually.
Profiles can be created, saved, loaded, renamed, and deleted.
Deleting a profile requires confirmation; the Default profile cannot be deleted.
Each profile also has its own personalities, which are separate phrase
collections. Select a personality to switch collections, or enter a name and
choose **Create** to make a copy of the active personality. Personalities can
be renamed or deleted; the Default personality is protected.

## Resetting Saved Data

Click **Reset All Data** at the bottom of the phrase manager and confirm the
prompt to restore default phrases and settings. You can also open the
confirmation with:

```text
/rp reset
```

Use **Save & Reload** to reload the interface after making changes.

## Installation

Download or copy the `RandomDialogRP` folder into your World of Warcraft
installation's `Interface\AddOns\` directory, then enable **RandomDialogRP**
from the character selection AddOns menu. The exact game folder depends on
your installation.

## Development

The TOC defines module load order. Phrase data, actions, group routing, and
emote support live in `core`; manager and panel controls live in `ui`.

To copy the addon into a local WoW installation, run:

```powershell
.\tools\copy-to-wow.ps1 -Destination 'C:\Games\World of Warcraft\_forever_\Interface\AddOns\RandomDialogRP'
```

Replace the destination with your addon folder. After a successful copy, the
script remembers the destination in `%LOCALAPPDATA%\RandomDialogRP` and reuses
it when run without `-Destination`. Supply a new destination to replace it;
if none has been saved, the script prompts for one. Add `-WhatIf` to preview
the copy without changing the saved destination. The script does not remove
old files from the destination.

The Lua tests can be run from the repository root with Lua 5.1, one file per
process: `tests\quick_actions.lua`, `tests\manager_ui.lua`, `tests\wheel.lua`,
`tests\profile_settings.lua`, `tests\version_check.lua`,
`tests\data_migration.lua`, and `tests\startup.lua`. Alternatively,
with Python and the `lupa` package installed:

```powershell
python -c "from lupa.lua51 import LuaRuntime; files=['tests\\quick_actions.lua','tests\\manager_ui.lua','tests\\wheel.lua','tests\\profile_settings.lua','tests\\version_check.lua','tests\\data_migration.lua','tests\\startup.lua']; [(print('Running '+f, flush=True), LuaRuntime().execute('dofile([['+f+']])')) for f in files]"
```

Run the copy-script tests with `.\tests\copy_to_wow.ps1` in PowerShell.
