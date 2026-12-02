# RandomDialogRP

RandomDialogRP is a World of Warcraft roleplay addon for sending race-themed or
custom dialogue with a chosen emote.

## Features

- Detects your character's race and includes themed phrases for supported races.
- Lets you optionally choose a class for class-specific phrases, while keeping
  race-wide phrases as a fallback.
- Lets you send phrases through Say, Yell, or Whisper.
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

## Opening the Addon

- Click the RandomDialogRP button around the minimap.
- Use `/rp` to show or hide the main panel.
- Use `/rp config` or `/rp edit` to open the phrase manager.

The tutorial appears on first use and after a major or minor version update.
It can also appear after a feature update, and can always be reopened with
**Settings > Tutorial**.

## Sending Dialogue

1. Select a race and optionally a class from the main panel. Choose **None** to
   use race-wide phrases only.
2. Choose Say, Yell, or Whisper as the chat channel.
3. Click a category button to send a random phrase from that category.

Dialogue is only sent when you click a quick action; the addon does not respond
automatically. Hover over an action to see the total available phrases and the
class/race breakdown for the current selection.

When both class-specific and race-wide phrases are available, the addon chooses
from the class-specific phrases 80% of the time and from the race-wide phrases
20% of the time. The phrase manager has its own race and class selectors, so
you can edit another combination without changing the main panel selection.

For Say and Yell, `%s` is replaced with your target's name or, without a
target, the default no-target term from the **Wildcards** tab. Holding Shift,
Ctrl, or Alt while clicking an action uses that modifier's configured
alternative when one is set; blank alternatives use the default. If multiple
modifiers are held, Shift takes priority over Ctrl, then Alt. Wildcard terms
are saved per profile. Whisper still requires a player target. The phrase's
assigned emote is performed automatically.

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
The **Settings** tab controls which view the wheel opens in and can remember
the last page where an option was selected separately for each view. This
setting and the remembered pages are saved per profile.
Older saved `LOL`, `SORRY`, and `YES` selections use the equivalent WoW emotes.
Unsupported legacy wheel entries, such as `CHEST`, are omitted. For a phrase
using an unsupported emote, choose a replacement in the phrase picker.

## Managing Phrases and Categories

Open the phrase manager with `/rp config`.

- In **Phrases**, choose a category, search its phrases, and add, edit, or
  remove phrases. Select a personality, category, race, and optional class to
  manage that combination. Use **None** for race-wide phrases, and use the
  emote picker beside a phrase to change its emote.
- Longer phrases wrap in the list preview. When editing, use **Update** to save
  or **Cancel** to discard the edit.

## Profiles and Settings

In the **Settings** tab, choose English or Brazilian Portuguese, manage
profiles, and add, rename, delete, or choose an icon for categories.
Built-in categories cannot be deleted. Deleting a custom category also deletes
its phrases and requires confirmation. Profiles can be created, saved, loaded,
renamed, and deleted.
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
