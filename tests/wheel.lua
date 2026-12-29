local mock = dofile("tests\\support\\ui_mock.lua")
local namedFrames = mock.namedFrames
local sent, performedEmotes, findDivider = mock.sent, mock.performedEmotes, mock.findDivider
mock.loadUI()
local settingsControls = RandomDialogRP_ManagerSettings.controls
local emoteWheelModeDropDown = settingsControls.emoteWheelModeDropDown
local emoteWheelRememberPage = settingsControls.emoteWheelRememberPage

local original = RandomDialogRP_CustomDB.Default.greeting
RandomDialogRP_CustomDB.Default.renamed = original
RandomDialogRP_CustomDB.Default.greeting = nil
RandomDialogRP_CustomDB.Default.categoryOrder = { "renamed", "empty" }
RandomDialogRP.Manager.category = "renamed"
RefreshManagerUI()

RandomDialogRP_CustomDB.Default.renamed.classes.MAGE.phrases = { "Hello, %s!" }
local originalPrint = print
local messages = {}

RandomDialogRP_CustomDB.Default.categoryOrder = { "renamed", "empty" }
RandomDialogRP_CustomDB.Default.renamed.icon = "Interface\\Icons\\INV_Misc_QuestionMark"
RandomDialogRPDB.emoteWheelMode = "categories"
RandomDialogRP_ToggleEmoteWheel()
local wheel = namedFrames.RandomDialogRPEmoteWheelFrame
local wheelModeButton = namedFrames.RandomDialogRPEmoteWheelModeButton
local firstWheelOption = namedFrames.RandomDialogRPEmoteWheelOption1
local mainModeButton = namedFrames.RandomDialogRPMainModeButton
assert(wheel:IsShown())
assert(firstWheelOption:GetText() == "renamed")
assert(wheel.mouseEnabled == false)
assert(wheel.width == 460 and wheel.height == 460)
assert(wheel.events.GLOBAL_MOUSE_DOWN)
local wheelBody = namedFrames.RandomDialogRPEmoteWheelBody
wheelBody.center, wheelBody.scale = { 500, 300 }, 0.5
mock.setCursor(360, 150)
wheel.scripts.OnEvent(wheel, "GLOBAL_MOUSE_DOWN", "LeftButton")
assert(wheel:IsShown())
mock.setCursor(361, 150)
local wheelDragHandle = namedFrames.RandomDialogRPEmoteWheelDragHandle
wheelDragHandle.mouseOver = true
wheel.scripts.OnEvent(wheel, "GLOBAL_MOUSE_DOWN", "LeftButton")
assert(wheel:IsShown())
wheelDragHandle.mouseOver = false
firstWheelOption.mouseOver = true
wheel.scripts.OnEvent(wheel, "GLOBAL_MOUSE_DOWN", "LeftButton")
assert(wheel:IsShown())
firstWheelOption.mouseOver = false
wheel.scripts.OnEvent(wheel, "GLOBAL_MOUSE_DOWN", "RightButton")
assert(not wheel:IsShown() and not wheel.events.GLOBAL_MOUSE_DOWN)
RandomDialogRP_ToggleEmoteWheel()
assert(wheel.events.GLOBAL_MOUSE_DOWN)
mock.setCursor(330, 230)
wheel.scripts.OnEvent(wheel, "GLOBAL_MOUSE_DOWN", "LeftButton")
assert(not wheel:IsShown() and not wheel.events.GLOBAL_MOUSE_DOWN)
RandomDialogRP_ToggleEmoteWheel()
mock.setCursor(0, 0)
local dragHandle = namedFrames.RandomDialogRPEmoteWheelDragHandle
assert(dragHandle.mouseEnabled and dragHandle.dragButton == "LeftButton")
dragHandle.scripts.OnEnter(dragHandle)
assert(GameTooltip.lines[1] == L("emoteWheelDragTooltip"))
dragHandle.scripts.OnLeave(dragHandle)
local savesBeforeDrag = mock.saveCount()
dragHandle.scripts.OnDragStart()
assert(wheel.moving)
wheel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 120, -80)
dragHandle.scripts.OnDragStop()
assert(not wheel.moving and wheel.userPlaced == false)
assert(mock.saveCount() == savesBeforeDrag + 1)
local wheelPosition = RandomDialogRPDB.emoteWheel.position
assert(wheelPosition.point == "TOPLEFT" and wheelPosition.relativePoint == "TOPLEFT")
assert(wheelPosition.xOfs == 120 and wheelPosition.yOfs == -80)
wheel:Hide()
assert(mock.saveCount() == savesBeforeDrag + 1)
RandomDialogRP_ToggleEmoteWheel()
assert(wheel.point[1] == "TOPLEFT" and wheel.point[4] == 120 and wheel.point[5] == -80)
local originalWheelConfig = RandomDialogRPDB.emoteWheel
RandomDialogRPDB.emoteWheel = { categories = {} }
RandomDialogRP_Wheel.RestorePosition()
assert(wheel.point[1] == "CENTER" and wheel.point[4] == 0 and wheel.point[5] == 0)
RandomDialogRPDB.emoteWheel = originalWheelConfig
RandomDialogRP_Wheel.RestorePosition()
assert(wheel.point[1] == "TOPLEFT" and wheel.point[4] == 120)
dragHandle.scripts.OnDragStart()
wheel:SetPoint("BOTTOM", UIParent, "BOTTOM", 30, 40)
wheel:Hide()
assert(not wheel.moving and RandomDialogRPDB.emoteWheel.position.point == "BOTTOM")
assert(mock.saveCount() == savesBeforeDrag + 2)
RandomDialogRP_ToggleEmoteWheel()
assert(wheel.point[1] == "BOTTOM" and wheel.point[4] == 30 and wheel.point[5] == 40)
assert(wheel.backgroundCircle.color[4] == 0.75)
assert(wheel.backgroundCircle.mask.texture == "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
assert(firstWheelOption.icon.texture == RandomDialogRP_CustomDB.Default.renamed.icon)
assert(wheelModeButton:GetText() == L("emoteWheelCategories"))
RandomDialogRP_CustomDB.Default.renamed.label = "A category name too long for the wheel button"
RandomDialogRP_Wheel.Refresh()
firstWheelOption.scripts.OnEnter(firstWheelOption)
assert(GameTooltip.shown and GameTooltip.lines[1] == "A category name too long for the wheel button")
firstWheelOption.scripts.OnLeave(firstWheelOption)
assert(not GameTooltip.shown)
RandomDialogRP_CustomDB.Default.renamed.label = "renamed"
RandomDialogRP_Wheel.Refresh()
local sentBeforeWheelAction = #sent
local emotesBeforeWheelAction = #performedEmotes
RandomDialogRP_CustomDB.Default.renamed.targetType = "friendly"
UnitExists = function(unit) return unit == "target" end
UnitFullName = function() return "Enemy", "Realm" end
UnitIsFriend = function() return false end
firstWheelOption.scripts.OnClick(firstWheelOption)
assert(#sent == sentBeforeWheelAction + 1)
assert(sent[#sent] == "Hello, friend!" and #performedEmotes == emotesBeforeWheelAction)
assert(not wheel:IsShown() and not wheel.events.GLOBAL_MOUSE_DOWN)
RandomDialogRP_CustomDB.Default.renamed.targetType = nil
UnitExists = function() return false end
UnitFullName = nil

RandomDialogRP_ToggleEmoteWheel()
wheelModeButton.scripts.OnClick(wheelModeButton)
assert(RandomDialogRPDB.emoteWheelMode == "emotes")
assert(wheelModeButton:GetText() == L("emoteWheelEmotes"))
assert(mainModeButton:GetText() == L("emoteWheelEmotes"))
assert(emoteWheelModeDropDown.text == L("emoteWheelEmotes"))
local firstMainEmote = namedFrames.RandomDialogRPMainEmoteButton1
local nextMainPage = namedFrames.RandomDialogRPMainEmoteNextButton
local previousMainPage = namedFrames.RandomDialogRPMainEmotePreviousButton
assert(firstMainEmote:IsShown() and firstMainEmote:GetText() == "AGREE")
assert(nextMainPage:IsShown() and previousMainPage:IsShown())
assert(frame.height == 326)
firstMainEmote.scripts.OnEnter(firstMainEmote)
assert(GameTooltip.lines[1] == "AGREE")
firstMainEmote.scripts.OnLeave(firstMainEmote)
local sentBeforeMainEmote = #sent
firstMainEmote.scripts.OnClick(firstMainEmote)
assert(performedEmotes[#performedEmotes] == "AGREE" and #sent == sentBeforeMainEmote)
assert(wheel:IsShown())
nextMainPage.scripts.OnClick()
assert(firstMainEmote:GetText() == "CHEER")
assert(firstWheelOption:GetText() == "AGREE")
local mainPageLabel
for _, region in ipairs(frame.regions or {}) do
    if region:GetText() == string.format(L("emoteWheelPage"), 2, math.ceil(#RandomDialogRP.Emotes.options / 10)) then
        mainPageLabel = region
    end
end
assert(mainPageLabel)
RandomDialogRPDB.language = "ptBR"
RefreshMainPanelLabels()
assert(mainPageLabel:GetText() == string.format(L("emoteWheelPage"), 2, math.ceil(#RandomDialogRP.Emotes.options / 10)))
RandomDialogRPDB.language = "enUS"
RefreshMainPanelLabels()
previousMainPage.scripts.OnClick()
assert(firstMainEmote:GetText() == "AGREE")
previousMainPage.scripts.OnClick()
assert(firstMainEmote:GetText() == RandomDialogRP.Emotes.options[(math.ceil(#RandomDialogRP.Emotes.options / 10) - 1) * 10 + 1])
local savedMainEmotes = RandomDialogRPDB.emoteWheel.emotes
RandomDialogRPDB.emoteWheel.emotes = { "WAVE" }
RefreshActionButtons()
assert(firstMainEmote:GetText() == "WAVE" and not nextMainPage:IsShown())
RandomDialogRPDB.emoteWheel.emotes = savedMainEmotes
RefreshActionButtons()
assert(firstMainEmote:GetText() == "AGREE")
mainModeButton.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheelMode == "categories")
assert(wheelModeButton:GetText() == L("emoteWheelCategories"))
assert(buttonTexts.renamed.btn:IsShown() and not firstMainEmote:IsShown())
assert(not nextMainPage:IsShown() and not previousMainPage:IsShown())
mainModeButton.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheelMode == "emotes")
assert(wheelModeButton:GetText() == L("emoteWheelEmotes"))
assert(namedFrames.RandomDialogRPMainEmoteButton1 == firstMainEmote)
RandomDialogRP_Wheel.SetMode("categories")
assert(mainModeButton:GetText() == L("emoteWheelCategories"))
assert(wheelModeButton:GetText() == L("emoteWheelCategories"))
RandomDialogRP_Wheel.SetMode("emotes")
assert(firstWheelOption:GetText() == "AGREE")
assert(namedFrames.RandomDialogRPEmoteWheelOption10:GetText() == "CACKLE")
local topY = firstWheelOption.point[5]
local bottomY = namedFrames.RandomDialogRPEmoteWheelOption6.point[5]
assert(topY - namedFrames.RandomDialogRPEmoteWheelOption2.point[5] >= 40)
assert(topY - namedFrames.RandomDialogRPEmoteWheelOption10.point[5] >= 40)
assert(namedFrames.RandomDialogRPEmoteWheelOption5.point[5] - bottomY >= 40)
assert(namedFrames.RandomDialogRPEmoteWheelOption7.point[5] - bottomY >= 40)
assert(not firstWheelOption.icon:IsShown())
local sentBeforeEmoteAction = #sent
firstWheelOption.scripts.OnClick(firstWheelOption)
assert(performedEmotes[#performedEmotes] == "AGREE")
assert(#sent == sentBeforeEmoteAction)
assert(not wheel:IsShown())

RandomDialogRP_ToggleEmoteWheel()
local nextWheelPage = namedFrames.RandomDialogRPEmoteWheelNextButton
assert(nextWheelPage:IsShown())
nextWheelPage.scripts.OnClick(nextWheelPage)
assert(firstWheelOption:GetText() == "CHEER")
firstWheelOption.scripts.OnEnter(firstWheelOption)
assert(GameTooltip.shown and GameTooltip.lines[1] == "CHEER")
firstWheelOption.scripts.OnLeave(firstWheelOption)

RandomDialogRP_ToggleEmoteWheel()
dofile("RandomDialogRP\\ui\\WheelEditor.lua")
wheelTab.scripts.OnClick()
local editor = RandomDialogRPWheelEditor
assert(RandomDialogRP.Manager.tab == "wheel" and editor:IsShown())
assert(findDivider(editor, -176))
assert(not categorySectionLabel:IsShown())
local included = editor.lists.included
local available = editor.lists.available
assert(included.rows[1].value == "renamed" and included.rows[2].value == "empty")
included.rows[2].up.scripts.OnClick()
assert(included.rows[1].value == "empty" and included.rows[2].value == "renamed")
included.rows[2].remove.scripts.OnClick()
assert(available.rows[1].value == "renamed")
assert(RandomDialogRP_CustomDB.Default.renamed == original)
RandomDialogRP_Wheel.SetMode("categories")
assert(buttonTexts.renamed.btn:IsShown())
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "empty")
assert(not namedFrames.RandomDialogRPEmoteWheelOption2:IsShown())
RandomDialogRP_ToggleEmoteWheel()
available.rows[1].add.scripts.OnClick()
assert(included.rows[2].value == "renamed")

wheelTab.scripts.OnClick()
RandomDialogRP_CustomDB.Other = { categoryOrder = { "renamed", "empty" } }
currentPersonality = "Other"
assert(RandomDialogRP_Wheel.GetEntries("categories")[1] == "renamed")
currentPersonality = "Default"
assert(RandomDialogRP_Wheel.GetEntries("categories")[1] == "empty")

editor.emoteButton.scripts.OnClick()
RandomDialogRP_Wheel.SetMode("emotes")
assert(included.rows[1].value == "AGREE")
included.rows[1].remove.scripts.OnClick()
assert(available.rows[1].value == "AGREE")
assert(RandomDialogRP_Wheel.GetEntries("emotes")[1] == "AMAZE")
assert(firstMainEmote:GetText() == "AMAZE")
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "AMAZE")
local beforeSelectedEmote = #sent
firstWheelOption.scripts.OnClick()
assert(performedEmotes[#performedEmotes] == "AMAZE" and #sent == beforeSelectedEmote)
currentPersonality = "Other"
assert(RandomDialogRP_Wheel.GetEntries("emotes")[1] == "AMAZE")
currentPersonality = "Default"
available.rows[1].add.scripts.OnClick()
assert(RandomDialogRP_Wheel.GetEntries("emotes")[#RandomDialogRP.Emotes.options] == "AGREE")
editor.categoryButton.scripts.OnClick()
included.rows[1].remove.scripts.OnClick()
included.rows[1].remove.scripts.OnClick()
assert(#RandomDialogRP_Wheel.GetEntries("categories") == 0)
RandomDialogRPDB.emoteWheelMode = "categories"
RandomDialogRP_ToggleEmoteWheel()
assert(not firstWheelOption:IsShown())
RandomDialogRP_ToggleEmoteWheel()
available.rows[1].add.scripts.OnClick()
assert(#RandomDialogRP_Wheel.GetEntries("categories") == 1)
RandomDialogRP_Profiles.Copy = function(values)
    local copy = {}
    for index, value in ipairs(values) do copy[index] = value end
    return copy
end
RandomDialogRP_Wheel.CopyPersonality("Default", "Other")
assert(RandomDialogRPDB.emoteWheel.categories.Other[1] == RandomDialogRPDB.emoteWheel.categories.Default[1])
assert(RandomDialogRPDB.emoteWheel.categories.Other ~= RandomDialogRPDB.emoteWheel.categories.Default)
RandomDialogRP_Wheel.RenamePersonality("Other", "RenamedPersonality")
assert(RandomDialogRPDB.emoteWheel.categories.Other == nil)
assert(RandomDialogRPDB.emoteWheel.categories.RenamedPersonality[1])
RandomDialogRP_Wheel.DeletePersonality("RenamedPersonality")
assert(RandomDialogRPDB.emoteWheel.categories.RenamedPersonality == nil)
SetManagerTab("phrases")
assert(not editor:IsShown() and categorySectionLabel:IsShown())

local savedWheel = { "YES", "CHEST", "LOL", "LAUGH", "UNKNOWN", "SORRY", "WAVE" }
RandomDialogRPDB.emoteWheel.emotes = savedWheel
local entries = RandomDialogRP_Wheel.GetEntries("emotes")
assert(table.concat(entries, ",") == "NOD,LAUGH,APOLOGIZE,WAVE")
assert(savedWheel[1] == "YES" and savedWheel[4] == "LAUGH")
RandomDialogRPDB.emoteWheelMode = "emotes"
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "NOD")
assert(namedFrames.RandomDialogRPEmoteWheelOption2:GetText() == "LAUGH")
firstWheelOption.scripts.OnClick()
assert(performedEmotes[#performedEmotes] == "NOD")
RandomDialogRP_Wheel.Move("emotes", 2, -1)
assert(table.concat(RandomDialogRP_Wheel.GetEntries("emotes"), ",") == "LAUGH,NOD,APOLOGIZE,WAVE")
RandomDialogRPDB.emoteWheel.emotes = {}
assert(#RandomDialogRP_Wheel.GetEntries("emotes") == 0)
RefreshActionButtons()
assert(not firstMainEmote:IsShown() and not nextMainPage:IsShown())
local emptyEmotesMessage
for _, region in ipairs(frame.regions or {}) do
    if region:GetText() == L("mainNoEmotes") then emptyEmotesMessage = region end
end
assert(emptyEmotesMessage and emptyEmotesMessage:IsShown())
RandomDialogRP_Wheel.Add("emotes", "WAVE")
assert(not emptyEmotesMessage:IsShown())
assert(firstMainEmote:IsShown() and firstMainEmote:GetText() == "WAVE")

local raceData = RandomDialogRP_CustomDB.Default.renamed.races.Human
local savedPhrases, savedEmote = raceData.phrases, raceData.emote
raceData.phrases, raceData.emote = { "Legacy" }, "YES"
currentClass = "NONE"
RandomDialogRP.ExecuteRP("renamed")
assert(performedEmotes[#performedEmotes] == "NOD")
raceData.phrases[1] = { text = "Legacy", emote = "SORRY" }
RandomDialogRP.ExecuteRP("renamed")
assert(performedEmotes[#performedEmotes] == "APOLOGIZE")
raceData.phrases[1].emote = "LOL"
RandomDialogRP.ExecuteRP("renamed")
assert(performedEmotes[#performedEmotes] == "LAUGH")
raceData.phrases[1].emote = false
local beforeChest = #performedEmotes
RandomDialogRP.ExecuteRP("renamed")
assert(#performedEmotes == beforeChest)
raceData.phrases[1].emote = "CHEST"
messages = {}
print = function(message) table.insert(messages, message) end
RandomDialogRP.ExecuteRP("renamed")
print = originalPrint
assert(#performedEmotes == beforeChest and #messages == 1)
assert(string.find(messages[1], "CHEST", 1, true))
raceData.phrases, raceData.emote = savedPhrases, savedEmote

local apiEmotes = {}
C_ChatInfo = { PerformEmote = function(emote)
    table.insert(apiEmotes, emote)
    return emote == "NOD"
end }
messages = {}
print = function(message) table.insert(messages, message) end
RandomDialogRP.Emotes.PerformEmote("YES")
RandomDialogRP.Emotes.PerformEmote("LAUGH")
print = originalPrint
assert(table.concat(apiEmotes, ",") == "NOD,LAUGH")
assert(#messages == 1 and string.find(messages[1], "NOD", 1, true))
C_ChatInfo = nil

MAXEMOTEINDEX = 3
EMOTE1_TOKEN, EMOTE2_TOKEN, EMOTE3_TOKEN = "WAVE", "HUG", "NOD"
RandomDialogRPDB.emoteWheel.emotes = { "CHEST", "HUG", "UNKNOWN", "YES" }
assert(table.concat(RandomDialogRP_Wheel.GetEntries("emotes"), ",") == "HUG,NOD")
messages = {}
print = function(message) table.insert(messages, message) end
RandomDialogRP.Emotes.PerformEmote("YES")
RandomDialogRP.Emotes.PerformEmote("UNKNOWN")
print = originalPrint
assert(performedEmotes[#performedEmotes] == "NOD")
assert(#messages == 1 and string.find(messages[1], "UNKNOWN", 1, true))
MAXEMOTEINDEX, EMOTE1_TOKEN, EMOTE2_TOKEN, EMOTE3_TOKEN = nil, nil, nil, nil

RandomDialogRPDB.emoteWheel = { categories = {} }
RandomDialogRPDB.emoteWheelMode = "emotes"
local savedRefreshProfileUI = RefreshProfileUI
RefreshProfileUI = function() end
SetManagerTab("settings")
RefreshProfileUI = savedRefreshProfileUI
RandomDialogRP_ManagerSettings.RefreshEmoteWheelSettingsUI()
assert(emoteWheelRememberPage:IsShown() and emoteWheelRememberPage.label:IsShown())
assert(not emoteWheelRememberPage:GetChecked())
RandomDialogRP_ToggleEmoteWheel()
nextWheelPage.scripts.OnClick()
assert(firstWheelOption:GetText() == "CHEER")
firstWheelOption.scripts.OnClick()
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "AGREE")
RandomDialogRP_ToggleEmoteWheel()

emoteWheelRememberPage:SetChecked(true)
local savesBeforeToggle = mock.saveCount()
emoteWheelRememberPage.scripts.OnClick(emoteWheelRememberPage)
assert(RandomDialogRPDB.emoteWheel.rememberPage and mock.saveCount() == savesBeforeToggle + 1)
RandomDialogRP_ManagerSettings.RefreshEmoteWheelSettingsUI()
assert(emoteWheelRememberPage:GetChecked())
RandomDialogRP_ToggleEmoteWheel()
nextWheelPage.scripts.OnClick()
firstWheelOption.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheel.lastPages.emotes == 2)
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "CHEER")
nextWheelPage.scripts.OnClick()
RandomDialogRP_ToggleEmoteWheel()
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "CHEER")

local categoryOrder = {}
for index = 1, 10 do categoryOrder[index] = "test" .. index end
categoryOrder[11] = "renamed"
RandomDialogRP_CustomDB.Default.categoryOrder = categoryOrder
wheelModeButton.scripts.OnClick()
assert(firstWheelOption:GetText() == "test1")
nextWheelPage.scripts.OnClick()
assert(firstWheelOption:GetText() == "renamed")
firstWheelOption.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheel.lastPages.categories == 2)
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "renamed")
wheelModeButton.scripts.OnClick()
assert(firstWheelOption:GetText() == "CHEER")
wheelModeButton.scripts.OnClick()
assert(firstWheelOption:GetText() == "renamed")

RandomDialogRP_CustomDB.Default.categoryOrder = { "renamed" }
RandomDialogRP_Wheel.Refresh()
assert(firstWheelOption:GetText() == "renamed")
firstWheelOption.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheel.lastPages.categories == 1)
RandomDialogRPDB.emoteWheelMode = "emotes"
emoteWheelRememberPage:SetChecked(false)
emoteWheelRememberPage.scripts.OnClick(emoteWheelRememberPage)
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "AGREE")
RandomDialogRP_ToggleEmoteWheel()
emoteWheelRememberPage:SetChecked(true)
emoteWheelRememberPage.scripts.OnClick(emoteWheelRememberPage)
RandomDialogRPDB.emoteWheel.lastPages.categories = 99
RandomDialogRPDB.emoteWheelMode = "categories"
RandomDialogRP_ToggleEmoteWheel()
assert(firstWheelOption:GetText() == "renamed")
firstWheelOption.scripts.OnClick()
assert(RandomDialogRPDB.emoteWheel.lastPages.categories == 1)
SetManagerTab("wheel")
assert(not emoteWheelRememberPage:IsShown() and not emoteWheelRememberPage.label:IsShown())

print("wheel and emote tests passed")
