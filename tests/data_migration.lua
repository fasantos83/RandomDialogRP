local mock = dofile("tests\\support\\ui_mock.lua")
mock.loadUI()

RandomDialogRP_Defaults = {
    Default = {
        greetings = {
            races = { Human = { phrases = { "Default greeting" }, emote = "WAVE" } },
            classes = {}
        }
    }
}
RandomDialogRP_CustomDB = {
    Default = {},
    Human = {
        categoryOrder = { "legacy" },
        legacy = { phrases = { "Old greeting" }, label = "Legacy", icon = "old-icon" },
        classPhrases = {
            MAGE = { legacy = { phrases = { "Class greeting", "Class greeting" } } }
        }
    }
}

local added = {}
local function onCategoryAdded(category) table.insert(added, category) end
RandomDialogRP.Data.InitCustomDB(onCategoryAdded)
local personality = RandomDialogRP_CustomDB.Default
assert(RandomDialogRP_CustomDB.Human == nil)
assert(personality.categoryOrder[1] == "legacy")
assert(personality.legacy.races.Human.phrases[1] == "Old greeting")
assert(personality.legacy.classes.MAGE.phrases[1] == "Class greeting")
assert(#personality.legacy.classes.MAGE.phrases == 1)
assert(RandomDialogRP.Data.GetCategoryLabel("legacy") == "Legacy")
assert(RandomDialogRP.Data.GetCategoryIcon("legacy") == "old-icon")
assert(personality.greetings.races.Human.phrases[1] == "Default greeting")
assert(#added > 0)

local addedCount = #added
RandomDialogRP.Data.InitCustomDB(onCategoryAdded)
assert(#added == addedCount)
assert(#personality.legacy.classes.MAGE.phrases == 1)
assert(#personality.greetings.races.Human.phrases == 1)
print("phrase data migration tests passed")
