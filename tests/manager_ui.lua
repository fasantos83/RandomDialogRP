local mock = dofile("tests\\support\\ui_mock.lua")
local namedFrames, newFrame, createdFrames = mock.namedFrames, mock.newFrame, mock.createdFrames
local sent, findDivider = mock.sent, mock.findDivider
mock.loadUI()
local settingsControls = RandomDialogRP_ManagerSettings.controls
local langDropDown = settingsControls.langDropDown
local RandomDialogRPMinimapToggle = settingsControls.minimapToggle
local RandomDialogRPVersionChannelToggle = settingsControls.versionChannelToggle
local wildcardSettingsTitle = settingsControls.wildcardSettingsTitle
local wildcardSettingsHint = settingsControls.wildcardSettingsHint
local wildcardTermFields = settingsControls.wildcardTermFields
local personalitySettingsDivider = settingsControls.personalitySettingsDivider
local emoteWheelSettingsTitle = settingsControls.emoteWheelSettingsTitle
local emoteWheelModeDropDown = settingsControls.emoteWheelModeDropDown

local mockFrame = newFrame()
local events = {}
mockFrame:SetScript("OnClick", function() table.insert(events, "original") end)
mockFrame:HookScript("OnClick", function() table.insert(events, "first hook") end)
mockFrame:HookScript("OnClick", function() table.insert(events, "second hook") end)
mockFrame.scripts.OnClick(mockFrame)
assert(table.concat(events, ",") == "original,first hook,second hook")
mockFrame:SetScript("OnClick", function() table.insert(events, "replacement") end)
mockFrame.scripts.OnClick(mockFrame)
assert(table.concat(events, ",") == "original,first hook,second hook,replacement,first hook,second hook")
assert(not pcall(function() mockFrame:MissingMethod() end))

