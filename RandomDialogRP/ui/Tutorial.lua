-- Welcome tutorial UI.
local tutorialFrame = CreateFrame("Frame", "RandomDialogRPTutorialFrame", UIParent, "BackdropTemplate")
tutorialFrame:SetSize(520, 480)
RegisterResponsiveFrame(tutorialFrame)
tutorialFrame:SetFrameStrata("FULLSCREEN_DIALOG")
tutorialFrame:SetFrameLevel(managerFrame:GetFrameLevel() + 10)
tutorialFrame:SetToplevel(true)
tutorialFrame:SetClampedToScreen(true)
tutorialFrame:EnableMouse(true)
tutorialFrame:SetPoint("CENTER")
tutorialFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
tutorialFrame:SetBackdropColor(0.045, 0.04, 0.028, 1)
tutorialFrame:SetBackdropBorderColor(0.36, 0.32, 0.17, 1)
tutorialFrame:HookScript("OnShow", function(self) self:Raise() end)
tutorialFrame:Hide()

local tutorialTitle = tutorialFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
tutorialTitle:SetPoint("TOPLEFT", tutorialFrame, "TOPLEFT", 28, -24)
tutorialTitle:SetWidth(450)
tutorialTitle:SetJustifyH("LEFT")

local tutorialScroll = CreateFrame("ScrollFrame", "RandomDialogRPTutorialScrollFrame", tutorialFrame, "UIPanelScrollFrameTemplate")
tutorialScroll:SetPoint("TOPLEFT", tutorialTitle, "BOTTOMLEFT", 0, -18)
tutorialScroll:SetPoint("BOTTOMRIGHT", tutorialFrame, "BOTTOMRIGHT", -42, 65)
tutorialScroll:EnableMouseWheel(true)
tutorialScroll:SetScript("OnMouseWheel", function(self, delta)
    self:SetVerticalScroll(math.max(0, math.min(
        self:GetVerticalScrollRange(), self:GetVerticalScroll() - delta * 32
    )))
end)

local tutorialContent = CreateFrame("Frame", nil, tutorialScroll)
tutorialContent:SetSize(450, 1)
tutorialScroll:SetScrollChild(tutorialContent)

local tutorialBody = tutorialContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
tutorialBody:SetPoint("TOPLEFT", tutorialContent, "TOPLEFT", 0, 0)
tutorialBody:SetWidth(444)
tutorialBody:SetJustifyH("LEFT")
tutorialBody:SetJustifyV("TOP")
tutorialBody:SetWordWrap(true)
tutorialBody:SetSpacing(3)

local tutorialCloseBtn = CreateFrame("Button", nil, tutorialFrame, "UIPanelButtonTemplate")
tutorialCloseBtn:SetSize(120, 26)
tutorialCloseBtn:SetPoint("BOTTOM", tutorialFrame, "BOTTOM", 0, 20)
tutorialCloseBtn:SetScript("OnClick", function() tutorialFrame:Hide() end)
RandomDialogRP_UI.StyleButton(tutorialCloseBtn)

local function ShowTutorial()
    tutorialFrame:Show()
    tutorialTitle:SetText(L("tutorialTitle"))
    tutorialBody:SetText(L("tutorialBody"))
    tutorialContent:SetHeight(math.max(1, tutorialBody:GetStringHeight() + 8))
    tutorialScroll:SetVerticalScroll(0)
    tutorialCloseBtn:SetText(L("tutorialCloseBtn"))
    tutorialFrame:Raise()
end

-- Increment when a new feature should be introduced outside a major/minor release.
local tutorialRevision = 8
local tutorialVersionWarningShown = false

local function MaybeShowTutorial()
    local seenRevision = tonumber(RandomDialogRPDB.tutorialVersion) or 0
    local major, minor = string.match(addonVersion, "^(%d+)%.(%d+)")
    major, minor = tonumber(major), tonumber(minor)
    if not major and not tutorialVersionWarningShown then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("tutorialVersionUnavailable"))
        tutorialVersionWarningShown = true
    end

    local seenMajor = tonumber(RandomDialogRPDB.tutorialReleaseMajor)
    local seenMinor = tonumber(RandomDialogRPDB.tutorialReleaseMinor)
    local newRelease = major and (not seenMajor or not seenMinor
        or major > seenMajor or (major == seenMajor and minor > seenMinor))

    if seenRevision >= tutorialRevision and not newRelease then return end

    RandomDialogRPDB.tutorialVersion = math.max(seenRevision, tutorialRevision)
    if newRelease then
        RandomDialogRPDB.tutorialReleaseMajor = major
        RandomDialogRPDB.tutorialReleaseMinor = minor
    end
    ShowTutorial()
end

table.insert(UISpecialFrames, "RandomDialogRPTutorialFrame")

tutorialBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
tutorialBtn:SetSize(140, 24)
tutorialBtn:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 530, -85)
tutorialBtn:SetText(L("tutorialBtn"))
RandomDialogRP_UI.StyleButton(tutorialBtn)
tutorialBtn:SetScript("OnClick", ShowTutorial)
tutorialBtn:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("tutorialTooltip"), 1, 1, 1)
    GameTooltip:Show()
end)
tutorialBtn:HookScript("OnLeave", function()
    GameTooltip:Hide()
end)
tutorialBtn:SetShown(RandomDialogRP.Manager.tab == "settings")

frame:HookScript("OnShow", MaybeShowTutorial)
managerFrame:HookScript("OnShow", MaybeShowTutorial)
