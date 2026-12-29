-- Account-wide named profile storage and migration with personality support.

RandomDialogRPDB = RandomDialogRPDB or {}
RandomDialogRP_CustomDB = RandomDialogRP_CustomDB or {}
RandomDialogRP_Profiles = RandomDialogRP_Profiles or {}

local currentCharacterKey

local function GetProfileKey()
    local characterName = UnitName("player") or "UnknownCharacter"
    local realmName = GetRealmName() or "UnknownRealm"
    if realmName == "" then realmName = "UnknownRealm" end
    return realmName .. "-" .. characterName
end

local function CopyTable(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do
        copy[key] = CopyTable(item)
    end
    return copy
end

function RandomDialogRP_Profiles.EnsureStore()
    RandomDialogRPDB.activePersonality = RandomDialogRPDB.activePersonality or "Default"
    if type(RandomDialogRPDB.profiles) ~= "table" then
        local legacySettings = {
            panel = RandomDialogRPDB.panel,
            minimap = RandomDialogRPDB.minimap,
            language = RandomDialogRPDB.language,
            chatChannel = RandomDialogRPDB.chatChannel,
            rpClass = RandomDialogRPDB.rpClass,
            activePersonality = RandomDialogRPDB.activePersonality,
            emoteWheelMode = RandomDialogRPDB.emoteWheelMode,
            emoteWheel = RandomDialogRPDB.emoteWheel,
            wildcardTerms = RandomDialogRPDB.wildcardTerms
        }
        RandomDialogRPDB.profiles = {
            Default = {
                settings = legacySettings,
                custom = RandomDialogRP_CustomDB
            }
        }
        RandomDialogRPDB.activeProfile = "Default"
        RandomDialogRPDB.profileSchemaVersion = 2
    elseif not RandomDialogRPDB.profileSchemaVersion then
        local oldProfiles = RandomDialogRPDB.profiles
        local namedProfiles = {}
        local profileKey = GetProfileKey()
        local currentProfile = oldProfiles[profileKey]
        if currentProfile then
            namedProfiles.Default = currentProfile
        end
        for key, profile in pairs(oldProfiles) do
            if key ~= profileKey and type(profile) == "table" and profile.custom then
                local name = profile.character or key
                if namedProfiles[name] then name = key end
                namedProfiles[name] = profile
            end
        end
        namedProfiles.Default = namedProfiles.Default or {
            settings = {},
            custom = RandomDialogRP_CustomDB
        }
        RandomDialogRPDB.profiles = namedProfiles
        RandomDialogRPDB.activeProfile = "Default"
        RandomDialogRPDB.profileSchemaVersion = 2
    elseif not RandomDialogRPDB.profiles.Default then
        RandomDialogRPDB.profiles.Default = {
            settings = {},
            custom = RandomDialogRP_CustomDB
        }
    end
end

function RandomDialogRP_Profiles.Activate(profileName)
    RandomDialogRP_Profiles.EnsureStore()
    local profile = RandomDialogRPDB.profiles[profileName]
    if not profile then return false end
    profile.settings = profile.settings or {}
    profile.settings.panel = profile.settings.panel or { point = "CENTER", relativePoint = "CENTER", xOfs = 0, yOfs = -100 }
    profile.settings.minimap = profile.settings.minimap or { angle = 45 }
    if profile.settings.minimap.visible == nil then
        profile.settings.minimap.visible = true
    end
    profile.settings.language = profile.settings.language or "enUS"
    profile.settings.chatChannel = profile.settings.chatChannel or "SAY"
    profile.settings.activePersonality = profile.settings.activePersonality or "Default"
    profile.settings.emoteWheelMode = profile.settings.emoteWheelMode
        or RandomDialogRPDB.emoteWheelMode
    if profile.settings.emoteWheelMode ~= "emotes" then
        profile.settings.emoteWheelMode = "categories"
    end
    profile.settings.emoteWheel = profile.settings.emoteWheel or { categories = {} }
    profile.settings.emoteWheel.categories = profile.settings.emoteWheel.categories or {}
    if type(profile.settings.wildcardTerms) ~= "table" then
        profile.settings.wildcardTerms = {}
    end
    local wildcardTerms = profile.settings.wildcardTerms
    if type(wildcardTerms.default) ~= "string" then wildcardTerms.default = "friend" end
    for _, modifier in ipairs({ "shift", "ctrl", "alt" }) do
        if type(wildcardTerms[modifier]) ~= "string" then wildcardTerms[modifier] = "" end
    end

    profile.custom = profile.custom or {}
    profile.name = profile.name or profileName

    RandomDialogRPDB.activeProfile = profileName
    if currentCharacterKey and RandomDialogRPDB.characterProfiles then
        RandomDialogRPDB.characterProfiles[currentCharacterKey] = profileName
    end
    RandomDialogRPDB.panel = profile.settings.panel
    RandomDialogRPDB.minimap = profile.settings.minimap
    RandomDialogRPDB.language = profile.settings.language
    RandomDialogRPDB.chatChannel = profile.settings.chatChannel
    RandomDialogRPDB.rpClass = profile.settings.rpClass
    RandomDialogRPDB.activePersonality = profile.settings.activePersonality
    RandomDialogRPDB.emoteWheelMode = profile.settings.emoteWheelMode
    RandomDialogRPDB.emoteWheel = profile.settings.emoteWheel
    RandomDialogRPDB.wildcardTerms = wildcardTerms

    currentClass = profile.settings.rpClass
    currentPersonality = profile.settings.activePersonality
    RandomDialogRP_CustomDB = profile.custom
    return true
end

function RandomDialogRP_Profiles.ActivateCurrent()
    RandomDialogRP_Profiles.EnsureStore()
    local profileName = RandomDialogRPDB.activeProfile or "Default"
    if not RandomDialogRPDB.profiles[profileName] then profileName = "Default" end
    return RandomDialogRP_Profiles.Activate(profileName)
end

function RandomDialogRP_Profiles.ActivateCharacter()
    local name = UnitName("player")
    local realm = GetRealmName()
    if (not realm or realm == "") and UnitFullName then
        local _, fullRealm = UnitFullName("player")
        realm = fullRealm
    end
    if not name or name == "" or not realm or realm == "" then return false end

    currentCharacterKey = name .. "-" .. realm
    RandomDialogRP_Profiles.EnsureStore()
    RandomDialogRPDB.characterProfiles = RandomDialogRPDB.characterProfiles or {}
    local profileName = RandomDialogRPDB.characterProfiles[currentCharacterKey]
    if not profileName then
        profileName = currentCharacterKey
        local suffix = 2
        while RandomDialogRPDB.profiles[profileName] do
            profileName = currentCharacterKey .. " (" .. suffix .. ")"
            suffix = suffix + 1
        end
        RandomDialogRPDB.profiles[profileName] = {
            settings = { emoteWheelMode = "categories" },
            custom = {}
        }
    elseif not RandomDialogRPDB.profiles[profileName] then
        profileName = "Default"
    end
    return RandomDialogRP_Profiles.Activate(profileName)
end

function RandomDialogRP_Profiles.ReplaceReferences(oldName, newName)
    for character, profileName in pairs(RandomDialogRPDB.characterProfiles or {}) do
        if profileName == oldName then
            RandomDialogRPDB.characterProfiles[character] = newName
        end
    end
end

function RandomDialogRP_Profiles.Names()
    RandomDialogRP_Profiles.EnsureStore()
    local names = {}
    for name in pairs(RandomDialogRPDB.profiles) do table.insert(names, name) end
    table.sort(names)
    return names
end

function RandomDialogRP_Profiles.SaveActive()
    local profile = RandomDialogRPDB.profiles[RandomDialogRPDB.activeProfile]
    if profile then
        profile.settings.panel = RandomDialogRPDB.panel
        profile.settings.minimap = RandomDialogRPDB.minimap
        profile.settings.language = RandomDialogRPDB.language
        profile.settings.chatChannel = RandomDialogRPDB.chatChannel
        profile.settings.rpClass = RandomDialogRPDB.rpClass
        profile.settings.activePersonality = RandomDialogRPDB.activePersonality
        profile.settings.emoteWheelMode = RandomDialogRPDB.emoteWheelMode
        profile.settings.emoteWheel = RandomDialogRPDB.emoteWheel
        profile.settings.wildcardTerms = RandomDialogRPDB.wildcardTerms
        profile.custom = RandomDialogRP_CustomDB
    end
end

function RandomDialogRP_Profiles.Copy(value)
    return CopyTable(value)
end