local contentDivider = findDivider(managerFrame, -176)
local utilityDivider = findDivider(managerFrame, -465)
assert(contentDivider and utilityDivider)
assert(categoriesTab.point[2] == managerFrame)
assert(phraseTab.point[2] == categoriesTab)
assert(wheelTab.point[2] == phraseTab)
assert(wildcardTab.point[2] == wheelTab)
assert(settingsTab.point[2] == wildcardTab)
local phrasesContent = phraseRaceDropDown:GetParent()
local categoriesContent = categoryNameBox:GetParent()
local settingsContent = profileDropDown:GetParent()
local wildcardsContent = wildcardSettingsTitle:GetParent()
assert(phrasesContent ~= categoriesContent and categoriesContent ~= settingsContent)
assert(wildcardsContent ~= settingsContent and wildcardsContent ~= phrasesContent)
assert(phraseClassDropDown:GetParent() == phrasesContent)
assert(categoryTargetDropDown:GetParent() == categoriesContent)
assert(RandomDialogRPMinimapToggle:GetParent() == settingsContent)
assert(wildcardTermFields.shift:GetParent() == wildcardsContent)
assert(phrasesContent:IsShown() and not categoriesContent:IsShown())
RandomDialogRP.Manager.category = "greeting"
RandomDialogRPDB.emoteWheelMode = "categories"
local savesBeforeRefresh = mock.saveCount()
RefreshManagerUI()
assert(mock.saveCount() == savesBeforeRefresh)
assert(emoteWheelSettingsTitle:GetText() == L("emoteWheelSettingsTitle"))
assert(wildcardSettingsTitle:GetText() == L("wildcardSettingsTitle"))
assert(wildcardTermFields.default:GetText() == "friend")
assert(emoteWheelModeDropDown.text == L("emoteWheelCategories"))
local savedRefreshProfileUI = RefreshProfileUI
RefreshProfileUI = nil
SetManagerTab("settings")
assert(settingsContent:IsShown() and not phrasesContent:IsShown())
assert(not contentDivider:IsShown() and utilityDivider:IsShown())
assert(RandomDialogRPVersionChannelToggle.point[5] < langDropDown.point[5])
assert(tutorialBtn.point[4] > RandomDialogRPMinimapToggle.point[4])
assert(profileSectionDivider.point[5] > profileTitle.point[5])
assert(personalitySettingsDivider.point[5] > personalityLabel.point[5])
assert(personalityLabel.point[5] > utilityDivider.point[5])
assert(not wildcardSettingsTitle:IsShown())
assert(not wildcardTermFields.default:IsShown())
assert(personalityLabel:IsShown() and createPersonalityBtn:IsShown())
assert(not categoryTargetDropDown:IsShown())
assert(not categoryNameBox:IsShown() and not addCategoryBtn:IsShown())
categoriesTab.scripts.OnClick()
assert(categoriesContent:IsShown() and not settingsContent:IsShown())
assert(RandomDialogRP.Manager.tab == "categories")
assert(categoryTargetDropDown:IsShown())
assert(categoryNameBox:IsShown() and addCategoryBtn:IsShown() and categoryIconBtn:IsShown())
assert(categoryIconLabel:IsShown() and categoryIconLabel:GetText() == L("categoryIcon"))
assert(categoryIconBtn.point[2] == categoryNameBox)
assert(categoryTargetDropDown.point[4] > categoryNameBox.point[4] + categoryNameBox.width + 8 + categoryIconBtn.width)
assert(math.abs(categoryTargetDropDown.point[5] - categoryNameBox.point[5]) <= 3)
assert(contentDivider:IsShown() and contentDivider.point[5] == -125)
assert(not utilityDivider:IsShown())
assert(phrasePersonalityDropDown:IsShown() and catDropDown:IsShown())
assert(not personalityLabel:IsShown() and not createPersonalityBtn:IsShown())
assert(not profileTitle:IsShown() and not emoteWheelSettingsTitle:IsShown())
assert(categoryTargetDropDown.text == L("categoryTargetAll"))
categoryTargetDropDown.scripts.OnEnter(categoryTargetDropDown)
assert(GameTooltip.shown and GameTooltip.lines[2] == L("categoryTargetTooltip"))
categoryTargetDropDown.scripts.OnLeave(categoryTargetDropDown)
assert(not GameTooltip.shown)
local targetDropDownButton = _G.RandomDialogRPCategoryTargetDropDownButton
targetDropDownButton.scripts.OnEnter(targetDropDownButton)
assert(GameTooltip.shown and GameTooltip.lines[2] == L("categoryTargetTooltip"))
targetDropDownButton.scripts.OnLeave(targetDropDownButton)
assert(not GameTooltip.shown)
RandomDialogRPDB.language = "ptBR"
RefreshManagerUI()
assert(categoryIconLabel:GetText() == "Ícone")
categoryTargetDropDown.scripts.OnEnter(categoryTargetDropDown)
assert(GameTooltip.lines[2] == L("categoryTargetTooltip"))
categoryTargetDropDown.scripts.OnLeave(categoryTargetDropDown)
RandomDialogRPDB.language = "enUS"
RefreshManagerUI()
CategoryTargetDropDown_OnClick({ value = "friendly" })
assert(RandomDialogRP_CustomDB.Default.greeting.targetType == nil)
assert(categoryTargetDropDown.text == L("categoryTargetFriendly"))
categoryNameBox:SetText("unsaved")
RefreshManagerUI()
assert(categoryNameBox:GetText() == "unsaved")
assert(categoryTargetDropDown.text == L("categoryTargetFriendly"))
CatDropDown_OnClick({ value = "empty" })
assert(categoryTargetDropDown.text == L("categoryTargetAll"))
CatDropDown_OnClick({ value = "greeting" })
assert(categoryTargetDropDown.text == L("categoryTargetAll"))
assert(categoryNameBox:GetText() == "greeting")
local iconPopup, iconPopupIndex
for index, candidate in ipairs(createdFrames) do
    if candidate.width == 300 and candidate.height == 235 then
        iconPopup, iconPopupIndex = candidate, index
    end
