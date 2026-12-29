-- Main panel UI.
frame = CreateFrame("Frame", "RandomDialogRPFrame", UIParent, "BackdropTemplate")
frame:SetSize(390, 240)
frame:SetFrameStrata("MEDIUM")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:SetClampedToScreen(true)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, -100)
RegisterResponsiveFrame(frame)
frame:Hide()

frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
frame:SetBackdropColor(0.045, 0.04, 0.028, 1)
frame:SetBackdropBorderColor(0.36, 0.32, 0.17, 1)

local titleBar = frame:CreateTexture(nil, "BACKGROUND")
titleBar:SetColorTexture(0.035, 0.032, 0.025, 0.96)
titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
titleBar:SetHeight(28)

local dropdownArea = frame:CreateTexture(nil, "BACKGROUND")
dropdownArea:SetColorTexture(0.09, 0.08, 0.055, 0.45)
dropdownArea:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -30)
dropdownArea:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -133)

frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
    RandomDialogRPDB.panel.point = point
    RandomDialogRPDB.panel.relativePoint = relativePoint
    RandomDialogRPDB.panel.xOfs = xOfs
    RandomDialogRPDB.panel.yOfs = yOfs
end)

title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -12)
title:SetText("RandomDialogRP")
title:SetTextColor(1, 0.82, 0)

mainPersonalityLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
mainPersonalityLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -32)
mainPersonalityLabel:SetText(L("personalityLabel"))
mainPersonalityLabel:SetTextColor(1, 0.84, 0.15)

mainPersonalityDropDown = CreateFrame("Frame", "RandomDialogRPMainPersonalityDropDown", frame, "UIDropDownMenuTemplate")
mainPersonalityDropDown:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -42)
UIDropDownMenu_SetWidth(mainPersonalityDropDown, 125)

phraseOrderLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
phraseOrderLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 170, -32)
phraseOrderLabel:SetText(L("phraseOrderLabel"))
phraseOrderLabel:SetTextColor(0.9, 0.78, 0.35)

phraseOrderValue = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
phraseOrderValue:SetPoint("TOPLEFT", frame, "TOPLEFT", 170, -47)
phraseOrderValue:SetWidth(210)
phraseOrderValue:SetText(L("phraseOrderValue"))
phraseOrderValue:SetTextColor(1, 0.84, 0.15)

raceLabelText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
raceLabelText:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -85)
raceLabelText:SetText(L("raceLabel"))
raceLabelText:SetTextColor(1, 0.84, 0.15)

dropDown = CreateFrame("Frame", "RandomDialogRPRaceDropDown", frame, "UIDropDownMenuTemplate")
dropDown:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -95)
UIDropDownMenu_SetWidth(dropDown, 85)

classLabelText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
classLabelText:SetPoint("TOPLEFT", frame, "TOPLEFT", 145, -85)
classLabelText:SetText(L("phraseClassLabel"))
classLabelText:SetTextColor(1, 0.84, 0.15)

classDropDown = CreateFrame("Frame", "RandomDialogRPClassDropDown", frame, "UIDropDownMenuTemplate")
classDropDown:SetPoint("TOPLEFT", frame, "TOPLEFT", 135, -95)
UIDropDownMenu_SetWidth(classDropDown, 85)

chatChannelLabelText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
chatChannelLabelText:SetPoint("TOPLEFT", frame, "TOPLEFT", 270, -85)
chatChannelLabelText:SetText(L("chatChannelLabel"))
chatChannelLabelText:SetTextColor(1, 0.84, 0.15)

chatChannelDropDown = CreateFrame("Frame", "RandomDialogRPChatChannelDropDown", frame, "UIDropDownMenuTemplate")
chatChannelDropDown:SetPoint("TOPLEFT", frame, "TOPLEFT", 260, -95)
UIDropDownMenu_SetWidth(chatChannelDropDown, 85)

function MainClassDropDown_OnClick(self)
    currentClass = self.value
    RandomDialogRPDB.rpClass = currentClass
    UIDropDownMenu_SetSelectedValue(classDropDown, currentClass)
    UIDropDownMenu_SetText(
        classDropDown,
        currentClass == "NONE" and L("noneClass") or GetPhraseClassName(currentClass)
    )
    RandomDialogRP_Profiles.SaveActive()
end

