-- Phrase manager UI.
phrasePersonalityLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phrasePersonalityLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -75)

phrasePersonalityDropDown = CreateFrame("Frame", "RandomDialogRPPhrasePersonalityDropDown", managerFrame, "UIDropDownMenuTemplate")
phrasePersonalityDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 10, -85)
UIDropDownMenu_SetWidth(phrasePersonalityDropDown, 110)
UIDropDownMenu_Initialize(phrasePersonalityDropDown, PersonalityDropDown_Initialize)

selectedPhraseRace = currentRace
selectedPhraseClass = "NONE"

phraseRaceLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phraseRaceLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -111)

phraseRaceDropDown = CreateFrame("Frame", "RandomDialogRPPhraseRaceDropDown", managerFrame, "UIDropDownMenuTemplate")
phraseRaceDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 10, -121)
UIDropDownMenu_SetWidth(phraseRaceDropDown, 110)

function PhraseRaceDropDown_OnClick(self)
    selectedPhraseRace = self.value
    RandomDialogRP.Manager.editingIndex = nil
    editBox:SetText("")
    EnsureSelectedCategory()
    RefreshPhraseClassDropDown()
    RefreshManagerUI()
end

function PhraseRaceDropDown_Initialize(self, level)
    for _, raceName in ipairs(RandomDialogRP.Data.raceOrder) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = raceName
        info.value = raceName
        info.func = PhraseRaceDropDown_OnClick
        info.checked = selectedPhraseRace == raceName
        UIDropDownMenu_AddButton(info, level)
    end
end
UIDropDownMenu_Initialize(phraseRaceDropDown, PhraseRaceDropDown_Initialize)

phraseClassLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phraseClassLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 150, -111)

phraseClassDropDown = CreateFrame("Frame", "RandomDialogRPPhraseClassDropDown", managerFrame, "UIDropDownMenuTemplate")
phraseClassDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 140, -121)
UIDropDownMenu_SetWidth(phraseClassDropDown, 120)

function RefreshPhraseClassDropDown()
    local availableClasses = phraseRaceClasses[selectedPhraseRace]
    if selectedPhraseClass ~= "NONE" and availableClasses and not availableClasses[selectedPhraseClass] then
        selectedPhraseClass = "NONE"
        RandomDialogRP.Manager.editingIndex = nil
        editBox:SetText("")
    end

    UIDropDownMenu_SetSelectedValue(phraseClassDropDown, selectedPhraseClass)
    UIDropDownMenu_SetText(
        phraseClassDropDown,
        selectedPhraseClass == "NONE" and L("noneClass") or GetPhraseClassName(selectedPhraseClass)
    )
end

function PhraseClassDropDown_OnClick(self)
    selectedPhraseClass = self.value
    RandomDialogRP.Manager.editingIndex = nil
    editBox:SetText("")
    UIDropDownMenu_SetSelectedValue(phraseClassDropDown, selectedPhraseClass)
    UIDropDownMenu_SetText(
        phraseClassDropDown,
        selectedPhraseClass == "NONE" and L("noneClass") or GetPhraseClassName(selectedPhraseClass)
    )
    RefreshManagerUI()
end

function PhraseClassDropDown_Initialize(self, level)
    local info = UIDropDownMenu_CreateInfo()
    info.text = L("noneClass")
    info.value = "NONE"
    info.func = PhraseClassDropDown_OnClick
    info.checked = selectedPhraseClass == "NONE"
    UIDropDownMenu_AddButton(info, level)

    local availableClasses = phraseRaceClasses[selectedPhraseRace]
    for _, classToken in ipairs(phraseClassOrder) do
        if not availableClasses or availableClasses[classToken] then
            info = UIDropDownMenu_CreateInfo()
            info.text = GetPhraseClassName(classToken)
            info.value = classToken
            info.func = PhraseClassDropDown_OnClick
            info.checked = selectedPhraseClass == classToken
            UIDropDownMenu_AddButton(info, level)
        end
    end
end
UIDropDownMenu_Initialize(phraseClassDropDown, PhraseClassDropDown_Initialize)

phraseSearchLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phraseSearchLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 188, -75)

phraseSearchBox = CreateFrame("EditBox", nil, managerFrame, "InputBoxTemplate")
phraseSearchBox:SetSize(210, 20)
phraseSearchBox:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 186, -85)
phraseSearchBox:SetAutoFocus(false)

RandomDialogRP_ManagerSettings.CreateGeneralControls()
local wildcardTermOptions = RandomDialogRP_ManagerSettings.wildcardTermOptions
local settingsControls = RandomDialogRP_ManagerSettings.controls
local languageSectionLabel = settingsControls.languageSectionLabel
local langDropDown = settingsControls.langDropDown
local RandomDialogRPMinimapToggle = settingsControls.minimapToggle
local RandomDialogRPVersionChannelToggle = settingsControls.versionChannelToggle
local wildcardSettingsTitle = settingsControls.wildcardSettingsTitle
local wildcardSettingsHint = settingsControls.wildcardSettingsHint
local wildcardTermLabels = settingsControls.wildcardTermLabels
local wildcardTermFields = settingsControls.wildcardTermFields

-- Input EditBox
editBox = CreateFrame("EditBox", nil, managerFrame, "InputBoxTemplate")
editBox:SetSize(300, 20)
editBox:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 18, -165)
editBox:SetAutoFocus(false)
editBox:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("phraseLabel"), 1, 1, 1)
    GameTooltip:AddLine(L("phrasePlaceholderTooltip"), 1, 1, 1, true)
    GameTooltip:Show()
