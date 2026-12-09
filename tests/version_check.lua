local now = 0
local timers = {}
local sent = {}
local messages = {}
local joined = false
local joinAllowed = true
local joinDelay = 0
local inInstance = false
local grouped = true
local instanceGroup = false
local raid = false
local guild = true
local joins, leaves = 0, 0

local function advance(seconds)
    local finish = now + seconds
    while true do
        local nextIndex, nextTime
        for i, timer in ipairs(timers) do
            if timer.time <= finish and (not nextTime or timer.time < nextTime) then
                nextIndex, nextTime = i, timer.time
            end
        end
        if not nextIndex then break end
        now = nextTime
        local timer = table.remove(timers, nextIndex)
        timer.callback()
    end
    now = finish
end

RandomDialogRPDB = { language = "enUS" }
GetLocale = function() return "enUS" end
GetTime = function() return now end
IsInInstance = function() return inInstance end
LE_PARTY_CATEGORY_INSTANCE = 2
IsInGroup = function(category)
    if category == LE_PARTY_CATEGORY_INSTANCE then return instanceGroup end
    return grouped
end
IsInRaid = function() return raid end
IsInGuild = function() return guild end
GetChannelName = function(name)
    assert(name == "RandomDialogRPUpdates")
    return joined and 7 or 0
end
JoinChannelByName = function(name, password, chatFrame)
    assert(name == "RandomDialogRPUpdates" and password == nil and chatFrame == 0)
    joins = joins + 1
    if joinAllowed and joinDelay > 0 then
        C_Timer.After(joinDelay, function() joined = true end)
    else
        joined = joinAllowed
    end
end
LeaveChannelByName = function(name)
    assert(name == "RandomDialogRPUpdates")
    joined = false
    leaves = leaves + 1
end
C_Timer = { After = function(delay, callback)
    table.insert(timers, { time = now + delay, callback = callback })
end }
C_AddOns = { GetAddOnMetadata = function() return "4.2.9" end }
C_ChatInfo = {
    RegisterAddonMessagePrefix = function(prefix)
        assert(prefix == "RDRPVersion")
        return true
    end,
    SendAddonMessage = function(prefix, message, distribution, target)
        table.insert(sent, { prefix = prefix, message = message, distribution = distribution, target = target })
        return 0
    end
}
local versionFrame
CreateFrame = function()
    local frame = { events = {} }
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:SetScript(_, handler) self.handler = handler end
    versionFrame = frame
    return frame
end
local originalPrint = print
print = function(message) table.insert(messages, message) end

dofile("RandomDialogRP\\localization\\Locales.lua")
dofile("RandomDialogRP\\core\\Group.lua")
dofile("RandomDialogRP\\core\\VersionCheck.lua")
local function event(name, ...)
    assert(versionFrame.events[name])
    versionFrame.handler(versionFrame, name, ...)
end
local function receive(message, distribution, receivedPrefix)
    event("CHAT_MSG_ADDON", receivedPrefix or "RDRPVersion", message, distribution or "PARTY", "Other-Realm")
end
local function count(distribution, message)
    local total = 0
    for _, item in ipairs(sent) do
        if item.distribution == distribution and item.message == message then total = total + 1 end
    end
    return total
end

event("PLAYER_LOGIN")
event("PLAYER_ENTERING_WORLD")
advance(12)
assert(joins == 0 and not joined)
assert(count("PARTY", "Q:4.2.9") == 1 and count("GUILD", "Q:4.2.9") == 1)
receive("V:5.0.0", "CHANNEL")
receive("V:4.2.10", "PARTY", "OtherAddon")
receive("V:4.2.9-extra")
receive("V:4.2.8")
assert(#messages == 0)

receive("Q:4.2.8")
advance(4)
assert(count("PARTY", "V:4.2.9") == 1)
receive("Q:4.2.8")
advance(4)
assert(count("PARTY", "V:4.2.9") == 1)
receive("V:4.2.10")
receive("V:5.0.0")
assert(#messages == 1 and messages[1]:find("4.2.9", 1, true) and messages[1]:find("4.2.10", 1, true))

RandomDialogRP_VersionCheck.SetSharedChannel(true)
assert(RandomDialogRPDB.versionSharedChannel and joins == 1 and joined)
advance(5)
assert(count("CHANNEL", "Q:4.2.9") == 1)
assert(sent[#sent].target == 7)
receive("Q:4.2.8", "CHANNEL")
receive("V:4.2.9", "CHANNEL")
advance(4)
assert(count("CHANNEL", "V:4.2.9") == 0)
receive("Q:4.2.8", "CHANNEL")
RandomDialogRP_VersionCheck.SetSharedChannel(false)
assert(not RandomDialogRPDB.versionSharedChannel and leaves == 1 and not joined)
advance(45)
assert(count("CHANNEL", "V:4.2.9") == 0 and count("CHANNEL", "Q:4.2.9") == 1)

inInstance = true
RandomDialogRP_VersionCheck.SetSharedChannel(true)
event("PLAYER_ENTERING_WORLD")
advance(10)
assert(joins == 1)
inInstance = false
joinAllowed = false
event("PLAYER_ENTERING_WORLD")
advance(15)
assert(joins == 2 and #messages == 2 and messages[2]:find("Could not join", 1, true))
RandomDialogRP_VersionCheck.SetSharedChannel(false)

raid = true
event("GROUP_ROSTER_UPDATE")
advance(2)
assert(count("RAID", "Q:4.2.9") == 1)
instanceGroup = true
event("GROUP_ROSTER_UPDATE")
advance(2)
assert(count("INSTANCE_CHAT", "Q:4.2.9") == 1)

joinAllowed = true
joinDelay = 2
RandomDialogRP_VersionCheck.SetSharedChannel(true)
RandomDialogRP_VersionCheck.SetSharedChannel(false)
advance(5)
assert(not joined and leaves == 2)

C_ChatInfo.SendAddonMessage = function() return 3 end
event("GROUP_ROSTER_UPDATE")
advance(35)
assert(#messages == 3 and messages[3]:find("Could not send", 1, true))
event("GROUP_ROSTER_UPDATE")
advance(35)
assert(#messages == 3)
print = originalPrint
print("version check tests passed")