function MainClassDropDown_Initialize(self, level)
    local info = UIDropDownMenu_CreateInfo()
    info.text = L("noneClass")
    info.value = "NONE"
    info.func = MainClassDropDown_OnClick
    info.checked = currentClass == nil or currentClass == "NONE"
    UIDropDownMenu_AddButton(info, level)

    local availableClasses = phraseRaceClasses[currentRace]
    for _, classToken in ipairs(phraseClassOrder) do
        if availableClasses and availableClasses[classToken] then
            info = UIDropDownMenu_CreateInfo()
            info.text = GetPhraseClassName(classToken)
            info.value = classToken
            info.func = MainClassDropDown_OnClick
            info.checked = currentClass == classToken
            UIDropDownMenu_AddButton(info, level)
        end
    end
end
UIDropDownMenu_Initialize(classDropDown, MainClassDropDown_Initialize)

function RefreshMainClassDropDown()
    if initialized and currentClass == nil then
        local _, playerClass = UnitClass("player")
        currentClass = IsClassAvailableForRace(currentRace, playerClass) and playerClass or "NONE"
        RandomDialogRPDB.rpClass = currentClass
        RandomDialogRP_Profiles.SaveActive()
    end
    if initialized and currentClass and currentClass ~= "NONE"
        and not IsClassAvailableForRace(currentRace, currentClass) then
        currentClass = "NONE"
        RandomDialogRPDB.rpClass = currentClass
    end
    local displayedClass = currentClass or "NONE"
    UIDropDownMenu_SetSelectedValue(classDropDown, displayedClass)
    UIDropDownMenu_SetText(
        classDropDown,
        displayedClass == "NONE" and L("noneClass") or GetPhraseClassName(displayedClass)
    )
end

function ChatChannelDropDown_OnClick(self)
    RandomDialogRPDB.chatChannel = self.value
    UIDropDownMenu_SetSelectedValue(chatChannelDropDown, self.value)
    for _, option in ipairs(chatChannels) do
        if option.value == self.value then
            UIDropDownMenu_SetText(chatChannelDropDown, L(option.label))
            break
        end
    end
    RandomDialogRP_Profiles.SaveActive()
end

function ChatChannelDropDown_Initialize(self, level)
    for _, channel in ipairs(chatChannels) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = L(channel.label)
        info.value = channel.value
        info.label = channel.label
        info.func = ChatChannelDropDown_OnClick
        info.checked = (RandomDialogRPDB.chatChannel == channel.value)
        UIDropDownMenu_AddButton(info, level)
    end
end

UIDropDownMenu_Initialize(chatChannelDropDown, ChatChannelDropDown_Initialize)

function RefreshChatChannelDropDown()
    local channel = RandomDialogRPDB.chatChannel or "SAY"
    UIDropDownMenu_SetSelectedValue(chatChannelDropDown, channel)
    for _, option in ipairs(chatChannels) do
        if option.value == channel then
            UIDropDownMenu_SetText(chatChannelDropDown, L(option.label))
            break
        end
    end
end

function RefreshMainPersonalityDropDown()
    local personality = RandomDialogRPDB.activePersonality or "Default"
    UIDropDownMenu_SetSelectedValue(mainPersonalityDropDown, personality)
    UIDropDownMenu_SetText(mainPersonalityDropDown, personality)
end

DropDown_OnClick = nil

function DropDown_Initialize(self, level)
    for _, raceName in ipairs(RandomDialogRP.Data.raceOrder) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = raceName
        info.value = raceName
        info.func = DropDown_OnClick
        info.checked = (currentRace == raceName)
        UIDropDownMenu_AddButton(info, level)
    end
end

actionSectionDivider = frame:CreateTexture(nil, "ARTWORK")
actionSectionDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
actionSectionDivider:SetHeight(1)
actionSectionDivider:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -133)
actionSectionDivider:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -133)

actionSectionTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
actionSectionTitle:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -141)
actionSectionTitle:SetTextColor(1, 0.84, 0.15)

local mainModeButton, previousEmotePageButton, nextEmotePageButton, emotePageLabel, emptyEmotesLabel
local emotePage = 1
local emotePageCount = 1
local emotePageConfig
local EMOTES_PER_PAGE = 10
local emoteButtons = {}
local categoryButtons = {}