end)
editBox:HookScript("OnLeave", function()
    GameTooltip:Hide()
end)

phraseEntryLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phraseEntryLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -154)

actionBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
actionBtn:SetSize(75, 22)
actionBtn:SetPoint("LEFT", editBox, "RIGHT", 10, 0)
actionBtn:SetText(L("addBtn"))
RandomDialogRP_UI.StyleButton(actionBtn)

cancelEditBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
cancelEditBtn:SetSize(70, 22)
cancelEditBtn:SetPoint("LEFT", actionBtn, "RIGHT", 4, 0)
cancelEditBtn:SetText(L("cancelBtn"))
RandomDialogRP_UI.StyleButton(cancelEditBtn)
cancelEditBtn:Hide()

-- Scrollable List
scrollFrame = CreateFrame("ScrollFrame", "RandomDialogRPScrollFrame", managerFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetSize(520, 230)
scrollFrame:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 15, -197)

local phraseListBackground = scrollFrame:CreateTexture(nil, "BACKGROUND")
phraseListBackground:SetAllPoints(scrollFrame)
phraseListBackground:SetColorTexture(0.025, 0.023, 0.018, 0.9)

scrollContent = CreateFrame("Frame", nil, scrollFrame)
scrollContent:SetSize(500, 230)
scrollFrame:SetScrollChild(scrollContent)

phraseListStatus = scrollContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
phraseListStatus:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 10, -12)
phraseListStatus:SetWidth(470)
phraseListStatus:SetJustifyH("CENTER")
phraseListStatus:Hide()

phraseRows = {}

local function CreateManagerTab()
    local tab = CreateFrame("Button", nil, managerFrame)
    tab:SetSize(95, 28)

    tab.background = tab:CreateTexture(nil, "BACKGROUND")
    tab.background:SetAllPoints()

    local highlight = tab:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(0.34, 0.29, 0.06, 0.22)
    highlight:SetBlendMode("ADD")

    tab.label = tab:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    tab.label:SetPoint("CENTER", tab, "CENTER", 0, 1)

    return tab
end

categoriesTab = CreateManagerTab()
categoriesTab:SetSize(108, 28)

phraseTab = CreateManagerTab()
phraseTab:SetSize(108, 28)

settingsTab = CreateManagerTab()
settingsTab:SetSize(108, 28)

wheelTab = CreateManagerTab()
wheelTab:SetSize(108, 28)

wildcardTab = CreateManagerTab()
wildcardTab:SetSize(108, 28)

managerSectionDivider = managerFrame:CreateTexture(nil, "ARTWORK")
managerSectionDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
managerSectionDivider:SetHeight(1)
managerSectionDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 16, -61)
managerSectionDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -61)

local managerSidebar = managerFrame:CreateTexture(nil, "BACKGROUND")
managerSidebar:SetColorTexture(0.035, 0.032, 0.025, 0.96)
managerSidebar:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 4, -62)
managerSidebar:SetPoint("BOTTOMLEFT", managerFrame, "BOTTOMLEFT", 4, 4)
managerSidebar:SetWidth(118)

local managerSidebarDivider = managerFrame:CreateTexture(nil, "ARTWORK")
managerSidebarDivider:SetColorTexture(0.24, 0.21, 0.12, 0.85)
managerSidebarDivider:SetPoint("TOPLEFT", managerSidebar, "TOPRIGHT", 0, 0)
managerSidebarDivider:SetPoint("BOTTOMLEFT", managerSidebar, "BOTTOMRIGHT", 0, 0)
managerSidebarDivider:SetWidth(1)

local managerContentBackground = managerFrame:CreateTexture(nil, "BACKGROUND", nil, 1)
managerContentBackground:SetColorTexture(0.085, 0.075, 0.05, 0.38)
managerContentBackground:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 127, -62)
managerContentBackground:SetPoint("BOTTOMRIGHT", managerFrame, "BOTTOMRIGHT", -4, 4)

local function ShiftManagerContentRight()
    local function shiftRegion(region)
        if region == managerTitle then return end

        local points = {}
        for index = 1, region:GetNumPoints() do
            local point, relativeTo, relativePoint, x, y = region:GetPoint(index)
            points[index] = {
                point = point,
                relativeTo = relativeTo,
                relativePoint = relativePoint,
                x = x,
                y = y,
            }
        end

        if #points == 0 then return end
        region:ClearAllPoints()
        for _, point in ipairs(points) do
            local x = point.x
            if point.relativeTo == managerFrame and string.find(point.point, "LEFT") then
                x = x + 130
            end
            region:SetPoint(point.point, point.relativeTo, point.relativePoint, x, point.y)
        end
    end

    for _, child in ipairs({ managerFrame:GetChildren() }) do
        if child ~= categoriesTab and child ~= phraseTab and child ~= settingsTab
            and child ~= wheelTab and child ~= wildcardTab then
            shiftRegion(child)
        end
    end
    for _, region in ipairs({ managerFrame:GetRegions() }) do
        if region:GetObjectType() == "FontString" then
            shiftRegion(region)
        end
    end
end

