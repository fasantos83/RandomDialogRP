-- Addon initialization and slash commands.
eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
initialized = false

function InitializeAddon()
    if initialized then return end
    initialized = true

    RandomDialogRP_Profiles.ActivateCurrent()
    RandomDialogRP.Data.InitCustomDB(RandomDialogRP_Wheel.AddNewCategory)

    local _, playerRaceEnglish = UnitRace("player")
    if playerRaceEnglish then
        local raceUpper = string.upper(playerRaceEnglish)
        if string.find(raceUpper, "SKYBORNE") then
            currentRace = "Skyborne"
            print("|cFF00FF00[RandomDialogRP]|r " .. L("autoDetected") .. " " .. currentRace)
        elseif phraseRaceClasses[playerRaceEnglish] then
            currentRace = playerRaceEnglish
            print("|cFF00FF00[RandomDialogRP]|r " .. L("autoDetected") .. " " .. currentRace)
        end
    end

    local _, playerClass = UnitClass("player")
    if currentClass == nil then
        currentClass = IsClassAvailableForRace(currentRace, playerClass) and playerClass or "NONE"
    elseif currentClass ~= "NONE" and not IsClassAvailableForRace(currentRace, currentClass) then
        currentClass = "NONE"
    end
    RandomDialogRPDB.rpClass = currentClass
    RandomDialogRP_Profiles.SaveActive()
    selectedPhraseRace = currentRace
    EnsureSelectedCategory()

    UIDropDownMenu_SetSelectedValue(dropDown, currentRace)
    UIDropDownMenu_SetText(dropDown, currentRace)
    RefreshMainClassDropDown()
    RefreshMainPanelLabels()
    RefreshChatChannelDropDown()
    EnsureSelectedCategory()
    RefreshActionButtons()

    frame:SetPoint(
        RandomDialogRPDB.panel.point,
        UIParent,
        RandomDialogRPDB.panel.relativePoint,
        RandomDialogRPDB.panel.xOfs,
        RandomDialogRPDB.panel.yOfs
    )

    if RandomDialogRPDB.minimap and RandomDialogRPDB.minimap.angle then
        MoveMinimapButton(RandomDialogRPDB.minimap.angle)
    end
    UpdateMinimapButtonVisibility()
end

eventFrame:SetScript("OnEvent", function(self, event, addonName)
    if event == "PLAYER_LOGIN" or addonName == "RandomDialogRP" then
        InitializeAddon()
    end
end)

-- Slash Commands (/rp)
SLASH_RANDOMDIALOGRP1 = "/rp"
SlashCmdList["RANDOMDIALOGRP"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "reset" then
        ShowResetConfirmation()
    elseif msg == "config" or msg == "edit" then
        RefreshManagerUI()
        managerFrame:Show()
    elseif msg == "minimap" then
        SetMinimapButtonVisible(true)
        print("|cFF00FF00[RandomDialogRP]|r " .. L("minimapShown"))
    elseif frame:IsShown() then
        frame:Hide()
        print("|cFF00FF00[RandomDialogRP]|r " .. L("panelHidden"))
    else
        frame:Show()
        print("|cFF00FF00[RandomDialogRP]|r " .. L("panelShown"))
    end
end
