-- Settings controls for the manager.
local wildcardTermOptions = {
    { key = "default", label = "wildcardDefaultLabel" },
    { key = "shift", label = "wildcardShiftLabel" },
    { key = "ctrl", label = "wildcardCtrlLabel" },
    { key = "alt", label = "wildcardAltLabel" }
}

local emoteWheelModeOptions = {
    { value = "categories", label = "emoteWheelCategories" },
    { value = "emotes", label = "emoteWheelEmotes" }
}

RandomDialogRP_ManagerSettings = {
    wildcardTermOptions = wildcardTermOptions,
    controls = {}
}
local controls = RandomDialogRP_ManagerSettings.controls

function RandomDialogRP_ManagerSettings.CreateGeneralControls()
    controls.languageSectionLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    controls.languageSectionLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -75)

    controls.langDropDown = CreateFrame("Frame", "RandomDialogRPLangDropDown", managerFrame, "UIDropDownMenuTemplate")
    controls.langDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 8, -85)
    UIDropDownMenu_SetWidth(controls.langDropDown, 80)

    controls.minimapToggle = CreateFrame(
        "CheckButton",
        "RandomDialogRPMinimapToggle",
        managerFrame,
        "UICheckButtonTemplate"
    )
    controls.minimapToggle:SetSize(26, 26)
    controls.minimapToggle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 295, -80)
    controls.minimapToggle.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    controls.minimapToggle.label:SetPoint("LEFT", controls.minimapToggle, "RIGHT", 2, 0)
    controls.minimapToggle:SetScript("OnClick", function(self)
        SetMinimapButtonVisible(self:GetChecked())
    end)

    controls.versionChannelToggle = CreateFrame(
        "CheckButton", "RandomDialogRPVersionChannelToggle", managerFrame, "UICheckButtonTemplate"
    )
    controls.versionChannelToggle:SetSize(26, 26)
    controls.versionChannelToggle.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    controls.versionChannelToggle.label:SetPoint("LEFT", controls.versionChannelToggle, "RIGHT", 2, 0)
    controls.versionChannelToggle:SetScript("OnClick", function(self)
        RandomDialogRP_VersionCheck.SetSharedChannel(self:GetChecked() and true or false)
    end)
    controls.versionChannelToggle:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("versionChannelToggle"))
        GameTooltip:AddLine(L("versionChannelTooltip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    controls.versionChannelToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

    controls.wildcardSettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    controls.wildcardSettingsHint = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    controls.wildcardSettingsHint:SetWidth(490)
    controls.wildcardSettingsHint:SetJustifyH("LEFT")
    controls.wildcardSettingsHint:SetWordWrap(true)

    controls.wildcardTermLabels = {}
    controls.wildcardTermFields = {}
    for _, option in ipairs(wildcardTermOptions) do
        local key = option.key
        local label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetText(L(option.label))
        controls.wildcardTermLabels[key] = label

        local field = CreateFrame("EditBox", nil, managerFrame, "InputBoxTemplate")
        field:SetSize(250, 22)
        field:SetAutoFocus(false)
        field:SetScript("OnTextChanged", function(self, userInput)
            if not userInput then return end
            if type(RandomDialogRPDB.wildcardTerms) ~= "table" then
                RandomDialogRPDB.wildcardTerms = {}
            end
            RandomDialogRPDB.wildcardTerms[key] = self:GetText() or ""
            RandomDialogRP_Profiles.SaveActive()
        end)
        controls.wildcardTermFields[key] = field
    end

    local function onLanguageSelected(self)
        RandomDialogRPDB.language = self.value
        UIDropDownMenu_SetSelectedValue(controls.langDropDown, RandomDialogRPDB.language)
        UIDropDownMenu_SetText(controls.langDropDown, RandomDialogRPDB.language == "ptBR" and "Português" or "English")
        RefreshMainPanelLabels()
        RefreshChatChannelDropDown()
        RefreshManagerUI()
        if RefreshProfileUI then RefreshProfileUI() end
        if RefreshPersonalityUI then RefreshPersonalityUI() end
    end

    local function initializeLanguageDropDown(self, level)
        local info = UIDropDownMenu_CreateInfo()
        info.text = "English"
        info.value = "enUS"
        info.func = onLanguageSelected
        info.checked = (RandomDialogRPDB.language == "enUS")
        UIDropDownMenu_AddButton(info, level)

        info = UIDropDownMenu_CreateInfo()
        info.text = "Português"
        info.value = "ptBR"
        info.func = onLanguageSelected
        info.checked = (RandomDialogRPDB.language == "ptBR")
        UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_Initialize(controls.langDropDown, initializeLanguageDropDown)
end

function RandomDialogRP_ManagerSettings.CreateWheelControls()
    controls.personalitySettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    controls.personalitySettingsTitle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 145, -379)
    controls.personalitySettingsTitle:SetText(L("personalitySettingsTitle"))

    controls.personalitySettingsDivider = managerFrame:CreateTexture(nil, "ARTWORK")
    controls.personalitySettingsDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
    controls.personalitySettingsDivider:SetHeight(1)
    controls.personalitySettingsDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, -370)
    controls.personalitySettingsDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -370)

    controls.emoteWheelSettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    controls.emoteWheelSettingsTitle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -174)

    controls.emoteWheelSettingsDivider = managerFrame:CreateTexture(nil, "ARTWORK")
    controls.emoteWheelSettingsDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
    controls.emoteWheelSettingsDivider:SetWidth(1)
    controls.emoteWheelSettingsDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 486, -163)
    controls.emoteWheelSettingsDivider:SetPoint("BOTTOMLEFT", managerFrame, "TOPLEFT", 486, -365)

    controls.emoteWheelModeLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    controls.emoteWheelModeLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -204)

    controls.emoteWheelModeDropDown = CreateFrame(
        "Frame",
        "RandomDialogRPEmoteWheelModeDropDown",
        managerFrame,
        "UIDropDownMenuTemplate"
    )
    controls.emoteWheelModeDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 490, -213)
    UIDropDownMenu_SetWidth(controls.emoteWheelModeDropDown, 145)

    controls.emoteWheelRememberPage = CreateFrame(
        "CheckButton", "RandomDialogRPEmoteWheelRememberPage", managerFrame, "UICheckButtonTemplate"
    )
    controls.emoteWheelRememberPage:SetSize(26, 26)
    controls.emoteWheelRememberPage:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 496, -253)
    controls.emoteWheelRememberPage.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    controls.emoteWheelRememberPage.label:SetPoint("LEFT", controls.emoteWheelRememberPage, "RIGHT", 2, 0)
    controls.emoteWheelRememberPage.label:SetWidth(135)
    controls.emoteWheelRememberPage.label:SetJustifyH("LEFT")
    controls.emoteWheelRememberPage.label:SetWordWrap(true)
    controls.emoteWheelRememberPage:SetScript("OnClick", function(self)
        RandomDialogRP_Wheel.SetRememberPage(self:GetChecked() and true or false)
    end)

    controls.emoteWheelBindingHint = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    controls.emoteWheelBindingHint:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -289)
    controls.emoteWheelBindingHint:SetWidth(165)
    controls.emoteWheelBindingHint:SetJustifyH("LEFT")
    controls.emoteWheelBindingHint:SetWordWrap(true)

    local function onEmoteWheelModeSelected(self)
        RandomDialogRP_Wheel.SetMode(self.value)
    end

    local function initializeEmoteWheelModeDropDown(self, level)
        for _, option in ipairs(emoteWheelModeOptions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = L(option.label)
            info.value = option.value
            info.func = onEmoteWheelModeSelected
            info.checked = RandomDialogRPDB.emoteWheelMode == option.value
            UIDropDownMenu_AddButton(info, level)
        end
    end
    UIDropDownMenu_Initialize(controls.emoteWheelModeDropDown, initializeEmoteWheelModeDropDown)

    RandomDialogRP_ManagerSettings.RefreshEmoteWheelSettingsUI = function()
        local mode = RandomDialogRPDB.emoteWheelMode == "emotes" and "emotes" or "categories"
        UIDropDownMenu_SetSelectedValue(controls.emoteWheelModeDropDown, mode)
        UIDropDownMenu_SetText(
            controls.emoteWheelModeDropDown,
            L(mode == "emotes" and "emoteWheelEmotes" or "emoteWheelCategories")
        )
        controls.emoteWheelRememberPage:SetChecked(
            RandomDialogRPDB.emoteWheel and RandomDialogRPDB.emoteWheel.rememberPage == true
        )
    end
end