ShiftManagerContentRight()
managerSectionDivider:ClearAllPoints()
managerSectionDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, -61)
managerSectionDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -61)
profileSectionDivider:ClearAllPoints()
profileSectionDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, -153)
profileSectionDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -153)
categoriesTab:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 9, -76)
phraseTab:SetPoint("TOPLEFT", categoriesTab, "BOTTOMLEFT", 0, -7)
wheelTab:SetPoint("TOPLEFT", phraseTab, "BOTTOMLEFT", 0, -7)
wildcardTab:SetPoint("TOPLEFT", wheelTab, "BOTTOMLEFT", 0, -7)
settingsTab:SetPoint("TOPLEFT", wildcardTab, "BOTTOMLEFT", 0, -7)

personalityLabel:ClearAllPoints()
personalityLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 145, -408)
personalityDropDown:ClearAllPoints()
personalityDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 135, -418)
UIDropDownMenu_SetWidth(personalityDropDown, 110)
personalityNameLabel:ClearAllPoints()
personalityNameLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 310, -408)
personalityNameBox:ClearAllPoints()
personalityNameBox:SetSize(135, 22)
personalityNameBox:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 305, -418)
createPersonalityBtn:ClearAllPoints()
createPersonalityBtn:SetSize(70, 24)
createPersonalityBtn:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 445, -418)
renamePersonalityBtn:ClearAllPoints()
renamePersonalityBtn:SetSize(70, 24)
renamePersonalityBtn:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 519, -418)
deletePersonalityBtn:ClearAllPoints()
deletePersonalityBtn:SetSize(60, 24)
deletePersonalityBtn:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 593, -418)

local managerContentDivider = managerFrame:CreateTexture(nil, "ARTWORK")
managerContentDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
managerContentDivider:SetHeight(1)

local settingsUtilityDivider = managerFrame:CreateTexture(nil, "ARTWORK")
settingsUtilityDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
settingsUtilityDivider:SetHeight(1)
settingsUtilityDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, -465)
settingsUtilityDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -465)

RandomDialogRP_ManagerSettings.CreateWheelControls()
local personalitySettingsTitle = settingsControls.personalitySettingsTitle
local personalitySettingsDivider = settingsControls.personalitySettingsDivider
local emoteWheelSettingsTitle = settingsControls.emoteWheelSettingsTitle
local emoteWheelSettingsDivider = settingsControls.emoteWheelSettingsDivider
local emoteWheelModeLabel = settingsControls.emoteWheelModeLabel
local emoteWheelModeDropDown = settingsControls.emoteWheelModeDropDown
local emoteWheelRememberPage = settingsControls.emoteWheelRememberPage
local emoteWheelBindingHint = settingsControls.emoteWheelBindingHint

local tabControls = {
    phrases = {
        phraseRaceLabel, phraseRaceDropDown, phraseClassLabel, phraseClassDropDown,
        phraseSearchLabel, phraseSearchBox, phraseEntryLabel, editBox, actionBtn,
        cancelEditBtn, scrollFrame
    },
    categories = {
        categoryNameFieldLabel, categoryNameBox, categoryIconLabel, categoryTargetLabel,
        categoryTargetDropDown, addCategoryBtn, saveCategoryBtn, cancelCategoryBtn,
        deleteCategoryBtn, categoryIconBtn
    },
    settings = {
        personalitySettingsTitle, personalitySettingsDivider, settingsUtilityDivider,
        emoteWheelSettingsTitle, emoteWheelSettingsDivider, emoteWheelModeLabel,
        emoteWheelModeDropDown, emoteWheelRememberPage, emoteWheelRememberPage.label,
        emoteWheelBindingHint, languageSectionLabel, langDropDown,
        RandomDialogRPMinimapToggle, RandomDialogRPMinimapToggle.label,
        RandomDialogRPVersionChannelToggle, RandomDialogRPVersionChannelToggle.label,
        personalityLabel, personalityDropDown, personalityNameLabel, personalityNameBox,
        createPersonalityBtn, renamePersonalityBtn, deletePersonalityBtn,
        profileSectionDivider, profileTitle, currentProfileText, profileSelectText,
        profileDropDown, profileNameBox, profileNameLabel, createProfileBtn,
        saveProfileBtn, loadProfileBtn, renameProfileBtn, deleteProfileBtn
    },
    wildcards = { wildcardSettingsTitle, wildcardSettingsHint }
}
for _, option in ipairs(wildcardTermOptions) do
    table.insert(tabControls.wildcards, wildcardTermLabels[option.key])
    table.insert(tabControls.wildcards, wildcardTermFields[option.key])
end

local tabContent = {}
for _, tab in ipairs({ "phrases", "categories", "settings", "wildcards" }) do
    local content = CreateFrame("Frame", nil, managerFrame)
    content:SetAllPoints(managerFrame)
    content:EnableMouse(false)
    tabContent[tab] = content
    for _, control in ipairs(tabControls[tab]) do control:SetParent(content) end
end

local function PlaceManagerControl(control, x, y)
    control:ClearAllPoints()
    control:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", x, y)
end

