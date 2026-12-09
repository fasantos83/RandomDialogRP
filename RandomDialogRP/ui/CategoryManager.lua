-- Category manager UI.
catDropDown = CreateFrame("Frame", "RandomDialogRPCatDropDown", managerFrame, "UIDropDownMenuTemplate")
catDropDown:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 10, -85)
UIDropDownMenu_SetWidth(catDropDown, 120)

categorySectionLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
categorySectionLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -75)

categoryNameFieldLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
categoryNameFieldLabel:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 20, -119)

local categoryDraft

function CatDropDown_OnClick(self)
    RandomDialogRP.Manager.category = self.value
    categoryDraft = nil
    UIDropDownMenu_SetSelectedValue(catDropDown, RandomDialogRP.Manager.category)
    UIDropDownMenu_SetText(catDropDown, RandomDialogRP.Data.GetCategoryLabel(RandomDialogRP.Manager.category, selectedPhraseRace))
    RefreshPhraseClassDropDown()
    RandomDialogRP.Manager.editingIndex = nil
    editBox:SetText("")
    RefreshManagerUI()
end

function CatDropDown_Initialize(self, level)
    for _, cat in ipairs(RandomDialogRP.Data.GetCategories(selectedPhraseRace)) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = RandomDialogRP.Data.GetCategoryLabel(cat, selectedPhraseRace)
        info.value = cat
        info.func = CatDropDown_OnClick
        info.checked = RandomDialogRP.Manager.category == cat and not (RandomDialogRP.Manager.tab == "categories" and categoryDraft and categoryDraft.isNew)
        UIDropDownMenu_AddButton(info, level)
    end
end
UIDropDownMenu_Initialize(catDropDown, CatDropDown_Initialize)

categoryNameBox = CreateFrame("EditBox", nil, managerFrame, "InputBoxTemplate")
categoryNameBox:SetSize(150, 20)
categoryNameBox:SetPoint("TOPLEFT", managerFrame, "TOPLEFT", 18, -133)
categoryNameBox:SetAutoFocus(false)

addCategoryBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
addCategoryBtn:SetSize(65, 22)

saveCategoryBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
saveCategoryBtn:SetSize(80, 22)

cancelCategoryBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
cancelCategoryBtn:SetSize(80, 22)

deleteCategoryBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
deleteCategoryBtn:SetSize(60, 22)

categoryIconBtn = CreateFrame("Button", nil, managerFrame, "UIPanelButtonTemplate")
categoryIconBtn:SetSize(24, 24)
categoryIconBtn:SetPoint("LEFT", categoryNameBox, "RIGHT", 8, 0)

categoryIconLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")

categoryIcon = categoryIconBtn:CreateTexture(nil, "ARTWORK")
categoryIcon:SetSize(18, 18)
categoryIcon:SetPoint("CENTER")

categoryTargetLabel = managerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
categoryTargetDropDown = CreateFrame("Frame", "RandomDialogRPCategoryTargetDropDown", managerFrame, "UIDropDownMenuTemplate")
UIDropDownMenu_SetWidth(categoryTargetDropDown, 150)
categoryTargetDropDown:EnableMouse(true)
local function ShowCategoryTargetTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(L("categoryTargetLabel"))
    GameTooltip:AddLine(L("categoryTargetTooltip"), 1, 1, 1, true)
    GameTooltip:Show()
end
local function HideCategoryTargetTooltip()
    GameTooltip:Hide()
end
categoryTargetDropDown:HookScript("OnEnter", ShowCategoryTargetTooltip)
categoryTargetDropDown:HookScript("OnLeave", HideCategoryTargetTooltip)
local categoryTargetDropDownButton = _G["RandomDialogRPCategoryTargetDropDownButton"]
categoryTargetDropDownButton:HookScript("OnEnter", ShowCategoryTargetTooltip)
categoryTargetDropDownButton:HookScript("OnLeave", HideCategoryTargetTooltip)
local categoryTargetLabels = {
    all = "categoryTargetAll",
    friendly = "categoryTargetFriendly",
    enemy = "categoryTargetEnemy"
}

local function LoadCategoryDraft(isNew)
    categoryDraft = {
        isNew = isNew,
        category = RandomDialogRP.Manager.category,
        personality = currentPersonality,
        store = RandomDialogRP_CustomDB,
        targetType = isNew and "all" or RandomDialogRP.Data.GetCategoryTargetType(RandomDialogRP.Manager.category),
        icon = isNew and "Interface\\Icons\\INV_Misc_QuestionMark" or RandomDialogRP.Data.GetCategoryIcon(RandomDialogRP.Manager.category)
    }
    categoryNameBox:SetText(isNew and "" or RandomDialogRP.Data.GetCategoryLabel(RandomDialogRP.Manager.category))
    categoryIcon:SetTexture(categoryDraft.icon)
