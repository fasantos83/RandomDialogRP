local prefix = "RDRPVersion"
local channelName = "RandomDialogRPUpdates"
local frame = CreateFrame("Frame")
local localVersion
local localParts
local ready = false
local warnedUpdate = false
local warnedSend = false
local sharedGeneration = 0
local lastRequest = {}
local lastResponse = {}
local pendingRequest = {}
local pendingResponse = {}

RandomDialogRP_VersionCheck = {}

local function ParseVersion(version)
    if type(version) ~= "string" or #version > 20 then return nil end
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    if not major then return nil end
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)
    if major > 999999 or minor > 999999 or patch > 999999 then return nil end
    return { major, minor, patch }
end

local function CompareVersions(left, right)
    for i = 1, 3 do
        if left[i] ~= right[i] then return left[i] > right[i] and 1 or -1 end
    end
    return 0
end

local function PrintMessage(key, ...)
    print("|cFF00FF00[RandomDialogRP]|r " .. string.format(L(key), ...))
end

local function OutsideInstance()
    return not IsInInstance()
end

local function ChannelTarget(distribution)
    if distribution == "CHANNEL" then
        if not RandomDialogRPDB.versionSharedChannel or not OutsideInstance() then return nil end
        local id = GetChannelName(channelName)
        if id and id > 0 then return id end
    elseif distribution == "GUILD" then
        if IsInGuild() then return true end
    elseif distribution == "INSTANCE_CHAT" then
        if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return true end
    elseif distribution == "RAID" then
        if IsInRaid() then return true end
    elseif distribution == "PARTY" then
        if IsInGroup() and not IsInRaid() then return true end
    end
    return nil
end

local function Send(distribution, message)
    if not ready then return end
    local target = ChannelTarget(distribution)
    if not target then return end
    local send = C_ChatInfo.SendAddonMessage
    local result
    if securecall then
        result = securecall(send, prefix, message, distribution, distribution == "CHANNEL" and target or nil)
    else
        result = send(prefix, message, distribution, distribution == "CHANNEL" and target or nil)
    end
    if result ~= nil and result ~= true and result ~= 0 and not warnedSend then
        warnedSend = true
        PrintMessage("versionSendFailed")
    end
end

local function Request(distribution)
    if not ready or not ChannelTarget(distribution) then return end
    local now = GetTime()
    local last = lastRequest[distribution]
    if last and now - last < 30 then
        if not pendingRequest[distribution] then
            pendingRequest[distribution] = true
            C_Timer.After(30 - (now - last), function()
                pendingRequest[distribution] = nil
                Request(distribution)
            end)
        end
        return
    end
    lastRequest[distribution] = now
    Send(distribution, "Q:" .. localVersion)
end

local function RequestGroups()
    local distribution
    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        distribution = "INSTANCE_CHAT"
    else
        distribution = IsInRaid() and "RAID" or "PARTY"
    end
    Request(distribution)
    Request("GUILD")
end

local function LeaveSharedChannel()
    if (GetChannelName(channelName) or 0) <= 0 then return end
    if securecall then
        securecall(LeaveChannelByName, channelName)
    else
        LeaveChannelByName(channelName)
    end
end

local function JoinSharedChannel()
    if not ready or not RandomDialogRPDB.versionSharedChannel or not OutsideInstance() then return end
    sharedGeneration = sharedGeneration + 1
    local generation = sharedGeneration
    local id = GetChannelName(channelName)
    local attemptedJoin = not id or id <= 0
    if not attemptedJoin then
        Request("CHANNEL")
    else
        if securecall then
            securecall(JoinChannelByName, channelName, nil, 0, 0)
        else
            JoinChannelByName(channelName, nil, 0, 0)
        end
        C_Timer.After(5, function()
            if not RandomDialogRPDB.versionSharedChannel then
                LeaveSharedChannel()
                return
            end
            if generation ~= sharedGeneration or not OutsideInstance() then return end
            local joined = GetChannelName(channelName)
            if not joined or joined <= 0 then
                PrintMessage("versionChannelUnavailable")
                return
            end
            Request("CHANNEL")
        end)
    end
    C_Timer.After(40, function()
        if attemptedJoin and not RandomDialogRPDB.versionSharedChannel then
            LeaveSharedChannel()
        elseif generation == sharedGeneration then
            Request("CHANNEL")
        end
    end)
end

function RandomDialogRP_VersionCheck.SetSharedChannel(enabled)
    RandomDialogRPDB.versionSharedChannel = enabled == true
    sharedGeneration = sharedGeneration + 1
    if enabled then
        JoinSharedChannel()
    else
        LeaveSharedChannel()
    end
end

local function OnMessage(receivedPrefix, message, distribution)
    if canaccessvalue and (not canaccessvalue(receivedPrefix) or not canaccessvalue(message)
        or not canaccessvalue(distribution)) then return end
    if receivedPrefix ~= prefix or not ChannelTarget(distribution) or type(message) ~= "string" then return end
    local kind, version = message:match("^([QV]):(%d+%.%d+%.%d+)$")
    local parts = ParseVersion(version)
    if not parts or not localParts then return end
    local comparison = CompareVersions(parts, localParts)
    if comparison > 0 and not warnedUpdate then
        warnedUpdate = true
        PrintMessage("versionUpdateAvailable", localVersion, version)
    end
    if kind == "V" and comparison >= 0 then
        pendingResponse[distribution] = nil
    elseif kind == "Q" and comparison < 0 and not pendingResponse[distribution]
        and (not lastResponse[distribution] or GetTime() - lastResponse[distribution] >= 30) then
        local token = {}
        pendingResponse[distribution] = token
        C_Timer.After(1 + math.random() * 3, function()
            if pendingResponse[distribution] ~= token then return end
            pendingResponse[distribution] = nil
            if ChannelTarget(distribution) then
                lastResponse[distribution] = GetTime()
                Send(distribution, "V:" .. localVersion)
            end
        end)
    end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:RegisterEvent("PLAYER_GUILD_UPDATE")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
        localVersion = getMetadata and getMetadata("RandomDialogRP", "Version")
        localParts = ParseVersion(localVersion)
        if not localParts or not C_ChatInfo or not C_ChatInfo.RegisterAddonMessagePrefix
            or not C_ChatInfo.SendAddonMessage or C_ChatInfo.RegisterAddonMessagePrefix(prefix) == false then
            PrintMessage("versionCheckUnavailable")
            return
        end
        ready = true
        C_Timer.After(5, RequestGroups)
        C_Timer.After(40, RequestGroups)
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(10, JoinSharedChannel)
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_GUILD_UPDATE" then
        if ready then C_Timer.After(2, RequestGroups) end
    elseif event == "CHAT_MSG_ADDON" then
        OnMessage(...)
    end
end)
