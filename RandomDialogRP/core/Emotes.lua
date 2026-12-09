-- Emote support and execution.
RandomDialogRP.Emotes = {}

RandomDialogRP.Emotes.options = {
    "AGREE", "AMAZE", "ANGRY", "APPLAUD", "ATTACKMYTARGET", "BARK", "BECKON",
    "BOW", "BYE", "CACKLE", "CHEER", "CHICKEN", "CHUCKLE", "CLAP", "COWER", "CRY",
    "DANCE", "DRINK", "EAT", "FLEE", "FLEX", "GLOAT", "GREET", "GROWL",
    "GUFFAW", "HAIL", "KISS", "KNEEL", "LAUGH", "LAYDOWN", "MOON",
    "NO", "NOD", "POINT", "ROAR", "RUDE", "SALUTE", "SHOUT", "SHRUG", "SIGH", "SIT",
    "SLEEP", "SMILE", "APOLOGIZE", "STARE", "SURPRISED", "TALK", "THANK",
    "THREATEN", "WAVE", "WELCOME", "WHISTLE", "WINK", "WORK", "YAWN"
}

local legacyEmoteAliases = { LOL = "LAUGH", SORRY = "APOLOGIZE", YES = "NOD" }

function RandomDialogRP.Emotes.ResolveEmote(emote)
    return legacyEmoteAliases[emote] or emote
end

function RandomDialogRP.Emotes.IsSupportedEmote(emote)
    if emote == "CHEST" then return false end
    local known = not MAXEMOTEINDEX
    if MAXEMOTEINDEX then
        for index = 1, MAXEMOTEINDEX do
            if _G["EMOTE" .. index .. "_TOKEN"] == emote then
                known = true
                break
            end
        end
    end
    return known
end

function RandomDialogRP.Emotes.PerformEmote(emote)
    emote = RandomDialogRP.Emotes.ResolveEmote(emote)
    if not RandomDialogRP.Emotes.IsSupportedEmote(emote) then
        print("|cFFFF0000[RandomDialogRP]|r " .. string.format(L("unsupportedEmote"), tostring(emote)))
        return
    end
    local restricted
    if C_ChatInfo and C_ChatInfo.PerformEmote then
        restricted = C_ChatInfo.PerformEmote(emote)
    else
        restricted = DoEmote(emote)
    end
    if restricted then
        print("|cFFFF0000[RandomDialogRP]|r " .. string.format(L("restrictedEmote"), tostring(emote)))
    end
end
