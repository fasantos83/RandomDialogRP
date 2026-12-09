-- Phrase data, access, and migration.
RandomDialogRP.Data = {}

RandomDialogRP.Data.raceOrder = {
    "Human", "Dwarf", "NightElf", "Gnome",
    "Orc", "Troll", "Tauren", "Undead",
    "Skyborne"
}

local builtinCategories = {
    "greetings", "thanks", "battle", "farewell", "warning", "question",
    "agreement", "disagreement", "celebration", "encouragement", "joke"
}

local function MigrateLegacyCustomDB()
    local personalityData = RandomDialogRP_CustomDB[currentPersonality]
    if type(personalityData) ~= "table" then
        personalityData = { categoryOrder = {} }
    end
    personalityData.categoryOrder = personalityData.categoryOrder or {}
    local foundLegacyData = false
    local function getCategoryData(category)
        local categoryData = personalityData[category]
        if not categoryData then
            categoryData = { races = {}, classes = {} }
            personalityData[category] = categoryData
        else
            categoryData.races = categoryData.races or {}
            categoryData.classes = categoryData.classes or {}
        end
        return categoryData
    end
    local function addCategory(category)
        local found = false
        for _, savedCategory in ipairs(personalityData.categoryOrder) do
            if savedCategory == category then
                found = true
                break
            end
        end
        if not found then table.insert(personalityData.categoryOrder, category) end
        getCategoryData(category)
    end
    local function isLegacyRaceData(raceData)
        if type(raceData) ~= "table" then return false end
        if type(raceData.classPhrases) == "table" then return true end
        for category, categoryData in pairs(raceData) do
            if category ~= "categoryOrder"
                and type(categoryData) == "table" and type(categoryData.phrases) == "table" then
                return true
            end
        end
        return false
    end

    for _, raceName in ipairs(RandomDialogRP.Data.raceOrder) do
        local raceData = RandomDialogRP_CustomDB[raceName]
        if isLegacyRaceData(raceData) then
            foundLegacyData = true
            for _, category in ipairs(raceData.categoryOrder or {}) do
                if type(raceData[category]) == "table" then
                    addCategory(category)
                end
            end
            for category, categoryData in pairs(raceData) do
                if category ~= "categoryOrder" and category ~= "classPhrases"
                    and type(categoryData) == "table" and type(categoryData.phrases) == "table" then
                    addCategory(category)
                    local node = getCategoryData(category)
                    node.icon = node.icon or categoryData.icon
                    node.label = node.label or categoryData.label
                    node.races[raceName] = node.races[raceName] or categoryData
                end
            end

            for classToken, categories in pairs(raceData.classPhrases or {}) do
                for category, classData in pairs(categories) do
                    if type(classData) == "table" and type(classData.phrases) == "table" then
                        addCategory(category)
                        local classNode = getCategoryData(category).classes[classToken]
                        if not classNode then
                            classNode = { phrases = {} }
                            getCategoryData(category).classes[classToken] = classNode
                        end
                        for _, phrase in ipairs(classData.phrases) do
                            local phraseText = type(phrase) == "table" and phrase.text or phrase
                            local exists = false
                            for _, savedPhrase in ipairs(classNode.phrases) do
                                local savedText = type(savedPhrase) == "table" and savedPhrase.text or savedPhrase
                                if savedText == phraseText then
                                    exists = true
                                    break
                                end
                            end
                            if not exists then table.insert(classNode.phrases, phrase) end
                        end
                    end
                end
            end
        end
    end

    if foundLegacyData then
        RandomDialogRP_CustomDB[currentPersonality] = personalityData
        for _, raceName in ipairs(RandomDialogRP.Data.raceOrder) do
            if isLegacyRaceData(RandomDialogRP_CustomDB[raceName]) then
                RandomDialogRP_CustomDB[raceName] = nil
            end
        end
    end
end