end

local function EnsureCategoryDraft()
    if not categoryDraft or categoryDraft.category ~= RandomDialogRP.Manager.category
        or categoryDraft.personality ~= currentPersonality or categoryDraft.store ~= RandomDialogRP_CustomDB then
        LoadCategoryDraft(false)
    end
end

local function RefreshCategoryTargetDropDown(dropDown, value)
    UIDropDownMenu_SetSelectedValue(dropDown, value)
    UIDropDownMenu_SetText(dropDown, L(categoryTargetLabels[value] or "categoryTargetInvalidValue"))
end

function CategoryTargetDropDown_OnClick(self)
    if not categoryTargetLabels[self.value] then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("categoryTargetInvalid"))
        return
    end
    EnsureCategoryDraft()
    categoryDraft.targetType = self.value
    RefreshCategoryTargetDropDown(categoryTargetDropDown, self.value)
end

local function InitializeCategoryTargetDropDown()
    local targetType = categoryDraft and categoryDraft.targetType or RandomDialogRP.Data.GetCategoryTargetType(RandomDialogRP.Manager.category)
    for _, value in ipairs({ "all", "friendly", "enemy" }) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = L(categoryTargetLabels[value])
        info.value = value
        info.func = CategoryTargetDropDown_OnClick
        info.checked = value == targetType
        UIDropDownMenu_AddButton(info)
    end
end
UIDropDownMenu_Initialize(categoryTargetDropDown, InitializeCategoryTargetDropDown)

RandomDialogRP_CategoryUI = {}

function RandomDialogRP_CategoryUI.IsNew()
    return categoryDraft and categoryDraft.isNew or false
end

function RandomDialogRP_CategoryUI.Refresh()
    EnsureCategoryDraft()
    RefreshCategoryTargetDropDown(categoryTargetDropDown, categoryDraft.targetType)
    saveCategoryBtn:SetText(categoryDraft.isNew and L("saveCategoryBtn") or L("updateBtn"))
end

