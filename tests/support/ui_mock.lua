local namedFrames = {}
local noOpMethods = {}
for _, name in ipairs({
    "ClearAllPoints", "ClearFocus", "EnableMouseWheel", "Raise", "RegisterForClicks",
    "SetAllPoints", "SetAutoFocus", "SetBackdrop", "SetBackdropBorderColor",
    "SetBackdropColor", "SetBlendMode", "SetClampedToScreen", "SetFocus",
    "SetFontObject", "SetFrameLevel", "SetFrameStrata", "SetHighlightFontObject",
    "SetJustifyH", "SetJustifyV", "SetMovable", "SetScale", "SetSpacing",
    "SetTextColor", "SetToplevel", "SetVertexColor", "SetWidth", "SetWordWrap",
    "GetChildren", "GetRegions", "GetHighlightTexture", "GetNormalTexture",
    "GetPushedTexture"
}) do noOpMethods[name] = true end
local function newFrame()
    local frame = { scripts = {}, scriptHandlers = {}, scriptHooks = {} }
    local function updateScript(event)
        local handler = frame.scriptHandlers[event]
        local hooks = frame.scriptHooks[event]
        if not handler and not hooks then
            frame.scripts[event] = nil
            return
        end
        frame.scripts[event] = function(...)
            if handler then handler(...) end
            for _, hook in ipairs(hooks or {}) do hook(...) end
        end
    end
    return setmetatable(frame, {
        __index = function(self, key)
            if key == "SetScript" then
                return function(_, event, handler)
                    self.scriptHandlers[event] = handler
                    updateScript(event)
                end
            elseif key == "HookScript" then
                return function(_, event, handler)
                    self.scriptHooks[event] = self.scriptHooks[event] or {}
                    table.insert(self.scriptHooks[event], handler)
                    updateScript(event)
                end
            elseif key == "SetText" then
                return function(_, text)
                    self.text = text
                    if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self, false) end
                end
            elseif key == "GetText" then
                return function() return rawget(self, "text") or "" end
            elseif key == "CreateFontString" then
                return function()
                    local region = newFrame()
                    self.regions = rawget(self, "regions") or {}
                    table.insert(self.regions, region)
                    return region
                end
            elseif key == "CreateTexture" then
                return function()
                    local texture = newFrame()
                    self.textures = rawget(self, "textures") or {}
                    table.insert(self.textures, texture)
                    return texture
                end
            elseif key == "GetFontString" then
                return function() return newFrame() end
            elseif key == "CreateMaskTexture" then
                return function() return newFrame() end
            elseif key == "SetTexture" then
                return function(_, texture) self.texture = texture end
            elseif key == "SetColorTexture" then
                return function(_, red, green, blue, alpha)
                    self.color = { red, green, blue, alpha }
                end
            elseif key == "AddMaskTexture" then
                return function(_, mask) self.mask = mask end
            elseif key == "EnableMouse" then
                return function(_, enabled) self.mouseEnabled = enabled end
            elseif key == "SetSize" then
                return function(_, width, height) self.width, self.height = width, height end
            elseif key == "SetPoint" then
                return function(_, ...) self.point = { ... } end
            elseif key == "SetParent" then
                return function(_, parent) self.parent = parent end
            elseif key == "GetParent" then
                return function() return self.parent end
            elseif key == "GetPoint" then
                return function() return unpack(self.point) end
            elseif key == "GetCenter" then
                return function() return unpack(self.center or { 0, 0 }) end
            elseif key == "GetEffectiveScale" then
                return function() return rawget(self, "scale") or 1 end
            elseif key == "RegisterForDrag" then
                return function(_, button) self.dragButton = button end
            elseif key == "StartMoving" then
                return function() self.moving = true end
            elseif key == "StopMovingOrSizing" then
                return function() self.moving = false end
            elseif key == "SetUserPlaced" then
                return function(_, placed) self.userPlaced = placed end
            elseif key == "SetHeight" then
                return function(_, height) self.height = height end
            elseif key == "SetScrollChild" then
                return function(_, child) self.scrollChild = child end
            elseif key == "SetVerticalScroll" then
                return function(_, value) self.verticalScroll = value end
            elseif key == "GetVerticalScroll" then
                return function() return rawget(self, "verticalScroll") or 0 end
            elseif key == "GetVerticalScrollRange" then
                return function() return 200 end
            elseif key == "GetWidth" or key == "GetHeight" then
                return function() return 500 end
            elseif key == "GetFrameLevel" then
                return function() return 1 end
            elseif key == "GetStringHeight" then
                return function() return rawget(self, "mockStringHeight") or 12 end
            elseif key == "Show" then
                return function()
                    local wasShown = rawget(self, "shown") ~= false
                    self.shown = true
                    if not wasShown and self.scripts.OnShow then self.scripts.OnShow(self) end
                end
            elseif key == "SetShown" then
                return function(_, shown)
                    if shown then self:Show() else self:Hide() end
                end
            elseif key == "SetEnabled" then
                return function(_, enabled) self.enabled = enabled end
            elseif key == "SetChecked" then
                return function(_, checked) self.checked = checked end
            elseif key == "GetChecked" then
                return function() return rawget(self, "checked") end
            elseif key == "Hide" then
                return function()
                    local wasShown = rawget(self, "shown") ~= false
                    self.shown = false
                    if wasShown and self.scripts.OnHide then self.scripts.OnHide(self) end
                end
            elseif key == "IsShown" then
                return function() return rawget(self, "shown") ~= false end
            elseif key == "IsMouseOver" then
                return function() return rawget(self, "mouseOver") == true end
            elseif key == "RegisterEvent" then
                return function(_, event)
                    self.events = rawget(self, "events") or {}
                    self.events[event] = true
                end
            elseif key == "UnregisterEvent" then
                return function(_, event) self.events[event] = nil end
            end
            if noOpMethods[key] then return function() end end
            if type(key) ~= "string" or not key:match("^[A-Z]") then return nil end
            error("Unsupported mock frame method: " .. tostring(key))
        end
    })
