local mock = dofile("tests\\support\\ui_mock.lua")
RandomDialogRPDB = {}
RandomDialogRP_CustomDB = {}
RandomDialogRP_Profiles = nil
Minimap = mock.newFrame()
SlashCmdList = {}
UnitName = function() return "Tester" end
GetRealmName = function() return "Realm" end
UnitRace = function() return "Human", "Human" end
UnitClass = function() return "Mage", "MAGE" end
C_AddOns = { GetAddOnMetadata = function() return "4.3.0" end }

for path in io.lines("RandomDialogRP\\RandomDialogRP.toc") do
    if path:match("%.lua$") then dofile("RandomDialogRP\\" .. path) end
end

eventFrame.scripts.OnEvent(eventFrame, "ADDON_LOADED", "RandomDialogRP")
assert(initialized and currentRace == "Human")
assert(RandomDialogRPDB.activeProfile == "Default")
assert(RandomDialogRP_CustomDB.Default.greetings)
assert(#RandomDialogRP.Data.GetCategories() > 0)
assert(RandomDialogRP.Manager.category)
assert(#mock.sent == 0)
print("addon startup tests passed")