function SetManagerTab(tab)
    if tab ~= "categories" and tab ~= "settings" and tab ~= "wheel" and tab ~= "wildcards" then tab = "phrases" end
    RandomDialogRP.Manager.tab = tab
    local showCategories = tab == "categories"
    local showPhrases = tab == "phrases"
    local showSettings = tab == "settings"
    local showWheel = tab == "wheel"
    local showWildcards = tab == "wildcards"

    local dividerY = showCategories and -125 or showPhrases and -176 or showWildcards and -157
    managerContentDivider:SetShown(not not dividerY)
    if dividerY then
        managerContentDivider:ClearAllPoints()
        managerContentDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, dividerY)
        managerContentDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, dividerY)
    end

    if showPhrases then
        PlaceManagerControl(phrasePersonalityLabel, 145, -75)
        PlaceManagerControl(phrasePersonalityDropDown, 135, -85)
        UIDropDownMenu_SetWidth(phrasePersonalityDropDown, 110)
        PlaceManagerControl(categorySectionLabel, 300, -75)
        PlaceManagerControl(catDropDown, 290, -85)
        UIDropDownMenu_SetWidth(catDropDown, 110)
        PlaceManagerControl(phraseRaceLabel, 145, -125)
        PlaceManagerControl(phraseRaceDropDown, 135, -135)
        UIDropDownMenu_SetWidth(phraseRaceDropDown, 110)
        PlaceManagerControl(phraseClassLabel, 300, -125)
        PlaceManagerControl(phraseClassDropDown, 290, -135)
        UIDropDownMenu_SetWidth(phraseClassDropDown, 110)
        PlaceManagerControl(phraseSearchLabel, 450, -75)
        PlaceManagerControl(phraseSearchBox, 440, -85)
        phraseSearchBox:SetSize(220, 20)
        PlaceManagerControl(phraseEntryLabel, 145, -187)
        PlaceManagerControl(editBox, 135, -200)
        editBox:SetSize(300, 20)
        PlaceManagerControl(scrollFrame, 135, -234)
        scrollFrame:SetSize(520, 230)
    elseif showCategories then
        PlaceManagerControl(phrasePersonalityLabel, 145, -75)
        PlaceManagerControl(phrasePersonalityDropDown, 135, -85)
        UIDropDownMenu_SetWidth(phrasePersonalityDropDown, 110)
        PlaceManagerControl(categorySectionLabel, 300, -75)
        PlaceManagerControl(catDropDown, 290, -85)
        UIDropDownMenu_SetWidth(catDropDown, 110)
        PlaceManagerControl(addCategoryBtn, 445, -88)
        PlaceManagerControl(deleteCategoryBtn, 518, -88)
        PlaceManagerControl(categoryNameFieldLabel, 145, -145)
        PlaceManagerControl(categoryNameBox, 140, -165)
        categoryNameBox:SetSize(135, 22)
        PlaceManagerControl(categoryIconLabel, 283, -145)
        PlaceManagerControl(categoryTargetLabel, 335, -145)
        PlaceManagerControl(categoryTargetDropDown, 325, -162)
        PlaceManagerControl(saveCategoryBtn, 145, -215)
        PlaceManagerControl(cancelCategoryBtn, 233, -215)
    elseif showSettings then
        PlaceManagerControl(languageSectionLabel, 145, -75)
        PlaceManagerControl(langDropDown, 135, -85)
        PlaceManagerControl(RandomDialogRPMinimapToggle, 295, -80)
        PlaceManagerControl(RandomDialogRPVersionChannelToggle, 145, -115)
        PlaceManagerControl(personalityLabel, 145, -408)
        PlaceManagerControl(personalityDropDown, 135, -418)
        UIDropDownMenu_SetWidth(personalityDropDown, 110)
        PlaceManagerControl(personalityNameLabel, 310, -408)
        PlaceManagerControl(personalityNameBox, 305, -418)
        personalityNameBox:SetSize(135, 22)
        PlaceManagerControl(createPersonalityBtn, 445, -418)
        PlaceManagerControl(renamePersonalityBtn, 519, -418)
        PlaceManagerControl(deletePersonalityBtn, 593, -418)
    elseif showWildcards then
        PlaceManagerControl(wildcardSettingsTitle, 145, -75)
        PlaceManagerControl(wildcardSettingsHint, 145, -105)
        PlaceManagerControl(wildcardTermLabels.default, 145, -184)
        PlaceManagerControl(wildcardTermFields.default, 320, -177)
        PlaceManagerControl(wildcardTermLabels.shift, 145, -224)
        PlaceManagerControl(wildcardTermFields.shift, 320, -217)
        PlaceManagerControl(wildcardTermLabels.ctrl, 145, -264)
        PlaceManagerControl(wildcardTermFields.ctrl, 320, -257)
        PlaceManagerControl(wildcardTermLabels.alt, 145, -304)
        PlaceManagerControl(wildcardTermFields.alt, 320, -297)
    end

    phrasePersonalityLabel:SetShown(showPhrases or showCategories)
    phrasePersonalityDropDown:SetShown(showPhrases or showCategories)
    categorySectionLabel:SetShown(showPhrases or showCategories)
    catDropDown:SetShown(showPhrases or showCategories)
    for name, controls in pairs(tabControls) do
        local visible = name == tab
        tabContent[name]:SetShown(visible)
        for _, control in ipairs(controls) do control:SetShown(visible) end
    end
    cancelEditBtn:SetShown(showPhrases and RandomDialogRP.Manager.editingIndex ~= nil)
    deleteCategoryBtn:SetShown(showCategories and not RandomDialogRP_CategoryUI.IsNew())
    if showCategories or showPhrases then
        local isNew = showCategories and RandomDialogRP_CategoryUI.IsNew()
        if isNew then
            UIDropDownMenu_SetSelectedValue(catDropDown, nil)
        else
            UIDropDownMenu_SetSelectedValue(catDropDown, RandomDialogRP.Manager.category)
        end
        UIDropDownMenu_SetText(catDropDown, isNew and L("newCategory") or RandomDialogRP.Data.GetCategoryLabel(RandomDialogRP.Manager.category))
    end
    if resetDataBtn then resetDataBtn:SetShown(showSettings) end
    if saveReloadBtn then saveReloadBtn:SetShown(showSettings) end
    if tutorialBtn then tutorialBtn:SetShown(showSettings) end
    managerVersionText:SetShown(showSettings)
    if warningText then warningText:SetShown(showSettings) end
    if RandomDialogRPWheelEditor then
        RandomDialogRPWheelEditor:SetShown(showWheel)
        if showWheel then RefreshWheelEditor() end
    end

    for _, tabButton in ipairs({ categoriesTab, phraseTab, settingsTab, wheelTab, wildcardTab }) do
        local selected = (tabButton == categoriesTab and showCategories)
            or (tabButton == phraseTab and showPhrases)
            or (tabButton == settingsTab and showSettings)
            or (tabButton == wheelTab and showWheel)
            or (tabButton == wildcardTab and showWildcards)
        tabButton.background:SetColorTexture(
            selected and 0.29 or 0.055,
            selected and 0.27 or 0.05,
            selected and 0.035 or 0.04,
            selected and 0.95 or 0.65
        )
        tabButton.label:SetFontObject(GameFontNormalSmall)
        tabButton.label:SetTextColor(1, selected and 0.84 or 0.74, selected and 0.12 or 0.48)
    end

    if RefreshPersonalityUI then RefreshPersonalityUI() end
    if showSettings and RefreshProfileUI then RefreshProfileUI() end
