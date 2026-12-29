-- Addon initialization and slash commands.
eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initialized = false

function InitializeAddon()
    if initialized then return true end
    local _, playerRaceEnglish = UnitRace("player")
    local _, playerClass = UnitClass("player")
    if not playerRaceEnglish or not playerClass then return false end
    if not RandomDialogRP_Profiles.ActivateCharacter() then return false end
    RandomDialogRP.Data.InitCustomDB(RandomDialogRP_Wheel.AddNewCategory)

    local raceUpper = string.upper(playerRaceEnglish)
    if string.find(raceUpper, "SKYBORNE") then
        currentRace = "Skyborne"
        print("|cFF00FF00[RandomDialogRP]|r " .. L("autoDetected") .. " " .. currentRace)
    elseif phraseRaceClasses[playerRaceEnglish] then
        currentRace = playerRaceEnglish
        print("|cFF00FF00[RandomDialogRP]|r " .. L("autoDetected") .. " " .. currentRace)
    end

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

    frame:ClearAllPoints()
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
    initialized = true
    return true
end

function EnsureAddonInitialized()
    if InitializeAddon() then return true end
    print("|cFFFF0000[RandomDialogRP]|r " .. L("characterIdentityUnavailable"))
    return false
end

eventFrame:SetScript("OnEvent", function(self, event, addonName)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" or addonName == "RandomDialogRP" then
        if not InitializeAddon() and event == "PLAYER_LOGIN" then
            print("|cFFFF0000[RandomDialogRP]|r " .. L("characterIdentityUnavailable"))
        end
    end
end)

-- Slash Commands (/rp)
SLASH_RANDOMDIALOGRP1 = "/rp"
SlashCmdList["RANDOMDIALOGRP"] = function(msg)
    if not EnsureAddonInitialized() then return end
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