end
assert(iconPopup)
categoryIconBtn.scripts.OnClick()
assert(iconPopup:IsShown())
createdFrames[iconPopupIndex + 4].scripts.OnClick()
assert(categoryIcon.texture == "test-icon")
assert(RandomDialogRP_CustomDB.Default.greeting.icon == nil)
cancelCategoryBtn.scripts.OnClick()
assert(categoryIcon.texture == "Interface\\Icons\\INV_Misc_QuestionMark")
addCategoryBtn.scripts.OnClick()
categoryNameBox:SetText("discarded")
cancelCategoryBtn.scripts.OnClick()
assert(RandomDialogRP_CustomDB.Default.discarded == nil)
assert(categoryNameBox:GetText() == "greeting")
addCategoryBtn.scripts.OnClick()
categoryNameBox:SetText("discarded")
CatDropDown_OnClick({ value = "greeting" })
assert(categoryNameBox:GetText() == "greeting")
assert(catDropDown.text == "greeting")
categoryNameBox:SetText("unsaved")
RandomDialogRP_CustomDB.Other = {
    categoryOrder = { "greeting" },
    greeting = { label = "Other greeting", races = {}, classes = {} }
}
currentPersonality = "Other"
RefreshManagerUI()
assert(categoryNameBox:GetText() == "Other greeting")
currentPersonality = "Default"
RandomDialogRP_CustomDB.Other = nil
RefreshManagerUI()
assert(categoryNameBox:GetText() == "greeting")
categoryNameBox:SetText("unsaved")
local originalStore = RandomDialogRP_CustomDB
RandomDialogRP_CustomDB = {
    Default = {
        categoryOrder = { "greeting" },
        greeting = { label = "Other profile", races = {}, classes = {} }
    }
}
RefreshManagerUI()
assert(categoryNameBox:GetText() == "Other profile")
RandomDialogRP_CustomDB = originalStore
RefreshManagerUI()
assert(categoryNameBox:GetText() == "greeting")
categoryIconBtn.scripts.OnClick()
assert(iconPopup:IsShown())
SetManagerTab("settings")
assert(not iconPopup:IsShown())
assert(RandomDialogRPVersionChannelToggle:IsShown())
assert(not RandomDialogRPVersionChannelToggle:GetChecked())
RandomDialogRPVersionChannelToggle:SetChecked(true)
RandomDialogRPVersionChannelToggle.scripts.OnClick(RandomDialogRPVersionChannelToggle)
assert(RandomDialogRPDB.versionSharedChannel == true)
wildcardTab.scripts.OnClick()
assert(contentDivider:IsShown() and contentDivider.point[5] == -157)
assert(contentDivider.point[5] > wildcardTermFields.default.point[5])
assert(wildcardSettingsTitle:IsShown() and wildcardTermFields.default:IsShown())
assert(not RandomDialogRPVersionChannelToggle:IsShown())
assert(not categoryTargetDropDown:IsShown())
assert(not personalityLabel:IsShown() and not createPersonalityBtn:IsShown())
assert(not categorySectionLabel:IsShown() and not catDropDown:IsShown())
assert(not profileTitle:IsShown() and not emoteWheelSettingsTitle:IsShown())
assert(wildcardTermFields.alt:IsShown())
SetManagerTab("wheel")
assert(not contentDivider:IsShown() and not utilityDivider:IsShown())
assert(not wildcardTermFields.default:IsShown())
SetManagerTab("phrases")
assert(contentDivider:IsShown() and contentDivider.point[5] == -176)
assert(contentDivider.point[5] > editBox.point[5])
assert(phrasePersonalityDropDown:IsShown() and catDropDown:IsShown())
assert(not categoryNameBox:IsShown() and not categoryTargetDropDown:IsShown())
RefreshProfileUI = savedRefreshProfileUI
local savesBeforeWildcardEdit = mock.saveCount()
wildcardTermFields.shift:SetText("friends")
wildcardTermFields.shift.scripts.OnTextChanged(wildcardTermFields.shift, true)
assert(RandomDialogRPDB.wildcardTerms.shift == "friends")
assert(mock.saveCount() == savesBeforeWildcardEdit + 1)
RandomDialogRP_Wheel.SetMode("emotes")
assert(RandomDialogRPDB.emoteWheelMode == "emotes")
assert(emoteWheelModeDropDown.text == L("emoteWheelEmotes"))
RandomDialogRP_Wheel.SetMode("categories")
categoryNameBox:SetText("greeting")
local original = RandomDialogRP_CustomDB.Default.greeting
local originalPrint = print
local messages = {}
print = function(message) table.insert(messages, message) end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.greeting == original)
assert(RandomDialogRP_CustomDB.Default.categoryOrder[1] == "greeting")
assert(#messages == 0)
assert(#sent == 0)

categoryNameBox:SetText("renamed")
print = function(message) table.insert(messages, message) end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.renamed == original)
assert(RandomDialogRP_CustomDB.Default.greeting == nil)
assert(RandomDialogRP_CustomDB.Default.categoryOrder[1] == "renamed")
assert(#messages == 1 and string.find(messages[1], L("categoryUpdated"), 1, true))
assert(#sent == 0)

local data = { phrases = { "First", "Second" }, emote = "WAVE" }
local firstRow, secondRow = newFrame(), newFrame()
local firstStart = #createdFrames
local first = CreateEmoteSelector(firstRow, data, data.phrases, 1)
local firstPopup = createdFrames[firstStart + 2]
local noneOption = createdFrames[firstStart + 5]
local secondStart = #createdFrames
local second = CreateEmoteSelector(secondRow, data, data.phrases, 2)
local secondPopup = createdFrames[secondStart + 2]

first.scripts.OnClick()
assert(firstPopup:IsShown())
local listener
for _, candidate in ipairs(createdFrames) do
    local events = rawget(candidate, "events")
    if events and events.GLOBAL_MOUSE_DOWN then listener = candidate end
end
assert(listener)
firstPopup.mouseOver = true
listener.scripts.OnEvent()
assert(firstPopup:IsShown())
firstPopup.mouseOver = false
first.mouseOver = true
listener.scripts.OnEvent()
assert(firstPopup:IsShown())
first.mouseOver = false
first.scripts.OnClick()
assert(not firstPopup:IsShown() and not listener.events.GLOBAL_MOUSE_DOWN)
first.scripts.OnClick()
second.scripts.OnClick()
assert(not firstPopup:IsShown() and secondPopup:IsShown())
listener.scripts.OnEvent()
assert(not secondPopup:IsShown() and not listener.events.GLOBAL_MOUSE_DOWN)

first.scripts.OnClick()
noneOption.scripts.OnClick()
assert(not firstPopup:IsShown() and data.phrases[1].emote == false)
assert(not listener.events.GLOBAL_MOUSE_DOWN)
first.scripts.OnClick()
firstRow:Hide()
assert(not firstPopup:IsShown() and not listener.events.GLOBAL_MOUSE_DOWN)

local tutorial = namedFrames.RandomDialogRPTutorialFrame
local tutorialScroll = namedFrames.RandomDialogRPTutorialScrollFrame
tutorialScroll.scrollChild.regions[1].mockStringHeight = 600
tutorialBtn.scripts.OnClick()
assert(tutorial:IsShown() and tutorial.width == 520 and tutorial.height == 480)
assert(tutorialScroll.scrollChild.height == 608)
assert(tutorialScroll.verticalScroll == 0)
assert(string.find(tutorialScroll.scrollChild.regions[1]:GetText(), "Hello, %s!", 1, true))
assert(string.find(tutorialScroll.scrollChild.regions[1]:GetText(), "Open the Wheel tab", 1, true))
assert(string.find(tutorialScroll.scrollChild.regions[1]:GetText(), "shared within the profile", 1, true))
tutorialScroll.scripts.OnMouseWheel(tutorialScroll, -1)
assert(tutorialScroll.verticalScroll == 32)
tutorialScroll.scripts.OnMouseWheel(tutorialScroll, -10)
assert(tutorialScroll.verticalScroll == 200)
tutorialScroll.scrollChild.regions[1].mockStringHeight = 700
RandomDialogRPDB.language = "ptBR"
tutorialBtn.scripts.OnClick()
assert(tutorialScroll.verticalScroll == 0)
assert(tutorialScroll.scrollChild.height == 708)
assert(string.find(tutorialScroll.scrollChild.regions[1]:GetText(), "Olá, %s!", 1, true))
assert(string.find(tutorialScroll.scrollChild.regions[1]:GetText(), "Abra a aba Roda", 1, true))

local function automaticTutorial(version)
    addonVersion = version
    tutorial:Hide()
    frame.scripts.OnShow(frame)
    return tutorial:IsShown()
end

RandomDialogRPDB.language = "enUS"
RandomDialogRPDB.tutorialVersion = nil
RandomDialogRPDB.tutorialReleaseMajor = nil
RandomDialogRPDB.tutorialReleaseMinor = nil
assert(automaticTutorial("4.0.1"))
assert(not automaticTutorial("4.0.2"))
assert(automaticTutorial("4.1.0"))
assert(not automaticTutorial("4.1.7"))
assert(automaticTutorial("4.10.0"))
assert(not automaticTutorial("4.9.9"))
assert(RandomDialogRPDB.tutorialReleaseMajor == 4 and RandomDialogRPDB.tutorialReleaseMinor == 10)
assert(automaticTutorial("5.0.0"))
assert(not automaticTutorial("5.0.1"))

RandomDialogRPDB.tutorialVersion = 7
assert(automaticTutorial("5.0.1"))
assert(RandomDialogRPDB.tutorialVersion == 8)
assert(not automaticTutorial("5.0.2"))

RandomDialogRPDB.tutorialVersion = 1
assert(automaticTutorial("5.0.1"))
assert(not automaticTutorial("5.0.2"))
RandomDialogRPDB.tutorialVersion = 1
RandomDialogRPDB.tutorialReleaseMajor = nil
RandomDialogRPDB.tutorialReleaseMinor = nil
assert(automaticTutorial("4.0.1"))
assert(not automaticTutorial("4.0.2"))

messages = {}
print = function(message) table.insert(messages, message) end
assert(not automaticTutorial("Unknown"))
assert(not automaticTutorial("Unknown"))
print = originalPrint
assert(#messages == 1 and string.find(messages[1], L("tutorialVersionUnavailable"), 1, true))
assert(RandomDialogRPDB.tutorialReleaseMajor == 4 and RandomDialogRPDB.tutorialReleaseMinor == 0)

dofile("RandomDialogRP\\ui\\WheelEditor.lua")
RandomDialogRP_Wheel.Move("categories", 2, -1)
wheelTab.scripts.OnClick()
local included = RandomDialogRPWheelEditor.lists.included
RandomDialogRP_CustomDB.Default.renamed.targetType = nil

categoriesTab.scripts.OnClick()
CategoryTargetDropDown_OnClick({ value = "enemy" })
assert(RandomDialogRP_CustomDB.Default.renamed.targetType == nil)
addCategoryBtn.scripts.OnClick()
assert(categoryNameBox:GetText() == "")
assert(categoryTargetDropDown.text == L("categoryTargetAll"))
assert(catDropDown.text == L("newCategory"))
assert(not deleteCategoryBtn:IsShown())
assert(RandomDialogRP_CustomDB.Default.renamed.targetType == nil)
local savesBeforeDraft = mock.saveCount()
print = function() end
saveCategoryBtn.scripts.OnClick()
categoryNameBox:SetText("empty")
saveCategoryBtn.scripts.OnClick()
categoryNameBox:SetText("categoryOrder")
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(mock.saveCount() == savesBeforeDraft)
assert(RandomDialogRP_CustomDB.Default.empty ~= nil)
assert(type(RandomDialogRP_CustomDB.Default.categoryOrder) == "table")
categoryNameBox:SetText("extra")
CategoryTargetDropDown_OnClick({ value = "enemy" })
categoryIconBtn.scripts.OnClick()
createdFrames[iconPopupIndex + 4].scripts.OnClick()
assert(RandomDialogRP_CustomDB.Default.extra == nil)
assert(mock.saveCount() == savesBeforeDraft)
print = function() end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.extra.targetType == "enemy")
assert(RandomDialogRP_CustomDB.Default.extra.icon == "test-icon")
assert(mock.saveCount() > savesBeforeDraft)
assert(categoryTargetDropDown.text == L("categoryTargetEnemy"))
assert(deleteCategoryBtn:IsShown())
RandomDialogRP_CustomDB.Default.renamed.targetType = nil
wheelTab.scripts.OnClick()
assert(included.rows[3].value == "extra")
categoriesTab.scripts.OnClick()
categoryNameBox:SetText("new name")
CategoryTargetDropDown_OnClick({ value = "friendly" })
assert(RandomDialogRP_CustomDB.Default.extra.targetType == "enemy")
assert(RandomDialogRP_Wheel.GetEntries("categories")[3] == "extra")
print = function() end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_Wheel.GetEntries("categories")[3] == "new name")
assert(RandomDialogRP_CustomDB.Default["new name"].targetType == "friendly")
assert(RandomDialogRP_CustomDB.Default["new name"].icon == "test-icon")
RandomDialogRP_CustomDB.Default.greetings = { label = "Original built-in", races = {}, classes = {} }
table.insert(RandomDialogRP_CustomDB.Default.categoryOrder, "greetings")
CatDropDown_OnClick({ value = "greetings" })
categoryNameBox:SetText("Built-in name")
CategoryTargetDropDown_OnClick({ value = "enemy" })
assert(RandomDialogRP_CustomDB.Default.greetings.label == "Original built-in")
print = function() end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.greetings.label == "Built-in name")
assert(RandomDialogRP_CustomDB.Default.greetings.targetType == "enemy")
assert(RandomDialogRP_CustomDB.Default["Built-in name"] == nil)
CategoryTargetDropDown_OnClick({ value = "friendly" })
categoryIconBtn.scripts.OnClick()
createdFrames[iconPopupIndex + 4].scripts.OnClick()
assert(RandomDialogRP_CustomDB.Default.greetings.targetType == "enemy")
assert(RandomDialogRP_CustomDB.Default.greetings.icon == "Interface\\Icons\\INV_Misc_QuestionMark")
print = function() end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.greetings.targetType == "friendly")
assert(RandomDialogRP_CustomDB.Default.greetings.icon == "test-icon")
addCategoryBtn.scripts.OnClick()
categoryNameBox:SetText("greetings")
print = function() end
saveCategoryBtn.scripts.OnClick()
print = originalPrint
assert(RandomDialogRP_CustomDB.Default.greetings.label == "Built-in name")
cancelCategoryBtn.scripts.OnClick()
RandomDialogRP_CustomDB.Default.greetings = nil
table.remove(RandomDialogRP_CustomDB.Default.categoryOrder)
CatDropDown_OnClick({ value = "new name" })
print = function() end
StaticPopupDialogs.RANDOMDIALOGRP_DELETE_CATEGORY_CONFIRM.OnAccept(nil, { category = "new name" })
print = originalPrint
assert(#RandomDialogRP_Wheel.GetEntries("categories") == 2)


print("manager, category, picker, and tutorial tests passed")