end

table.insert(UISpecialFrames, "RandomDialogRPManager")

categoriesTab.label:SetText(L("categoriesTab"))
phraseTab.label:SetText(L("phrasesTab"))
settingsTab.label:SetText(L("settingsTab"))
wheelTab.label:SetText(L("wheelTab"))
wildcardTab.label:SetText(L("wildcardTab"))
categoriesTab:SetScript("OnClick", function() SetManagerTab("categories") end)
phraseTab:SetScript("OnClick", function() SetManagerTab("phrases") end)
settingsTab:SetScript("OnClick", function() SetManagerTab("settings") end)
wheelTab:SetScript("OnClick", function() SetManagerTab("wheel") end)
wildcardTab:SetScript("OnClick", function() SetManagerTab("wildcards") end)
SetManagerTab(RandomDialogRP.Manager.tab)

local activeEmotePopup
local activeEmoteSelector
local emotePopupMouseListener = CreateFrame("Frame")
emotePopupMouseListener:SetScript("OnEvent", function()
    if activeEmotePopup and not activeEmotePopup:IsMouseOver() and not activeEmoteSelector:IsMouseOver() then
        activeEmotePopup:Hide()
    end
end)

function CreateEmoteSelector(parent, categoryData, phrases, phraseIndex)
    local selector = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    selector:SetSize(78, 20)
    local phraseEmote = RandomDialogRP.Data.GetPhraseEmote(phrases[phraseIndex], categoryData)
    selector:SetText(
        phraseEmote == false and L("noEmote") or phraseEmote or L("emoteLabel")
    )
    RandomDialogRP_UI.StyleButton(selector)

    local popup = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    popup:SetSize(125, 165)
    popup:SetFrameStrata("TOOLTIP")
    popup:SetToplevel(true)
    popup:EnableMouse(true)
    popup:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = false, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    popup:SetBackdropColor(0, 0, 0, 1)
    popup:SetBackdropBorderColor(1, 1, 1, 1)
    popup:Hide()
    popup:HookScript("OnHide", function(self)
        if activeEmotePopup == self then
            activeEmotePopup = nil
            activeEmoteSelector = nil
            emotePopupMouseListener:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        end
    end)

    local scroll = CreateFrame("ScrollFrame", nil, popup, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", popup, "TOPLEFT", 5, -5)
    scroll:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -25, 5)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(90, (#RandomDialogRP.Emotes.options + 1) * 18)
    scroll:SetScrollChild(content)
    local selectedMarkers = {}

    local function RefreshSelection(selectedEmote)
        for emote, marker in pairs(selectedMarkers) do
            marker:SetText(emote == selectedEmote and "|cFFFFFF00>|r " or "  ")
        end
    end

    local noneOption = CreateFrame("Button", nil, content)
    noneOption:SetSize(90, 18)
    noneOption:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    noneOption:SetHighlightFontObject(GameFontHighlight)

    local noneText = noneOption:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    noneText:SetPoint("LEFT", noneOption, "LEFT", 12, 0)
    noneText:SetPoint("RIGHT", noneOption, "RIGHT", 0, 0)
    noneText:SetText(L("noEmote"))
    local noneMarker = noneOption:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    noneMarker:SetPoint("LEFT", noneOption, "LEFT", 0, 0)
    noneMarker:SetSize(12, 18)
    selectedMarkers[false] = noneMarker

    noneOption:SetScript("OnClick", function()
        RandomDialogRP.Data.SetPhraseEmote(categoryData, phraseIndex, false)
        selector:SetText(L("noEmote"))
        RefreshSelection(false)
        popup:Hide()
    end)

    for optionIndex, emote in ipairs(RandomDialogRP.Emotes.options) do
        local option = CreateFrame("Button", nil, content)
        option:SetSize(90, 18)
        option:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(optionIndex * 18))
        option:SetHighlightFontObject(GameFontHighlight)

        local text = option:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", option, "LEFT", 12, 0)
        text:SetPoint("RIGHT", option, "RIGHT", 0, 0)
        text:SetText(emote)
        local marker = option:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        marker:SetPoint("LEFT", option, "LEFT", 0, 0)
        marker:SetSize(12, 18)
        selectedMarkers[emote] = marker

        option:SetScript("OnClick", function()
            RandomDialogRP.Data.SetPhraseEmote(categoryData, phraseIndex, emote)
            selector:SetText(emote)
            RefreshSelection(emote)
            popup:Hide()
        end)
    end
    RefreshSelection(RandomDialogRP.Data.GetPhraseEmote(phrases[phraseIndex], categoryData))

    selector:SetScript("OnClick", function()
        if popup:IsShown() then
            popup:Hide()
        else
            if activeEmotePopup then activeEmotePopup:Hide() end
            popup:ClearAllPoints()
            popup:SetPoint("BOTTOMLEFT", selector, "TOPLEFT", 0, 2)
            popup:SetFrameLevel(managerFrame:GetFrameLevel() + 10)
            activeEmotePopup = popup
            activeEmoteSelector = selector
            emotePopupMouseListener:RegisterEvent("GLOBAL_MOUSE_DOWN")
            popup:Show()
            popup:Raise()
        end
    end)

    parent:SetScript("OnHide", function()
        popup:Hide()
    end)

    return selector
end

function RefreshPhraseRows()
    for _, row in ipairs(phraseRows) do row:Hide() end
    phraseRows = {}

    local categoryData = RandomDialogRP.Data.GetPhraseCategoryData(
        currentPersonality,
        RandomDialogRP.Manager.category,
        selectedPhraseClass,
        selectedPhraseRace,
        false
    )
    local baseCategoryData = RandomDialogRP.Data.GetPhraseCategoryData(
        currentPersonality,
        RandomDialogRP.Manager.category,
        "NONE",
        selectedPhraseRace,
        false
    )
    categoryData = categoryData or {
        phrases = {},
        emote = baseCategoryData and baseCategoryData.emote or "WAVE"
    }
    local phrases = categoryData and categoryData.phrases or {}
    local query = string.lower(phraseSearchBox:GetText() or "")
    local yOffset = 0
    local visibleCount = 0

    for index, phrase in ipairs(phrases) do
        local phraseText = RandomDialogRP.Data.GetPhraseText(phrase)
        if query == "" or string.find(string.lower(phraseText), query, 1, true) then
            local phraseIndex = index
            local row = CreateFrame("Frame", nil, scrollContent)
            row:SetWidth(500)
            row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOffset)

            local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            text:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -3)
            text:SetWidth(295)
            text:SetWordWrap(true)
            text:SetJustifyH("LEFT")
            text:SetJustifyV("MIDDLE")
            text:SetText(phraseIndex .. ". " .. phraseText)
            text:SetTextColor(0.94, 0.88, 0.7)

            local rowBackground = row:CreateTexture(nil, "BACKGROUND")
            rowBackground:SetAllPoints()
            rowBackground:SetColorTexture(0.12, 0.105, 0.07, phraseIndex % 2 == 0 and 0.6 or 0.35)

            local rowHeight = math.max(30, text:GetStringHeight() + 8)
            row:SetHeight(rowHeight)
            text:SetHeight(rowHeight - 6)

            local emoteSelector = CreateEmoteSelector(row, categoryData, phrases, phraseIndex)
            emoteSelector:SetPoint("LEFT", row, "LEFT", 310, 0)

            local editRowBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
            editRowBtn:SetSize(40, 18)
            editRowBtn:SetPoint("RIGHT", row, "RIGHT", -60, 0)
            editRowBtn:SetText(L("editBtn"))
            RandomDialogRP_UI.StyleButton(editRowBtn)
            editRowBtn:SetScript("OnClick", function()
                RandomDialogRP.Manager.editingIndex = phraseIndex
                editBox:SetText(phraseText)
                RefreshManagerUI()
                editBox:SetFocus()
            end)

            local delBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
            delBtn:SetSize(40, 18)
            delBtn:SetPoint("RIGHT", row, "RIGHT", -10, 0)
            delBtn:SetText(L("delBtn"))
            RandomDialogRP_UI.StyleButton(delBtn)
            delBtn:SetScript("OnClick", function()
                table.remove(phrases, phraseIndex)
                if RandomDialogRP.Manager.editingIndex == phraseIndex then
                    RandomDialogRP.Manager.editingIndex = nil
                    editBox:SetText("")
                elseif RandomDialogRP.Manager.editingIndex and RandomDialogRP.Manager.editingIndex > phraseIndex then
                    RandomDialogRP.Manager.editingIndex = RandomDialogRP.Manager.editingIndex - 1
                end
                RefreshManagerUI()
                print("|cFF00FF00[RandomDialogRP]|r " .. L("phraseRemoved"))
            end)

            table.insert(phraseRows, row)
            visibleCount = visibleCount + 1
            yOffset = yOffset - rowHeight - 4
        end
    end

    if visibleCount == 0 then
        local statusText = #phrases == 0 and L("noPhrases") or L("noSearchResults")
        if #phrases == 0 and selectedPhraseClass ~= "NONE" then
            statusText = L("classPhraseFallback")
        end
        phraseListStatus:SetText(statusText)
        phraseListStatus:Show()
    else
        phraseListStatus:Hide()
    end
    scrollContent:SetHeight(math.max(160, math.abs(yOffset)))
    scrollFrame:SetVerticalScroll(0)