function RefreshMainPanelLabels()
    mainPersonalityLabel:SetText(L("personalityLabel"))
    phraseOrderLabel:SetText(L("phraseOrderLabel"))
    phraseOrderValue:SetText(L("phraseOrderValue"))
    RefreshMainPersonalityDropDown()
    raceLabelText:SetText(L("raceLabel"))
    classLabelText:SetText(L("phraseClassLabel"))
    chatChannelLabelText:SetText(L("chatChannelLabel"))
    actionSectionTitle:SetText(L("actionSectionTitle"))
    if mainModeButton then
        mainModeButton:SetText(L(RandomDialogRPDB.emoteWheelMode == "emotes" and "emoteWheelEmotes" or "emoteWheelCategories"))
        emotePageLabel:SetText(string.format(L("emoteWheelPage"), emotePage, emotePageCount))
        emptyEmotesLabel:SetText(L("mainNoEmotes"))
    end
    raceLabelText:SetTextColor(1, 0.84, 0.15)
    classLabelText:SetTextColor(1, 0.84, 0.15)
    chatChannelLabelText:SetTextColor(1, 0.84, 0.15)
    actionSectionTitle:SetTextColor(1, 0.84, 0.15)
    if initialized then RefreshMainClassDropDown() end
end

RefreshMainPanelLabels()