-- Inicialização do Banco de Dados com suporte a Personalidades e Categorias completas
function RandomDialogRP.Data.InitCustomDB(onCategoryAdded)
    assert(type(onCategoryAdded) == "function", "A category callback is required")
    RandomDialogRP_CustomDB = RandomDialogRP_CustomDB or {}

    currentPersonality = RandomDialogRPDB.activePersonality or "Default"
    MigrateLegacyCustomDB()
    RandomDialogRP_CustomDB[currentPersonality] = RandomDialogRP_CustomDB[currentPersonality] or {}
    local personalityData = RandomDialogRP_CustomDB[currentPersonality]

    personalityData.categoryOrder = personalityData.categoryOrder or {}

    for _, category in ipairs(builtinCategories) do
        local found = false
        for _, savedCategory in ipairs(personalityData.categoryOrder) do
            if savedCategory == category then found = true; break end
        end
        if not found then
            table.insert(personalityData.categoryOrder, category)
            onCategoryAdded(category)
        end
    end

    local defaultSource = RandomDialogRP_Defaults.Default
    for catName, catData in pairs(defaultSource) do
        personalityData[catName] = personalityData[catName] or {
            icon = catData.icon or RandomDialogRP_Icons[catName],
            races = {},
            classes = {}
        }
        local catNode = personalityData[catName]
        catNode.races = catNode.races or {}
        catNode.classes = catNode.classes or {}

        -- Sincronizar Raças padrão
        if catData.races then
            for raceName, raceInfo in pairs(catData.races) do
                catNode.races[raceName] = catNode.races[raceName] or { phrases = {}, emote = raceInfo.emote }
                local targetPhrases = catNode.races[raceName].phrases

                if #targetPhrases == 0 then
                    for _, p in ipairs(raceInfo.phrases) do table.insert(targetPhrases, p) end
                else
                    for _, defaultPhrase in ipairs(raceInfo.phrases) do
                        local exists = false
                        for _, savedPhrase in ipairs(targetPhrases) do
                            local sText = type(savedPhrase) == "table" and savedPhrase.text or savedPhrase
                            if sText == defaultPhrase then exists = true; break end
                        end
                        if not exists then table.insert(targetPhrases, defaultPhrase) end
                    end
                end
            end
        end

        -- Sincronizar Classes padrão
        if catData.classes then
            for classToken, classInfo in pairs(catData.classes) do
                catNode.classes[classToken] = catNode.classes[classToken] or { phrases = {} }
                local targetPhrases = catNode.classes[classToken].phrases

                if #targetPhrases == 0 then
                    for _, p in ipairs(classInfo.phrases) do table.insert(targetPhrases, p) end
                else
                    for _, defaultPhrase in ipairs(classInfo.phrases) do
                        local exists = false
                        for _, savedPhrase in ipairs(targetPhrases) do
                            local sText = type(savedPhrase) == "table" and savedPhrase.text or savedPhrase
                            if sText == defaultPhrase then exists = true; break end
                        end
                        if not exists then table.insert(targetPhrases, defaultPhrase) end
                    end
                end
            end
        end
    end
end

function RandomDialogRP.Data.GetCategories()
    local pData = RandomDialogRP_CustomDB[currentPersonality] or {}
    return pData.categoryOrder or builtinCategories
end

function RandomDialogRP.Data.GetPhraseCategoryData(personality, category, classToken, raceName, create)
    local pData = RandomDialogRP_CustomDB[personality]
    if not pData then
        if not create then return nil end
        RandomDialogRP_CustomDB[personality] = {}
        pData = RandomDialogRP_CustomDB[personality]
    end

    local catNode = pData[category]
    if not catNode and create then
        catNode = { icon = RandomDialogRP_Icons[category], races = {}, classes = {} }
        pData[category] = catNode
    end
    if not catNode then return nil end

    if classToken and classToken ~= "NONE" then
        catNode.classes = catNode.classes or {}
        catNode.classes[classToken] = catNode.classes[classToken] or { phrases = {} }
        return catNode.classes[classToken]
    end

    if raceName then
        catNode.races = catNode.races or {}
        catNode.races[raceName] = catNode.races[raceName] or { phrases = {}, emote = "WAVE" }
        return catNode.races[raceName]
    end

    return catNode
end

function RandomDialogRP.Data.IsBuiltinCategory(category)
    for _, builtin in ipairs(builtinCategories) do
        if category == builtin then return true end
    end
    return false
end

function RandomDialogRP.Data.GetCategoryLabel(category)
    local pData = RandomDialogRP_CustomDB[currentPersonality]
    local catNode = pData and pData[category]
    return (catNode and catNode.label) or L(category)
end

function RandomDialogRP.Data.GetCategoryIcon(category)
    local pData = RandomDialogRP_CustomDB[currentPersonality]
    local catNode = pData and pData[category]
    return (catNode and catNode.icon) or RandomDialogRP_Icons[category] or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function RandomDialogRP.Data.GetCategoryTargetType(category)
    local pData = RandomDialogRP_CustomDB[currentPersonality]
    local catNode = pData and pData[category]
    if not catNode or catNode.targetType == nil then return "all" end
    return catNode.targetType
end

function RandomDialogRP.Data.GetPhraseText(phrase)
    return type(phrase) == "table" and phrase.text or phrase
end

function RandomDialogRP.Data.GetPhraseEmote(phrase, categoryData)
    if type(phrase) == "table" and phrase.emote ~= nil then
        return RandomDialogRP.Emotes.ResolveEmote(phrase.emote)
    end
    return categoryData and RandomDialogRP.Emotes.ResolveEmote(categoryData.emote)
end

function RandomDialogRP.Data.SetPhraseEmote(categoryData, index, emote)
    local phrase = categoryData.phrases[index]
    if type(phrase) == "table" then
        phrase.emote = emote
    else
        categoryData.phrases[index] = { text = phrase, emote = emote }
    end
end

function RandomDialogRP.Data.GetActionPhraseData(category)
    local categoryData = RandomDialogRP.Data.GetPhraseCategoryData(currentPersonality, category, nil, nil, false)
    local classData = categoryData and categoryData.classes and currentClass
        and currentClass ~= "NONE" and categoryData.classes[currentClass]
    local raceData = categoryData and categoryData.races and categoryData.races[currentRace]
    return classData, raceData
end