end

phraseSearchBox:SetScript("OnTextChanged", RefreshPhraseRows)

RefreshManagerUI = function()
    RandomDialogRP_CategoryUI.Refresh()
    managerTitle:SetText(L("managerTitle"))
    categoriesTab.label:SetText(L("categoriesTab"))
    phraseTab.label:SetText(L("phrasesTab"))
    settingsTab.label:SetText(L("settingsTab"))
    wheelTab.label:SetText(L("wheelTab"))
    wildcardTab.label:SetText(L("wildcardTab"))
    phrasePersonalityLabel:SetText(L("personalityLabel"))
    categorySectionLabel:SetText(L("categoryLabel"))
    personalitySettingsTitle:SetText(L("personalitySettingsTitle"))
    categoryTargetLabel:SetText(L("categoryTargetLabel"))
    emoteWheelSettingsTitle:SetText(L("emoteWheelSettingsTitle"))
    wildcardSettingsTitle:SetText(L("wildcardSettingsTitle"))
    wildcardSettingsHint:SetText(L("wildcardSettingsHint"))
    if type(RandomDialogRPDB.wildcardTerms) ~= "table" then
        RandomDialogRPDB.wildcardTerms = {}
    end
    for _, option in ipairs(wildcardTermOptions) do
        wildcardTermLabels[option.key]:SetText(L(option.label))
        wildcardTermFields[option.key]:SetText(
            RandomDialogRPDB.wildcardTerms[option.key] or ""
        )
    end
    emoteWheelModeLabel:SetText(L("emoteWheelModeLabel"))
    emoteWheelRememberPage.label:SetText(L("emoteWheelRememberPage"))
    emoteWheelBindingHint:SetText(L("emoteWheelBindingHint"))
    RandomDialogRP_ManagerSettings.RefreshEmoteWheelSettingsUI()
    phraseSearchLabel:SetText(L("searchLabel"))
    categoryNameFieldLabel:SetText(L("categoryName"))
    categoryIconLabel:SetText(L("categoryIcon"))
    phraseEntryLabel:SetText(L("phraseLabel"))
    phraseRaceLabel:SetText(L("raceLabel"))
    phraseClassLabel:SetText(L("phraseClassLabel"))
    languageSectionLabel:SetText(L("languageLabel"))
    RandomDialogRPMinimapToggle.label:SetText(L("minimapToggle"))
    RandomDialogRPMinimapToggle:SetChecked(
        not RandomDialogRPDB.minimap or RandomDialogRPDB.minimap.visible ~= false
    )
    RandomDialogRPVersionChannelToggle.label:SetText(L("versionChannelToggle"))
    RandomDialogRPVersionChannelToggle:SetChecked(RandomDialogRPDB.versionSharedChannel == true)
    SetManagerTab(RandomDialogRP.Manager.tab)
    RandomDialogRP_Wheel.Refresh()

    UIDropDownMenu_SetSelectedValue(phraseRaceDropDown, selectedPhraseRace)
    UIDropDownMenu_SetText(phraseRaceDropDown, selectedPhraseRace)
    RefreshPhraseClassDropDown()
    
    UIDropDownMenu_SetSelectedValue(langDropDown, RandomDialogRPDB.language)
    UIDropDownMenu_SetText(langDropDown, RandomDialogRPDB.language == "ptBR" and "Português" or "English")
    
    phraseEntryLabel:SetText(RandomDialogRP.Manager.editingIndex and (L("editingPhrase") .. " " .. RandomDialogRP.Manager.editingIndex .. ":") or L("phraseLabel"))
    actionBtn:SetText(RandomDialogRP.Manager.editingIndex and L("updateBtn") or L("addBtn"))
    cancelEditBtn:SetText(L("cancelBtn"))
    cancelEditBtn:SetShown(RandomDialogRP.Manager.tab == "phrases" and RandomDialogRP.Manager.editingIndex ~= nil)
    addCategoryBtn:SetText(L("addCategoryBtn"))
    cancelCategoryBtn:SetText(L("cancelBtn"))
    deleteCategoryBtn:SetText(L("deleteCategoryBtn"))
    if resetDataBtn then resetDataBtn:SetText(L("resetBtn")) end
    if tutorialBtn then tutorialBtn:SetText(L("tutorialBtn")) end
    managerVersionText:SetText(string.format(
        L("versionLabel"),
        addonVersion
    ))
    
    for cat, data in pairs(buttonTexts) do
        data.btn:SetText(RandomDialogRP.Data.GetCategoryLabel(cat))
    end

    RefreshPhraseRows()
