-- Shared UI helpers.
RandomDialogRP = RandomDialogRP or {}
RandomDialogRP_UI = RandomDialogRP_UI or {}

local responsiveFrames = {}

function RandomDialogRP_UI.RefreshResponsiveFrames()
    local availableWidth = UIParent:GetWidth() - 40
    local availableHeight = UIParent:GetHeight() - 40
    if availableWidth <= 0 or availableHeight <= 0 then return end

    for _, responsiveFrame in ipairs(responsiveFrames) do
        local scale = math.min(
            1,
            availableWidth / responsiveFrame:GetWidth(),
            availableHeight / responsiveFrame:GetHeight()
        )
        responsiveFrame:SetScale(scale)
    end
end

function RegisterResponsiveFrame(frame)
    table.insert(responsiveFrames, frame)
    RandomDialogRP_UI.RefreshResponsiveFrames()
end

function RandomDialogRP_UI.StyleButton(button)
    local normalTexture = button:GetNormalTexture()
    if normalTexture then
        normalTexture:SetVertexColor(0.82, 0.76, 0.58, 1)
    end

    local pushedTexture = button:GetPushedTexture()
    if pushedTexture then
        pushedTexture:SetVertexColor(0.9, 0.78, 0.32, 1)
    end

    local highlightTexture = button:GetHighlightTexture()
    if highlightTexture then
        highlightTexture:SetVertexColor(0.95, 0.82, 0.25, 0.5)
        highlightTexture:SetBlendMode("ADD")
    end

    local buttonText = button:GetFontString()
    if buttonText then
        buttonText:SetTextColor(1, 0.84, 0.15)
    end
end

UIParent:HookScript("OnSizeChanged", RandomDialogRP_UI.RefreshResponsiveFrames)

currentRace = "Tauren"
currentClass = RandomDialogRPDB.rpClass
currentPersonality = "Default" -- Variável de controle da personalidade ativa
buttonTexts = {}
editBox = nil
phraseClassOrder = RandomDialogRP_ClassOrder
phraseRaceClasses = RandomDialogRP_RaceClasses

function IsClassAvailableForRace(raceName, classToken)
    local availableClasses = phraseRaceClasses[raceName]
    return availableClasses and availableClasses[classToken] == true or false
end

function GetPhraseClassName(classToken)
    local localizedName = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classToken]
    if localizedName then return localizedName end
    local classNames = {
        WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter",
        ROGUE = "Rogue", PRIEST = "Priest", SHAMAN = "Shaman",
        MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid"
    }
    return classNames[classToken] or classToken
end

iconOptions = (GetMacroIcons and GetMacroIcons()) or {}
if #iconOptions == 0 then iconOptions = { "Interface\\Icons\\INV_Misc_QuestionMark" } end
chatChannels = {
    { value = "SAY", label = "sayChannel" },
    { value = "YELL", label = "yellChannel" },
    { value = "WHISPER", label = "whisperChannel" },
    { value = "GROUP", label = "groupChannel" }
}
