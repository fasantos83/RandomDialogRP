local mock = dofile("tests\\support\\ui_mock.lua")
local sent, performedEmotes = mock.sent, mock.performedEmotes
mock.loadUI()

local button = CreateActionButton("greeting", 0, 0)
button.scripts.OnEnter(button)
assert(GameTooltip.lines[2] == "Available phrases: 3")
assert(GameTooltip.lines[3] == "Class: 2 | Race: 1")
assert(#sent == 0)

local originalRandom = math.random
math.random = function(minimum) return minimum or 0.1 end
button.scripts.OnClick(button)
math.random = originalRandom
assert(#sent == 1 and sent[1] == "Class one")

currentClass = "NONE"
button.scripts.OnEnter(button)
assert(GameTooltip.lines[2] == "Available phrases: 1")
assert(GameTooltip.lines[3] == "Class: 0 | Race: 1")
button.scripts.OnClick(button)
assert(#sent == 2 and sent[2] == "Race one")

table.insert(RandomDialogRP_CustomDB.Default.greeting.races.Human.phrases, "Race two")
button.scripts.OnEnter(button)
assert(GameTooltip.lines[2] == "Available phrases: 2")

local empty = CreateActionButton("empty", 0, 0)
empty.scripts.OnEnter(empty)
assert(GameTooltip.lines[2] == "Available phrases: 0")
assert(GameTooltip.lines[4] == L("noPhrases"))
assert(next(RandomDialogRP_CustomDB.Default.empty.races) == nil)
assert(next(RandomDialogRP_CustomDB.Default.empty.classes) == nil)

local original = RandomDialogRP_CustomDB.Default.greeting
RandomDialogRP_CustomDB.Default.renamed = original
RandomDialogRP_CustomDB.Default.greeting = nil
RandomDialogRP_CustomDB.Default.categoryOrder = { "renamed", "empty" }
selectedCategory = "renamed"
RefreshManagerUI()

local originalPrint = print
local messages = {}
RandomDialogRP_CustomDB.Default.renamed.classes.MAGE.phrases = { "Hello, %s!" }
RandomDialogRPDB.wildcardTerms = {
    default = "friend",
    shift = "friends",
    ctrl = "pal",
    alt = "folks"
}
currentClass = "MAGE"
RandomDialogRPDB.chatChannel = "SAY"
local modifierState = {}
IsShiftKeyDown = function() return modifierState.shift == true end
IsControlKeyDown = function() return modifierState.ctrl == true end
IsAltKeyDown = function() return modifierState.alt == true end
local function sendWildcard(modifiers, expected)
    modifierState = modifiers or {}
    local original = math.random
    math.random = function(minimum) return minimum or 0.1 end
    ExecuteRP("renamed")
    math.random = original
    assert(sent[#sent] == expected)
end
sendWildcard({}, "Hello, friend!")
sendWildcard({ shift = true }, "Hello, friends!")
sendWildcard({ ctrl = true }, "Hello, pal!")
sendWildcard({ alt = true }, "Hello, folks!")
sendWildcard({ shift = true, ctrl = true }, "Hello, friends!")
modifierState = { shift = true }
RandomDialogRPDB.wildcardTerms.shift = ""
sendWildcard({ shift = true }, "Hello, friend!")
UnitExists = function(unit) return unit == "target" end
UnitFullName = function() return "Lysa", "Realm" end
sendWildcard({ shift = true }, "Hello, Lysa!")
local relationship = "enemy"
UnitIsFriend = function() return relationship == "friendly" end
UnitIsEnemy = function() return relationship == "enemy" end
UnitIsPlayer = function() return true end
local category = RandomDialogRP_CustomDB.Default.renamed
local emotesBefore = #performedEmotes
sendWildcard({}, "Hello, Lysa!")
assert(#performedEmotes == emotesBefore + 1)

category.targetType = "friendly"
RandomDialogRPDB.wildcardTerms.shift = "friends"
emotesBefore = #performedEmotes
sendWildcard({ shift = true }, "Hello, friends!")
relationship = "neutral"
sendWildcard({}, "Hello, friend!")
assert(#performedEmotes == emotesBefore)
relationship = "friendly"
sendWildcard({}, "Hello, Lysa!")
assert(#performedEmotes == emotesBefore + 1)

category.targetType = "enemy"
emotesBefore = #performedEmotes
sendWildcard({}, "Hello, friend!")
relationship = "neutral"
sendWildcard({}, "Hello, friend!")
assert(#performedEmotes == emotesBefore)
relationship = "enemy"
sendWildcard({}, "Hello, Lysa!")
assert(#performedEmotes == emotesBefore + 1)

RandomDialogRPDB.chatChannel = "WHISPER"
relationship = "friendly"
local sentBeforeMismatch = #sent
emotesBefore = #performedEmotes
messages = {}
print = function(message) table.insert(messages, message) end
ExecuteRP("renamed")
print = originalPrint
assert(#sent == sentBeforeMismatch and #performedEmotes == emotesBefore)
assert(#messages == 1 and string.find(messages[1], L("categoryTargetWhisperMismatch"), 1, true))
relationship = "enemy"
sendWildcard({}, "Hello, Lysa!")

RandomDialogRPDB.chatChannel = "SAY"
UnitExists = function() return false end
emotesBefore = #performedEmotes
sendWildcard({}, "Hello, friend!")
assert(#performedEmotes == emotesBefore + 1)
category.targetType = "invalid"
sentBeforeMismatch = #sent
messages = {}
print = function(message) table.insert(messages, message) end
ExecuteRP("renamed")
print = originalPrint
assert(#sent == sentBeforeMismatch and #messages == 1)
assert(string.find(messages[1], L("categoryTargetInvalid"), 1, true))
category.targetType = nil
UnitExists = function() return false end
UnitFullName = nil
UnitIsPlayer = nil

print("quick action and target tests passed")