end

actionBtn:SetScript("OnClick", function()
    local text = editBox:GetText()
    if text and text ~= "" then
        local categoryData = RandomDialogRP.Data.GetPhraseCategoryData(
            currentPersonality,
            RandomDialogRP.Manager.category,
            selectedPhraseClass,
            selectedPhraseRace,
            true
        )

        if RandomDialogRP.Manager.editingIndex then
            local phrase = categoryData.phrases[RandomDialogRP.Manager.editingIndex]
            if type(phrase) == "table" then
                phrase.text = text
            else
                categoryData.phrases[RandomDialogRP.Manager.editingIndex] = {
                    text = text,
                    emote = categoryData.emote
                }
            end
            print("|cFF00FF00[RandomDialogRP]|r " .. L("phraseUpdated"))
            RandomDialogRP.Manager.editingIndex = nil
        else
            table.insert(categoryData.phrases, {
                text = text,
                emote = categoryData.emote
            })
            print("|cFF00FF00[RandomDialogRP]|r " .. L("phraseAdded"))
        end
        
        editBox:SetText("")
        editBox:ClearFocus()
        RefreshManagerUI()
    end
end)

cancelEditBtn:SetScript("OnClick", function()
    RandomDialogRP.Manager.editingIndex = nil
    editBox:SetText("")
    editBox:ClearFocus()
    RefreshManagerUI()
end)

