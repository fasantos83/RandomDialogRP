local mock = dofile("tests\\support\\ui_mock.lua")
RandomDialogRPDB = {
    profileSchemaVersion = 2,
    activeProfile = "Default",
    profiles = {
        Default = { settings = { rpClass = "WARRIOR" }, custom = { preserved = "original" } },
        ["Tester-Realm"] = { settings = {}, custom = { preserved = "collision" } }
    }
}
RandomDialogRP_CustomDB = {}
RandomDialogRP_Profiles = nil
Minimap = mock.newFrame()
SlashCmdList = {}
local character, realm, race, class = "Tester", "Realm", "Human", "MAGE"
local fullRealm
UnitName = function() return character end
GetRealmName = function() return realm end
UnitFullName = function() return character, fullRealm end
UnitRace = function() return race, race end
UnitClass = function() return class, class end
C_AddOns = { GetAddOnMetadata = function() return "4.3.0" end }

for path in io.lines("RandomDialogRP\\RandomDialogRP.toc") do
    if path:match("%.lua$") then dofile("RandomDialogRP\\" .. path) end
end
_G.RandomDialogRPFrame = frame

class = nil
eventFrame.scripts.OnEvent(eventFrame, "ADDON_LOADED", "RandomDialogRP")
assert(not initialized and frame.point[1] == "CENTER")
local messages, originalPrint = {}, print
print = function(message) table.insert(messages, message) end
eventFrame.scripts.OnEvent(eventFrame, "PLAYER_LOGIN")
SlashCmdList.RANDOMDIALOGRP("")
SlashCmdList.RANDOMDIALOGRP("config")
RandomDialogRPMinimapButton.scripts.OnClick(RandomDialogRPMinimapButton, "LeftButton")
RandomDialogRPMinimapButton.scripts.OnDragStart(RandomDialogRPMinimapButton)
print = originalPrint
assert(not initialized and not frame:IsShown() and not managerFrame:IsShown())
assert(#messages == 5 and string.find(messages[1], L("characterIdentityUnavailable"), 1, true))
assert(not RandomDialogRPDB.characterProfiles)
class = "MAGE"
eventFrame.scripts.OnEvent(eventFrame, "PLAYER_ENTERING_WORLD")
assert(initialized and currentRace == "Human")
assert(frame.point[1] == "CENTER" and frame.point[5] == -100)
assert(currentClass == "MAGE")
assert(RandomDialogRPDB.activeProfile == "Tester-Realm (2)")
assert(RandomDialogRPDB.profiles.Default.settings.rpClass == "WARRIOR")
assert(RandomDialogRPDB.profiles.Default.custom.preserved == "original")
assert(RandomDialogRPDB.profiles["Tester-Realm"].custom.preserved == "collision")
assert(RandomDialogRP_CustomDB.Default.greetings)
assert(#RandomDialogRP.Data.GetCategories() > 0)
assert(RandomDialogRP.Manager.category)
assert(#mock.sent == 0)

RandomDialogRPDB.wildcardTerms.default = "first character"
RandomDialogRP_Profiles.SaveActive()
character, race, class = "Other", "Orc", "SHAMAN"
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "Other-Realm")
assert(currentRace == "Orc" and currentClass == "SHAMAN")
assert(RandomDialogRPDB.wildcardTerms.default == "friend")
assert(RandomDialogRPDB.profiles["Tester-Realm (2)"].settings.wildcardTerms.default == "first character")

character, race, class = "Tester", "Human", "MAGE"
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "Tester-Realm (2)")
assert(RandomDialogRPDB.wildcardTerms.default == "first character")

assert(RandomDialogRP_Profiles.Activate("Other-Realm"))
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "Other-Realm")
selectedProfileName = "Other-Realm"
profileNameBox:SetText("Shared")
renameProfileBtn.scripts.OnClick()
assert(RandomDialogRPDB.characterProfiles["Tester-Realm"] == "Shared")
assert(RandomDialogRPDB.characterProfiles["Other-Realm"] == "Shared")
assert(RandomDialogRPDB.activeProfile == "Shared")
StaticPopupDialogs["RANDOMDIALOGRP_DELETE_PROFILE_CONFIRM"].OnAccept(nil, "Shared")
assert(RandomDialogRPDB.characterProfiles["Tester-Realm"] == "Default")
assert(RandomDialogRPDB.characterProfiles["Other-Realm"] == "Default")
assert(RandomDialogRPDB.activeProfile == "Default")

character = nil
initialized = false
assert(not InitializeAddon())
assert(not initialized)
character = "New"
class = nil
assert(not InitializeAddon())
assert(not RandomDialogRPDB.characterProfiles["New-Realm"])
class = "MAGE"
frame:Hide()
SlashCmdList.RANDOMDIALOGRP("")
assert(initialized and frame:IsShown())
frame:Hide()
assert(RandomDialogRPDB.activeProfile == "New-Realm")

realm, class = "Another Realm", "DRUID"
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "New-Another Realm")
assert(currentClass == "NONE")
assert(RandomDialogRPDB.characterProfiles["New-Realm"] == "New-Realm")

StaticPopupDialogs["RANDOMDIALOGRP_RESET_CONFIRM"].OnAccept()
assert(RandomDialogRPDB.activeProfile == "New-Another Realm")
assert(RandomDialogRPDB.characterProfiles["New-Another Realm"] == "New-Another Realm")
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "New-Another Realm")

local initCustomDB = RandomDialogRP.Data.InitCustomDB
RandomDialogRP.Data.InitCustomDB = function() error("startup failure") end
initialized = false
assert(not pcall(InitializeAddon) and not initialized)
RandomDialogRP.Data.InitCustomDB = initCustomDB
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "New-Another Realm")
RandomDialogRPMinimapButton.scripts.OnClick(RandomDialogRPMinimapButton, "LeftButton")
assert(frame:IsShown())
frame:Hide()
SlashCmdList.RANDOMDIALOGRP("config")
assert(managerFrame:IsShown())

character, realm, race, class = "Paladin", "", "Human", "PALADIN"
fullRealm = nil
initialized = false
assert(not InitializeAddon())
fullRealm = "Realm"
SlashCmdList.RANDOMDIALOGRP("")
assert(initialized and frame:IsShown())
assert(RandomDialogRPDB.activeProfile == "Paladin-Realm")
assert(currentRace == "Human" and currentClass == "PALADIN")
initialized = false
assert(InitializeAddon())
assert(RandomDialogRPDB.activeProfile == "Paladin-Realm")
print("addon startup tests passed")