-- Action Buttons Helper
function CreateActionButton(category, posX, posY)
    local btn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    btn:SetSize(145, 24)
    btn:SetPoint("TOP", frame, "TOP", posX, posY)

    local buttonText = btn:GetFontString()
    buttonTexts[category] = { btn = btn }
    btn:SetText(RandomDialogRP.Data.GetCategoryLabel(category))
    RandomDialogRP_UI.StyleButton(btn)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", btn, "LEFT", 6, 0)
    icon:SetTexture(RandomDialogRP.Data.GetCategoryIcon(category))
    btn.categoryIcon = icon

    if buttonText then
        buttonText:ClearAllPoints()
        buttonText:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        buttonText:SetPoint("RIGHT", btn, "RIGHT", -5, 0)
    end

    btn:SetScript("OnClick", function()
        RandomDialogRP.ExecuteRP(category)
    end)

    btn:SetScript("OnEnter", function(self)
        local classData, raceData = RandomDialogRP.Data.GetActionPhraseData(category)
        local classCount = classData and classData.phrases and #classData.phrases or 0
        local raceCount = raceData and raceData.phrases and #raceData.phrases or 0
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(RandomDialogRP.Data.GetCategoryLabel(category), 1, 1, 1)
        GameTooltip:AddLine(string.format(L("actionPhraseCount"), classCount + raceCount), 1, 1, 1)
        GameTooltip:AddLine(string.format(L("actionPhraseBreakdown"), classCount, raceCount), 0.8, 0.8, 0.8)
        if classCount + raceCount == 0 then
            GameTooltip:AddLine(L("noPhrases"), 1, 0.3, 0.3, true)
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return btn
end

local function CreateEmoteActionButton(slot)
    local btn = CreateFrame("Button", "RandomDialogRPMainEmoteButton" .. slot, frame, "UIPanelButtonTemplate")
    btn:SetSize(145, 24)
    RandomDialogRP_UI.StyleButton(btn)
    btn:SetScript("OnClick", function(self)
        RandomDialogRP.Emotes.PerformEmote(self.value)
    end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.value, 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return btn
end

function RefreshActionButtons()
    for _, data in pairs(buttonTexts) do data.btn:Hide() end
    for _, button in ipairs(emoteButtons) do button:Hide() end
    buttonTexts = {}

    local showEmotes = RandomDialogRPDB.emoteWheelMode == "emotes"
    local options = showEmotes and RandomDialogRP_Wheel.GetEntries("emotes") or RandomDialogRP.Data.GetCategories(currentRace)
    if showEmotes and emotePageConfig ~= RandomDialogRPDB.emoteWheel then
        emotePage = 1
        emotePageConfig = RandomDialogRPDB.emoteWheel
    end
    if showEmotes then emotePageCount = math.max(1, math.ceil(#options / EMOTES_PER_PAGE)) end
    emotePage = math.min(emotePage, emotePageCount)
    local firstIndex = showEmotes and ((emotePage - 1) * EMOTES_PER_PAGE + 1) or 1
    local lastIndex = showEmotes and math.min(#options, firstIndex + EMOTES_PER_PAGE - 1) or #options
    local rowCount = math.ceil(math.max(0, lastIndex - firstIndex + 1) / 2)
    frame:SetHeight(math.max(260, 176 + (rowCount * 30)))
    RandomDialogRP_UI.RefreshResponsiveFrames()

    mainModeButton:SetText(L(showEmotes and "emoteWheelEmotes" or "emoteWheelCategories"))
    previousEmotePageButton:SetShown(showEmotes and emotePageCount > 1)
    nextEmotePageButton:SetShown(showEmotes and emotePageCount > 1)
    emotePageLabel:SetShown(showEmotes and emotePageCount > 1)
    if showEmotes then emotePageLabel:SetText(string.format(L("emoteWheelPage"), emotePage, emotePageCount)) end
    emptyEmotesLabel:SetShown(showEmotes and #options == 0)
    emptyEmotesLabel:SetText(L("mainNoEmotes"))

    for index = firstIndex, lastIndex do
        local slot = index - firstIndex + 1
        local column = (slot - 1) % 2
        local row = math.floor((slot - 1) / 2)
        local posX = column == 0 and -78 or 78
        local value = options[index]
        local button
        if showEmotes then
            button = emoteButtons[slot] or CreateEmoteActionButton(slot)
            emoteButtons[slot] = button
            button.value = value
            button:SetText(value)
        else
            button = categoryButtons[value] or CreateActionButton(value, posX, -157 - (row * 30))
            categoryButtons[value] = button
            buttonTexts[value] = { btn = button }
            button:SetText(RandomDialogRP.Data.GetCategoryLabel(value))
            button.categoryIcon:SetTexture(RandomDialogRP.Data.GetCategoryIcon(value))
        end
        button:ClearAllPoints()
        button:SetPoint("TOP", frame, "TOP", posX, -157 - (row * 30))
        button:Show()
    end
end

-- Config/Settings Gear Button
closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -6)
closeBtn:SetScript("OnClick", function()
    frame:Hide()
end)

configBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
configBtn:SetSize(24, 24)
configBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
configBtn:SetText("")
RandomDialogRP_UI.StyleButton(configBtn)

configIcon = configBtn:CreateTexture(nil, "ARTWORK")
configIcon:SetSize(16, 16)
configIcon:SetPoint("CENTER", configBtn, "CENTER", 0, 0)
configIcon:SetTexture("Interface\\Icons\\Trade_Engineering")

configBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L("managerTitle"), 1, 1, 1)
    GameTooltip:Show()
end)
configBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

mainModeButton = CreateFrame("Button", "RandomDialogRPMainModeButton", frame, "UIPanelButtonTemplate")
mainModeButton:SetSize(105, 22)
mainModeButton:SetPoint("RIGHT", configBtn, "LEFT", -6, 0)
RandomDialogRP_UI.StyleButton(mainModeButton)
mainModeButton:SetScript("OnClick", function()
    local mode = RandomDialogRPDB.emoteWheelMode == "emotes" and "categories" or "emotes"
    RandomDialogRP_Wheel.SetMode(mode)
end)
mainModeButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("emoteWheelToggleTooltip"), 1, 1, 1)
    GameTooltip:Show()
end)
mainModeButton:SetScript("OnLeave", function() GameTooltip:Hide() end)

previousEmotePageButton = CreateFrame("Button", "RandomDialogRPMainEmotePreviousButton", frame, "UIPanelButtonTemplate")
previousEmotePageButton:SetSize(24, 20)
previousEmotePageButton:SetPoint("TOPLEFT", frame, "TOPLEFT", 218, -136)
previousEmotePageButton:SetText("<")
RandomDialogRP_UI.StyleButton(previousEmotePageButton)
previousEmotePageButton:SetScript("OnClick", function()
    local pageCount = math.max(1, math.ceil(#RandomDialogRP_Wheel.GetEntries("emotes") / EMOTES_PER_PAGE))
    emotePage = ((emotePage - 2) % pageCount) + 1
    RefreshActionButtons()
end)

emotePageLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
emotePageLabel:SetPoint("LEFT", previousEmotePageButton, "RIGHT", 3, 0)
emotePageLabel:SetWidth(96)
emotePageLabel:SetJustifyH("CENTER")

nextEmotePageButton = CreateFrame("Button", "RandomDialogRPMainEmoteNextButton", frame, "UIPanelButtonTemplate")
nextEmotePageButton:SetSize(24, 20)
nextEmotePageButton:SetPoint("LEFT", emotePageLabel, "RIGHT", 3, 0)
nextEmotePageButton:SetText(">")
RandomDialogRP_UI.StyleButton(nextEmotePageButton)
nextEmotePageButton:SetScript("OnClick", function()
    local pageCount = math.max(1, math.ceil(#RandomDialogRP_Wheel.GetEntries("emotes") / EMOTES_PER_PAGE))
    emotePage = (emotePage % pageCount) + 1
    RefreshActionButtons()
end)

emptyEmotesLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
emptyEmotesLabel:SetPoint("TOP", frame, "TOP", 0, -165)
emptyEmotesLabel:SetWidth(340)
emptyEmotesLabel:SetJustifyH("CENTER")
emptyEmotesLabel:SetWordWrap(true)

RefreshMainPanelLabels()

-- ============================================================================
-- 2. PHRASE MANAGER UI