warningText = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
warningText:SetPoint("BOTTOM", managerFrame, "BOTTOM", 0, 45)
warningText:SetText(L("reloadWarning"))

StaticPopupDialogs["RANDOMDIALOGRP_RESET_CONFIRM"] = {
    text = "",
    button1 = YES,
    button2 = NO,
    hideOnEscape = true,
    timeout = 0,
    whileDead = true,
    preferredIndex = 3,
    OnShow = function(dialog)
        dialog.Text:SetText(L("resetConfirm"))
    end,
    OnAccept = function()
        if RandomDialogRPDB.versionSharedChannel then
            RandomDialogRP_VersionCheck.SetSharedChannel(false)
        end
        RandomDialogRPDB = {}
        RandomDialogRP_CustomDB = {}
        if not RandomDialogRP_Profiles.ActivateCharacter() then
            print("|cFFFF0000[RandomDialogRP]|r " .. L("characterIdentityUnavailable"))
            return
        end
        RandomDialogRP.Data.InitCustomDB(RandomDialogRP_Wheel.AddNewCategory)
        local _, playerClass = UnitClass("player")
        currentClass = IsClassAvailableForRace(currentRace, playerClass) and playerClass or "NONE"
        RandomDialogRPDB.rpClass = currentClass
        RandomDialogRP_Profiles.SaveActive()
        RefreshMainClassDropDown()
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -100)
        MoveMinimapButton(45)
        UpdateMinimapButtonVisibility()
        RandomDialogRP.Manager.category = "greetings"
        selectedPhraseRace = currentRace
        selectedPhraseClass = "NONE"
        RandomDialogRP.Manager.editingIndex = nil
        editBox:SetText("")
        EnsureSelectedCategory()
        RefreshActionButtons()
        RefreshManagerUI()
        RefreshMainPanelLabels()
        RefreshChatChannelDropDown()
        RefreshProfileUI()
        print("|cFF00FF00[RandomDialogRP]|r Default phrases and settings restored.")
    end
}

function ShowResetConfirmation()
    if not StaticPopup_Show("RANDOMDIALOGRP_RESET_CONFIRM") then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("resetDialogUnavailable"))
    end
end

resetDataBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
resetDataBtn:SetSize(140, 24)
resetDataBtn:SetPoint("BOTTOM", managerFrame, "BOTTOM", -80, 15)
resetDataBtn:SetText(L("resetBtn"))
RandomDialogRP_UI.StyleButton(resetDataBtn)
resetDataBtn:SetScript("OnClick", ShowResetConfirmation)

saveReloadBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
saveReloadBtn:SetSize(140, 24)
saveReloadBtn:SetPoint("BOTTOM", managerFrame, "BOTTOM", 80, 15)
saveReloadBtn:SetText(L("saveReloadBtn"))
RandomDialogRP_UI.StyleButton(saveReloadBtn)
saveReloadBtn:SetScript("OnClick", function()
    ReloadUI()
end)

configBtn:SetScript("OnClick", function()
    if managerFrame:IsShown() then
        managerFrame:Hide()
    else
        RefreshManagerUI()
        managerFrame:Show()
    end
end)

DropDown_OnClick = function(self)
    currentRace = self.value
    local previousClass = currentClass
    RefreshMainClassDropDown()
    if currentClass ~= previousClass then
        RandomDialogRPDB.rpClass = currentClass
        RandomDialogRP_Profiles.SaveActive()
    end
    UIDropDownMenu_SetSelectedValue(dropDown, currentRace)
    UIDropDownMenu_SetText(dropDown, currentRace)
    RefreshActionButtons()
end
UIDropDownMenu_Initialize(dropDown, DropDown_Initialize)

closeBtn = CreateFrame("Button", nil, managerFrame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -2, -2)

for _, parent in ipairs({ managerFrame, tabContent.phrases, tabContent.categories, tabContent.settings, tabContent.wildcards }) do
    for _, label in ipairs({ parent:GetRegions() }) do
        if label:GetObjectType() == "FontString" and label ~= warningText then
            label:SetTextColor(1, 0.82, 0.12)
        end
    end
end

for _, button in ipairs({
    addCategoryBtn, saveCategoryBtn, cancelCategoryBtn, deleteCategoryBtn, categoryIconBtn,
    createPersonalityBtn, renamePersonalityBtn, deletePersonalityBtn,
    createProfileBtn, saveProfileBtn, loadProfileBtn, renameProfileBtn, deleteProfileBtn,
}) do
    RandomDialogRP_UI.StyleButton(button)
end

-- ============================================================================
