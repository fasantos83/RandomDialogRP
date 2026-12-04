-- Settings controls for the manager.
local wildcardTermOptions = {
    { key = "default", label = "wildcardDefaultLabel" },
    { key = "shift", label = "wildcardShiftLabel" },
    { key = "ctrl", label = "wildcardCtrlLabel" },
    { key = "alt", label = "wildcardAltLabel" }
}

RandomDialogRP_ManagerSettings = { wildcardTermOptions = wildcardTermOptions }

function RandomDialogRP_ManagerSettings.CreateGeneralControls()
    languageSectionLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    languageSectionLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -75)

    langDropDown = CreateFrame("Frame", "RandomDialogRPLangDropDown", managerFrame, "UIDropDownMenuTemplate")
    langDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 8, -85)
    UIDropDownMenu_SetWidth(langDropDown, 80)

    RandomDialogRPMinimapToggle = CreateFrame(
        "CheckButton",
        "RandomDialogRPMinimapToggle",
        managerFrame,
        "UICheckButtonTemplate"
    )
    RandomDialogRPMinimapToggle:SetSize(26, 26)
    RandomDialogRPMinimapToggle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 295, -80)
    RandomDialogRPMinimapToggle.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    RandomDialogRPMinimapToggle.label:SetPoint("LEFT", RandomDialogRPMinimapToggle, "RIGHT", 2, 0)
    RandomDialogRPMinimapToggle:SetScript("OnClick", function(self)
        SetMinimapButtonVisible(self:GetChecked())
    end)

    RandomDialogRPVersionChannelToggle = CreateFrame(
        "CheckButton", "RandomDialogRPVersionChannelToggle", managerFrame, "UICheckButtonTemplate"
    )
    RandomDialogRPVersionChannelToggle:SetSize(26, 26)
    RandomDialogRPVersionChannelToggle.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    RandomDialogRPVersionChannelToggle.label:SetPoint("LEFT", RandomDialogRPVersionChannelToggle, "RIGHT", 2, 0)
    RandomDialogRPVersionChannelToggle:SetScript("OnClick", function(self)
        RandomDialogRP_VersionCheck.SetSharedChannel(self:GetChecked() and true or false)
    end)
    RandomDialogRPVersionChannelToggle:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("versionChannelToggle"))
        GameTooltip:AddLine(L("versionChannelTooltip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    RandomDialogRPVersionChannelToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

    wildcardSettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    wildcardSettingsHint = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    wildcardSettingsHint:SetWidth(490)
    wildcardSettingsHint:SetJustifyH("LEFT")
    wildcardSettingsHint:SetWordWrap(true)

    wildcardTermLabels = {}
    wildcardTermFields = {}
    for _, option in ipairs(wildcardTermOptions) do
        local key = option.key
        local label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetText(L(option.label))
        wildcardTermLabels[key] = label

        local field = CreateFrame("EditBox", nil, managerFrame, "InputBoxTemplate")
        field:SetSize(250, 22)
        field:SetAutoFocus(false)
        field:SetScript("OnTextChanged", function(self)
            if type(RandomDialogRPDB.wildcardTerms) ~= "table" then
                RandomDialogRPDB.wildcardTerms = {}
            end
            RandomDialogRPDB.wildcardTerms[key] = self:GetText() or ""
            RandomDialogRP_Profiles.SaveActive()
        end)
        wildcardTermFields[key] = field
    end

    function LangDropDown_OnClick(self)
        RandomDialogRPDB.language = self.value
        UIDropDownMenu_SetSelectedValue(langDropDown, RandomDialogRPDB.language)
        UIDropDownMenu_SetText(langDropDown, RandomDialogRPDB.language == "ptBR" and "Português" or "English")
        RefreshMainPanelLabels()
        RefreshChatChannelDropDown()
        RefreshManagerUI()
        if RefreshProfileUI then RefreshProfileUI() end
        if RefreshPersonalityUI then RefreshPersonalityUI() end
    end

    function LangDropDown_Initialize(self, level)
        local info = UIDropDownMenu_CreateInfo()
        info.text = "English"
        info.value = "enUS"
        info.func = LangDropDown_OnClick
        info.checked = (RandomDialogRPDB.language == "enUS")
        UIDropDownMenu_AddButton(info, level)

        info = UIDropDownMenu_CreateInfo()
        info.text = "Português"
        info.value = "ptBR"
        info.func = LangDropDown_OnClick
        info.checked = (RandomDialogRPDB.language == "ptBR")
        UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_Initialize(langDropDown, LangDropDown_Initialize)
end

function RandomDialogRP_ManagerSettings.CreateWheelControls()
    personalitySettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    personalitySettingsTitle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 145, -379)
    personalitySettingsTitle:SetText(L("personalitySettingsTitle"))

    personalitySettingsDivider = managerFrame:CreateTexture(nil, "ARTWORK")
    personalitySettingsDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
    personalitySettingsDivider:SetHeight(1)
    personalitySettingsDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 136, -370)
    personalitySettingsDivider:SetPoint("TOPRIGHT", managerFrame, "TOPRIGHT", -16, -370)

    emoteWheelSettingsTitle = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    emoteWheelSettingsTitle:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -174)

    emoteWheelSettingsDivider = managerFrame:CreateTexture(nil, "ARTWORK")
    emoteWheelSettingsDivider:SetColorTexture(0.36, 0.32, 0.17, 0.75)
    emoteWheelSettingsDivider:SetWidth(1)
    emoteWheelSettingsDivider:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 486, -163)
    emoteWheelSettingsDivider:SetPoint("BOTTOMLEFT", managerFrame, "TOPLEFT", 486, -365)

    emoteWheelModeLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    emoteWheelModeLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -204)

    emoteWheelModeDropDown = CreateFrame(
        "Frame",
        "RandomDialogRPEmoteWheelModeDropDown",
        managerFrame,
        "UIDropDownMenuTemplate"
    )
    emoteWheelModeDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 490, -213)
    UIDropDownMenu_SetWidth(emoteWheelModeDropDown, 145)

    emoteWheelRememberPage = CreateFrame(
        "CheckButton", "RandomDialogRPEmoteWheelRememberPage", managerFrame, "UICheckButtonTemplate"
    )
    emoteWheelRememberPage:SetSize(26, 26)
    emoteWheelRememberPage:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 496, -253)
    emoteWheelRememberPage.label = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    emoteWheelRememberPage.label:SetPoint("LEFT", emoteWheelRememberPage, "RIGHT", 2, 0)
    emoteWheelRememberPage.label:SetWidth(135)
    emoteWheelRememberPage.label:SetJustifyH("LEFT")
    emoteWheelRememberPage.label:SetWordWrap(true)
    emoteWheelRememberPage:SetScript("OnClick", function(self)
        RandomDialogRP_Wheel.SetRememberPage(self:GetChecked() and true or false)
    end)

    emoteWheelBindingHint = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    emoteWheelBindingHint:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 500, -289)
    emoteWheelBindingHint:SetWidth(165)
    emoteWheelBindingHint:SetJustifyH("LEFT")
    emoteWheelBindingHint:SetWordWrap(true)

    function EmoteWheelModeDropDown_OnClick(self)
        RandomDialogRP_Wheel.SetMode(self.value)
    end

    function EmoteWheelModeDropDown_Initialize(self, level)
        for _, option in ipairs({
            { value = "categories", label = "emoteWheelCategories" },
            { value = "emotes", label = "emoteWheelEmotes" }
        }) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = L(option.label)
            info.value = option.value
            info.func = EmoteWheelModeDropDown_OnClick
            info.checked = RandomDialogRPDB.emoteWheelMode == option.value
            UIDropDownMenu_AddButton(info, level)
        end
    end
    UIDropDownMenu_Initialize(emoteWheelModeDropDown, EmoteWheelModeDropDown_Initialize)

    function RefreshEmoteWheelSettingsUI()
        local mode = RandomDialogRPDB.emoteWheelMode == "emotes" and "emotes" or "categories"
        UIDropDownMenu_SetSelectedValue(emoteWheelModeDropDown, mode)
        UIDropDownMenu_SetText(
            emoteWheelModeDropDown,
            L(mode == "emotes" and "emoteWheelEmotes" or "emoteWheelCategories")
        )
        emoteWheelRememberPage:SetChecked(RandomDialogRPDB.emoteWheel and RandomDialogRPDB.emoteWheel.rememberPage == true)
    end
end
