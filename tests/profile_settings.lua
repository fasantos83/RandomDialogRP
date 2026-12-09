RandomDialogRPDB = {
    emoteWheelMode = "emotes",
    wildcardTerms = { default = "friend", shift = "friends" }
}
RandomDialogRP_CustomDB = {}
RandomDialogRP_Profiles = nil

dofile("RandomDialogRP\\core\\Profiles.lua")

assert(RandomDialogRP_Profiles.ActivateCurrent())
assert(RandomDialogRPDB.emoteWheelMode == "emotes")
assert(RandomDialogRPDB.profiles.Default.settings.emoteWheelMode == "emotes")
assert(RandomDialogRPDB.wildcardTerms.default == "friend")
assert(RandomDialogRPDB.wildcardTerms.shift == "friends")
assert(RandomDialogRPDB.wildcardTerms.ctrl == "" and RandomDialogRPDB.wildcardTerms.alt == "")

RandomDialogRPDB.emoteWheelMode = "categories"
RandomDialogRPDB.chatChannel = "GROUP"
RandomDialogRPDB.wildcardTerms.shift = "allies"
RandomDialogRP_CustomDB.Default = { greeting = { targetType = "friendly" } }
RandomDialogRP_Profiles.SaveActive()
RandomDialogRPDB.profiles.Second = {
    settings = {
        emoteWheelMode = "categories",
        wildcardTerms = { default = "pal", alt = "pals" }
    },
    custom = { Default = { greeting = { targetType = "enemy" } } }
}

assert(RandomDialogRP_Profiles.Activate("Second"))
assert(RandomDialogRPDB.emoteWheelMode == "categories")
assert(RandomDialogRPDB.chatChannel == "SAY")
assert(RandomDialogRPDB.wildcardTerms.default == "pal")
assert(RandomDialogRPDB.wildcardTerms.shift == "")
assert(RandomDialogRPDB.wildcardTerms.alt == "pals")
assert(RandomDialogRP_CustomDB.Default.greeting.targetType == "enemy")
RandomDialogRPDB.emoteWheelMode = "emotes"
RandomDialogRPDB.wildcardTerms.default = "companion"
RandomDialogRP_Profiles.SaveActive()
assert(RandomDialogRPDB.profiles.Second.settings.emoteWheelMode == "emotes")
assert(RandomDialogRPDB.profiles.Second.settings.wildcardTerms.default == "companion")
RandomDialogRPDB.emoteWheel.emotes = { "WAVE" }
RandomDialogRPDB.emoteWheel.categories.Default = { "greetings" }
RandomDialogRPDB.emoteWheel.position = { point = "TOP", relativePoint = "TOP", xOfs = 12, yOfs = -34 }
RandomDialogRPDB.emoteWheel.rememberPage = true
RandomDialogRPDB.emoteWheel.lastPages = { categories = 2, emotes = 3 }
RandomDialogRP_Profiles.SaveActive()

assert(RandomDialogRP_Profiles.Activate("Default"))
assert(RandomDialogRPDB.emoteWheelMode == "categories")
assert(RandomDialogRPDB.chatChannel == "GROUP")
assert(RandomDialogRPDB.wildcardTerms.default == "friend")
assert(RandomDialogRPDB.wildcardTerms.shift == "allies")
assert(RandomDialogRPDB.wildcardTerms.alt == "")
assert(RandomDialogRP_CustomDB.Default.greeting.targetType == "friendly")
assert(RandomDialogRPDB.emoteWheel.emotes == nil)
assert(RandomDialogRPDB.emoteWheel.categories.Default == nil)
assert(RandomDialogRPDB.emoteWheel.position == nil)
assert(RandomDialogRPDB.emoteWheel.rememberPage == nil and RandomDialogRPDB.emoteWheel.lastPages == nil)
assert(RandomDialogRP_Profiles.Activate("Second"))
assert(RandomDialogRPDB.emoteWheelMode == "emotes")
assert(RandomDialogRPDB.emoteWheel.emotes[1] == "WAVE")
assert(RandomDialogRPDB.emoteWheel.categories.Default[1] == "greetings")
assert(RandomDialogRPDB.emoteWheel.position.xOfs == 12 and RandomDialogRPDB.emoteWheel.position.yOfs == -34)
assert(RandomDialogRPDB.emoteWheel.rememberPage and RandomDialogRPDB.emoteWheel.lastPages.emotes == 3)

RandomDialogRPDB.profiles.Invalid = {
    settings = { emoteWheelMode = "invalid" },
    custom = {}
}
assert(RandomDialogRP_Profiles.Activate("Invalid"))
assert(RandomDialogRPDB.emoteWheelMode == "categories")

print("profile emote wheel setting tests passed")
