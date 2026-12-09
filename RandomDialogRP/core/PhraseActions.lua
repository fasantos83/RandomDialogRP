-- Phrase targeting and chat actions.
local recentPhraseSelections = {}
local phraseRepeatWindow = 10

local function TargetMatchesCategory(targetType)
    if targetType == "all" or not UnitExists("target") then return true end
    if targetType == "friendly" then return UnitIsFriend("player", "target") and true or false end
    if targetType == "enemy" then return UnitIsEnemy("player", "target") and true or false end
    return false
end

local function NormalizeWildcardTerm(term)
    if type(term) ~= "string" then return "" end
    return string.gsub(term, "^%s*(.-)%s*$", "%1")
end

local function GetNoTargetWildcard()
    local terms = type(RandomDialogRPDB.wildcardTerms) == "table"
        and RandomDialogRPDB.wildcardTerms or {}
    local defaultTerm = NormalizeWildcardTerm(terms.default)
    if defaultTerm == "" then defaultTerm = "friend" end

    local modifier
    if IsShiftKeyDown and IsShiftKeyDown() then
        modifier = "shift"
    elseif IsControlKeyDown and IsControlKeyDown() then
        modifier = "ctrl"
    elseif IsAltKeyDown and IsAltKeyDown() then
        modifier = "alt"
    end

    local modifierTerm = modifier and terms[modifier]
    if type(modifierTerm) == "string" then
        modifierTerm = NormalizeWildcardTerm(modifierTerm)
        if modifierTerm ~= "" then return modifierTerm end
    end
    return defaultTerm
end

local function GetTargetName()
    if not UnitExists("target") then return GetNoTargetWildcard() end
    if UnitFullName then
        local name = UnitFullName("target")
        if name and name ~= "" then return name end
    end
    local targetName = UnitName("target")
    if not targetName or targetName == "" then return GetNoTargetWildcard() end
    return string.match(targetName, "^[^-]+") or targetName
end

local function GetWhisperTarget()
    if not UnitExists("target") then return nil end
    if UnitIsPlayer and not UnitIsPlayer("target") then return nil end
    if UnitFullName then
        local name, realm = UnitFullName("target")
        if name and name ~= "" then
            return realm and realm ~= "" and name .. "-" .. realm or name
        end
    end
    return UnitName("target")
end

function RandomDialogRP.ExecuteRP(category)
    local targetType = RandomDialogRP.Data.GetCategoryTargetType(category)
    if targetType ~= "all" and targetType ~= "friendly" and targetType ~= "enemy" then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("categoryTargetInvalid"))
        return
    end
    local targetMatches = TargetMatchesCategory(targetType)
    local channel = RandomDialogRPDB.chatChannel or "SAY"
    if channel == "GROUP" then
        channel = RandomDialogRP.GetGroupChannel()
        if not channel then
            print("|cFFFF0000[RandomDialogRP]|r " .. L("groupRequired"))
            return
        end
    end
    if not targetMatches and channel == "WHISPER" then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("categoryTargetWhisperMismatch"))
        return
    end
    local classData, raceData = RandomDialogRP.Data.GetActionPhraseData(category)
    local classPhrases = classData and classData.phrases or {}
    local racePhrases = raceData and raceData.phrases or {}
    local phrases = {}
    local activeEmote = "WAVE"

    local useClassPhrases = #classPhrases > 0
        and (#racePhrases == 0 or math.random() < 0.8)
    if useClassPhrases then
        phrases = classPhrases
        activeEmote = classData.emote or "WAVE"
    elseif #racePhrases > 0 then
        phrases = racePhrases
        activeEmote = raceData.emote or "WAVE"
    end

    if not phrases or #phrases == 0 then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("noPhrases"))
        return
    end

    local now = GetTime()
    local selectionKey = currentPersonality .. ":" .. currentRace .. ":" .. (currentClass or "NONE") .. ":" .. category
    local recent = recentPhraseSelections[selectionKey]
    local index
    if #phrases > 1 and recent and now - recent.time <= phraseRepeatWindow then
        repeat
            index = math.random(1, #phrases)
        until index ~= recent.index
    else
        index = math.random(1, #phrases)
    end

    local phrase = phrases[index]
    local basePhrase = RandomDialogRP.Data.GetPhraseText(phrase)
    local target = targetMatches and GetTargetName() or GetNoTargetWildcard()
    local formattedPhrase = string.format(basePhrase, target)

    if channel == "WHISPER" then
        local targetName = GetWhisperTarget()
        if not targetName or targetName == "" then
            if UnitExists("target") then
                print("|cFFFF0000[RandomDialogRP]|r " .. L("whisperPlayerRequired"))
            else
                print("|cFFFF0000[RandomDialogRP]|r " .. L("whisperTargetRequired"))
            end
            return
        end
        SendChatMessage(formattedPhrase, "WHISPER", nil, targetName)
    else
        SendChatMessage(formattedPhrase, channel)
    end

    recentPhraseSelections[selectionKey] = { index = index, time = now }
    local emote = RandomDialogRP.Data.GetPhraseEmote(phrase, { emote = activeEmote })
    if emote and targetMatches then
        RandomDialogRP.Emotes.PerformEmote(emote)
    end
end