end

UIParent = newFrame()
RandomDialogRPDB = {
    language = "enUS",
    chatChannel = "SAY",
    wildcardTerms = { default = "friend", shift = "", ctrl = "", alt = "" }
}
RandomDialogRP_CustomDB = {
    Default = {
        greeting = {
            classes = { MAGE = { phrases = { "Class one", "Class two" } } },
            races = { Human = { phrases = { "Race one" } } }
        },
        empty = { classes = {}, races = {} }
    }
}
RandomDialogRP_ClassOrder = { "MAGE" }
RandomDialogRP_RaceClasses = { Human = { MAGE = true } }
RandomDialogRP_Icons = {}
local profileSaveCount = 0
RandomDialogRP_Profiles = { SaveActive = function() profileSaveCount = profileSaveCount + 1 end }
RandomDialogRP_VersionCheck = {
    SetSharedChannel = function(enabled) RandomDialogRPDB.versionSharedChannel = enabled end
}
local createdFrames = {}
CreateFrame = function(_, name)
    local frame = newFrame()
    table.insert(createdFrames, frame)
    if name then namedFrames[name] = frame end
    if name == "RandomDialogRPCategoryTargetDropDown" then
        _G[name .. "Button"] = newFrame()
    end
    return frame
end
StaticPopupDialogs = {}
UISpecialFrames = {}
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_AddButton = function() end
UIDropDownMenu_Initialize = function(dropDown, initialize)
    if dropDown == namedFrames.RandomDialogRPCatDropDown
        or dropDown == namedFrames.RandomDialogRPCategoryTargetDropDown then
        initialize(dropDown, 1)
    end
end
UIDropDownMenu_SetSelectedValue = function(dropDown, value) dropDown.selectedValue = value end
UIDropDownMenu_SetText = function(dropDown, text) dropDown.text = text end
UnitExists = function() return false end
IsShiftKeyDown = function() return false end
IsControlKeyDown = function() return false end
IsAltKeyDown = function() return false end
GetTime = function() return 1 end
local cursorX, cursorY = 0, 0
GetCursorPosition = function() return cursorX, cursorY end
local sent = {}
SendChatMessage = function(message) table.insert(sent, message) end
local performedEmotes = {}
DoEmote = function(emote) table.insert(performedEmotes, emote) end

GameTooltip = { lines = {} }
function GameTooltip:SetOwner() self.lines = {} end
function GameTooltip:SetText(text) table.insert(self.lines, text) end
function GameTooltip:AddLine(text) table.insert(self.lines, text) end
function GameTooltip:Show() self.shown = true end
function GameTooltip:Hide() self.shown = false end


local function findDivider(parent, y)
    for _, texture in ipairs(parent.textures or {}) do
        if texture.height == 1 and texture.point and texture.point[5] == y
            and texture.color and texture.color[1] == 0.36 then
            return texture
        end
    end
end

local function loadUI()
    dofile("RandomDialogRP\\localization\\Locales.lua")
    for path in io.lines("RandomDialogRP\\RandomDialogRP.toc") do
        if path == "core\\Group.lua" or path == "core\\Emotes.lua"
            or path == "core\\PhraseData.lua" or path == "core\\PhraseActions.lua" then
            dofile("RandomDialogRP\\" .. path)
        elseif path:match("^ui\\.+%.lua$") and path ~= "ui\\WheelEditor.lua" and path ~= "ui\\Minimap.lua" then
            if path == "ui\\ProfileManager.lua" then
                currentRace, currentClass, currentPersonality = "Human", "MAGE", "Default"
                RandomDialogRPDB.activePersonality = "Default"
                RandomDialogRP_CustomDB.Default.categoryOrder = { "greeting", "empty" }
            elseif path == "ui\\CategoryManager.lua" then
                iconOptions = { "Interface\\Icons\\INV_Misc_QuestionMark", "test-icon" }
            end
            dofile("RandomDialogRP\\" .. path)
        end
    end
end

return {
    namedFrames = namedFrames, newFrame = newFrame, createdFrames = createdFrames,
    sent = sent, performedEmotes = performedEmotes, findDivider = findDivider,
    saveCount = function() return profileSaveCount end,
    setCursor = function(x, y) cursorX, cursorY = x, y end,
    loadUI = loadUI
}