local function CreateIconSelector()
    local selector = categoryIconBtn
    local popup = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    popup:SetSize(300, 235)
    popup:SetFrameStrata("TOOLTIP")
    popup:SetToplevel(true)
    popup:EnableMouse(true)
    popup:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    popup:SetBackdropColor(0, 0, 0, 0.75)
    popup:SetBackdropBorderColor(0.65, 0.65, 0.65, 1)
    popup:Hide()

    local scroll = CreateFrame("ScrollFrame", nil, popup, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", popup, "TOPLEFT", 5, -5)
    scroll:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -25, 5)
    local columns = 6
    local iconSize = 38
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(columns * iconSize, math.ceil(#iconOptions / columns) * iconSize)
    scroll:SetScrollChild(content)

    for index, texturePath in ipairs(iconOptions) do
        local iconButton = CreateFrame("Button", nil, content)
        iconButton:SetSize(34, 34)
        local column = (index - 1) % columns
        local row = math.floor((index - 1) / columns)
        iconButton:SetPoint("TOPLEFT", content, "TOPLEFT", column * iconSize, -row * iconSize)
        local texture = iconButton:CreateTexture(nil, "ARTWORK")
        texture:SetAllPoints()
        texture:SetTexture(texturePath)
        iconButton:SetScript("OnClick", function()
            EnsureCategoryDraft()
            categoryDraft.icon = texturePath
            categoryIcon:SetTexture(texturePath)
            popup:Hide()
        end)
    end

    selector:SetScript("OnClick", function()
        if popup:IsShown() then
            popup:Hide()
        else
            popup:ClearAllPoints()
            popup:SetPoint("TOPLEFT", selector, "BOTTOMLEFT", 0, -2)
            popup:SetFrameLevel(managerFrame:GetFrameLevel() + 10)
            popup:Show()
            popup:Raise()
        end
    end)
    selector:HookScript("OnHide", function()
        popup:Hide()
    end)
    managerFrame:HookScript("OnHide", function()
        popup:Hide()
    end)
end

CreateIconSelector()

local function GetEnteredCategoryName()
    local name = categoryNameBox:GetText() or ""
    return string.gsub(name, "^%s*(.-)%s*$", "%1")
end

local function CategoryNameExists(name, ignoredCategory)
    local normalizedName = string.lower(name)
    if normalizedName == "classphrases" or normalizedName == "classphrasedefaultsversion"
        or normalizedName == "categoryorder" then
        return true
    end
    for _, category in ipairs(RandomDialogRP.Data.GetCategories(selectedPhraseRace)) do
        if category ~= ignoredCategory and (string.lower(category) == normalizedName
            or string.lower(RandomDialogRP.Data.GetCategoryLabel(category, selectedPhraseRace)) == normalizedName) then
            return true
        end
    end
    return false
end

addCategoryBtn:SetScript("OnClick", function()
    LoadCategoryDraft(true)
    RefreshManagerUI()
    categoryNameBox:SetFocus()
end)

saveCategoryBtn:SetScript("OnClick", function()
    EnsureCategoryDraft()
    local name = GetEnteredCategoryName()
    if name == "" or CategoryNameExists(name, not categoryDraft.isNew and RandomDialogRP.Manager.category or nil) then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("categoryExists"))
        return
    end
    if not categoryTargetLabels[categoryDraft.targetType] then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("categoryTargetInvalid"))
        return
    end
    local personalityData = RandomDialogRP_CustomDB[currentPersonality]
    local isNew = categoryDraft.isNew
    if isNew then
        personalityData[name] = { races = {}, classes = {} }
        table.insert(personalityData.categoryOrder, name)
        RandomDialogRP_Wheel.AddNewCategory(name)
        RandomDialogRP.Manager.category = name
    else
        if name == RandomDialogRP.Data.GetCategoryLabel(RandomDialogRP.Manager.category)
            and categoryDraft.icon == RandomDialogRP.Data.GetCategoryIcon(RandomDialogRP.Manager.category)
            and categoryDraft.targetType == RandomDialogRP.Data.GetCategoryTargetType(RandomDialogRP.Manager.category) then
            return
        end
        RandomDialogRP.Data.GetPhraseCategoryData(currentPersonality, RandomDialogRP.Manager.category, nil, nil, true)
        if not RandomDialogRP.Data.IsBuiltinCategory(RandomDialogRP.Manager.category) and name ~= RandomDialogRP.Manager.category then
            local oldCategory = RandomDialogRP.Manager.category
            personalityData[name] = personalityData[oldCategory]
            personalityData[oldCategory] = nil
            for index, category in ipairs(personalityData.categoryOrder) do
                if category == oldCategory then personalityData.categoryOrder[index] = name; break end
            end
            RandomDialogRP_Wheel.RenameCategory(oldCategory, name)
            RandomDialogRP.Manager.category = name
        end
    end
    local category = personalityData[RandomDialogRP.Manager.category]
    category.label = name
    category.icon = categoryDraft.icon
    category.targetType = categoryDraft.targetType
    RandomDialogRP_Profiles.SaveActive()
    categoryDraft = nil
    categoryNameBox:ClearFocus()
    if selectedPhraseRace == currentRace then RefreshActionButtons() end
    RefreshManagerUI()
    print("|cFF00FF00[RandomDialogRP]|r " .. L(isNew and "categoryAdded" or "categoryUpdated"))
end)

cancelCategoryBtn:SetScript("OnClick", function()
    categoryDraft = nil
    categoryNameBox:ClearFocus()
    RefreshManagerUI()
end)

deleteCategoryBtn:SetScript("OnClick", function()
    if RandomDialogRP.Data.IsBuiltinCategory(RandomDialogRP.Manager.category) then
        print("|cFFFF0000[RandomDialogRP]|r " .. L("cannotDeleteCategory"))
        return
    end
    StaticPopup_Show("RANDOMDIALOGRP_DELETE_CATEGORY_CONFIRM", nil, nil, {
        race = selectedPhraseRace,
        category = RandomDialogRP.Manager.category
    })
end)

StaticPopupDialogs["RANDOMDIALOGRP_DELETE_CATEGORY_CONFIRM"] = {
    text = "",
    button1 = YES,
    button2 = NO,
    hideOnEscape = true,
    timeout = 0,
    whileDead = true,
    preferredIndex = 3,
    OnShow = function(dialog)
        dialog.Text:SetFormattedText(L("deleteCategoryConfirm"), dialog.data.category)
    end,
    OnAccept = function(_, data)
        local personalityData = RandomDialogRP_CustomDB[currentPersonality]
        if not personalityData or not personalityData[data.category] or RandomDialogRP.Data.IsBuiltinCategory(data.category) then
            return
        end

        personalityData[data.category] = nil
        RandomDialogRP_Wheel.DeleteCategory(data.category)
        for index, category in ipairs(personalityData.categoryOrder) do
            if category == data.category then
                table.remove(personalityData.categoryOrder, index)
                break
            end
        end

        RandomDialogRP.Manager.category = RandomDialogRP.Data.GetCategories()[1]
        RandomDialogRP.Manager.editingIndex = nil
        editBox:SetText("")
        if selectedPhraseRace == currentRace then RefreshActionButtons() end
        RefreshManagerUI()
        print("|cFF00FF00[RandomDialogRP]|r " .. L("categoryRemoved"))
    end
}
