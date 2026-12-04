local ADDON_NAME, ns = ...

local DEFAULTS = {
    enableGatheringTracking = false,
    reminderInterval = 120,
    enableSleepingBagReminder = false,
    sleepingBagSound = "mine:YAWN",
    sleepingBagWarnBeforeExpiry = 10,
    enableBuffFoodReminder = false,
    buffFoodSound = "mine:SIGH",
    enableMagicalAwarenessReminder = false,
    magicalAwarenessSound = "file:5259954",
    enableLegacyPointReminder = false,
    highlightQuestieTurnInIcons = false,
    highlightQuestieTurnInColor = ns.COLORS.MAP_COLORS[1].hex
}

ns.InitDB = function()
    DementiaDB = DementiaDB or {}

    for key, value in pairs(DEFAULTS) do
        if DementiaDB[key] == nil then
            DementiaDB[key] = value
        end
    end

    local function migrateSound(key, legacyRandom)
        local value = DementiaDB[key]
        if type(value) ~= "number" then return end

        if value == 1 then
            DementiaDB[key] = legacyRandom -- old RANDOM_ID; nil lets the default apply
        else
            DementiaDB[key] = "file:" .. value
        end
    end

    migrateSound("sleepingBagSound", "random:YAWN")
    migrateSound("buffFoodSound", "random:SIGH")
    migrateSound("magicalAwarenessSound", nil)
end

local previewHandle
local lastPreviewAt = 0

local function PreviewSound(choice)
    local now = GetTime()
    if now - lastPreviewAt < 0.1 then return end -- same frame = Defaults reset
    lastPreviewAt = now

    local fileID = ns.SOUNDS.Resolve(choice)
    if not fileID then return end

    if previewHandle then StopSound(previewHandle) end
    local _, handle = PlaySoundFile(fileID, "Master")
    previewHandle = handle
end

local function StopPreview()
    if previewHandle then
        StopSound(previewHandle)
        previewHandle = nil
    end
end

local function CreateSoundSelector(category, key, label, tooltip, parentInit, parentSetting)
    local id = "Dementia" .. key:gsub("^%l", string.upper)

    local soundSetting = Settings.RegisterAddOnSetting(category, id, key, DementiaDB, "string", label, DEFAULTS[key])

    local categorySetting = Settings.RegisterProxySetting(category, id .. "Category", "string", "Sound Type",
    ns.SOUNDS.CategoryOf(DEFAULTS[key]),
    function() return ns.SOUNDS.CategoryOf(soundSetting:GetValue()) end,
    function(newCategory)
        if newCategory ~= ns.SOUNDS.CategoryOf(soundSetting:GetValue()) then
            soundSetting:SetValue(ns.SOUNDS.DefaultChoice(newCategory))
        end
    end)

    local categoryInit = Settings.CreateDropdown(category, categorySetting, function()
        local container = Settings.CreateControlTextContainer()
        for _, entry in ipairs(ns.SOUNDS.CATEGORIES) do
            container:Add(entry.key, entry.label)
        end
        return container:GetData()
    end, "The kind of sound this reminder plays. Voice types can match your character automatically. Changing the type also changes the sound below.")

    local soundInit = Settings.CreateDropdown(category, soundSetting, function()
        local categoryKey = categorySetting:GetValue() or ns.SOUNDS.CategoryOf(DEFAULTS[key])
        local categoryObj = ns.SOUNDS.CategoryByKey(categoryKey)
        local container = Settings.CreateControlTextContainer()

        if categoryObj.hasRaces then
            container:Add("mine:" .. categoryKey, "My character")
        end

        container:Add("random:" .. categoryKey, "Random")

        for _, sound in ipairs(ns.SOUNDS[categoryKey]) do
            container:Add("file:" .. sound.id, sound.name)
        end
        return container:GetData()
    end, tooltip)

    soundSetting:SetValueChangedCallback(function(_, value)
        PreviewSound(value)
    end)

    if parentInit and parentSetting then
        categoryInit:SetParentInitializer(parentInit, function()
            return parentSetting:GetValue()
        end)

        soundInit:SetParentInitializer(parentInit, function()
            return parentSetting:GetValue()
        end)

        parentSetting:SetValueChangedCallback(function(_, enabled)
            if enabled then PreviewSound(soundSetting:GetValue()) end
        end)
    end
end

ns.InitOptions = function()
    local category, layout = Settings.RegisterVerticalLayoutCategory(ADDON_NAME)

    if SettingsPanel.SetCurrentCategorySettingsToDefaults then
        hooksecurefunc(SettingsPanel, "SetCurrentCategorySettingsToDefaults", StopPreview)
    end
    if SettingsPanel.SetAllSettingsToDefaults then
        hooksecurefunc(SettingsPanel, "SetAllSettingsToDefaults", StopPreview)
    end

    do
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Gathering"))

        local name = "Restore Gathering Tracking"
        local variable = "DementiaEnableGatheringTracking"
        local variableKey = "enableGatheringTracking"
        local variableTbl = DementiaDB

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(DEFAULTS.enableGatheringTracking), name, DEFAULTS.enableGatheringTracking)

        setting:SetValueChangedCallback(function(_, value)
            if value then
                ns.RestoreGatheringTracking()
            end
        end)

        local tooltip = "Enables Tracking of Minerals or Herbs after the Character is revived"
        Settings.CreateCheckbox(category, setting, tooltip)
    end

    do
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Reminders"))
        local name = "Reminder Interval"
        local variable = "DementiaReminderInterval"
        local variableKey = "reminderInterval"
        local variableTbl = DementiaDB
        local minValue = 30
        local maxValue = 600
        local step = 10

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(DEFAULTS.reminderInterval), name, DEFAULTS.reminderInterval)

        local tooltip = "The duration in seconds between the reminders"
        local options = Settings.CreateSliderOptions(minValue, maxValue, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
        Settings.CreateSlider(category, setting, options, tooltip)
    end

    do
        local name = "Sleeping Bag Reminder"
        local variable = "DementiaEnableSleepingBagReminder"
        local variableKey = "enableSleepingBagReminder"
        local variableTbl = DementiaDB

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(DEFAULTS.enableSleepingBagReminder), name, DEFAULTS.enableSleepingBagReminder)

        local tooltip = "Plays a reminding sound when the character is missing the buff"
        local init = Settings.CreateCheckbox(category, setting, tooltip)

        CreateSoundSelector(
        category,
        "sleepingBagSound",
        "Sleeping Bag Sound",
        "The yawn that plays when you're missing Well Rested. Random picks a different one each time.",
        init,
        setting
        )

        local minValue = 2
        local maxValue = 30
        local step = 1

        local tooltip = "The duration in minutes before the reminder starts"
        local options = Settings.CreateSliderOptions(minValue, maxValue, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)

        local warnSetting = Settings.RegisterAddOnSetting(category, "DementiaSleepingBagWarnBeforeExpiry",
        "sleepingBagWarnBeforeExpiry", DementiaDB, "number", "Warn Before Expiration (min)", DEFAULTS.sleepingBagWarnBeforeExpiry)
        local warnInit = Settings.CreateSlider(category, warnSetting, options, tooltip)

        warnInit:SetParentInitializer(init, function()
            return setting:GetValue()
        end)
    end

    do
        local name = "Buff Food Reminder"
        local variable = "DementiaEnableBuffFoodReminder"
        local variableKey = "enableBuffFoodReminder"
        local variableTbl = DementiaDB
        local defaultValue = false

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)

        local tooltip = "Plays a reminding sound when the character is missing the buff"
        local init = Settings.CreateCheckbox(category, setting, tooltip)

        CreateSoundSelector(
        category,
        "buffFoodSound",
        "Buff Food Sound",
        "The sigh that plays when you're missing Well Fed. Random picks a different one each time.",
        init,
        setting
        )
    end

    do
        local name = "Magical Awareness Reminder"
        local variable = "DementiaEnableMagicalAwarenessReminder"
        local variableKey = "enableMagicalAwarenessReminder"
        local variableTbl = DementiaDB
        local defaultValue = false

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)

        local tooltip = "Plays a reminding sound when the character is missing the buff"
        local init = Settings.CreateCheckbox(category, setting, tooltip)

        CreateSoundSelector(
        category,
        "magicalAwarenessSound",
        "Magical Awareness Sound",
        "The sound that plays when you're missing Magical Awareness.",
        init,
        setting
        )
    end

    do
        local name = "Unspent Legacy Point Reminder"
        local variable = "DementiaEnableLegacyPointReminder"
        local variableKey = "enableLegacyPointReminder"
        local variableTbl = DementiaDB
        local defaultValue = false

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)

        local tooltip = "Shows a tooltip reminder when you have unspent Legacy Points after logging in or gaining one."
        Settings.CreateCheckbox(category, setting, tooltip)
    end

    do
        local QuestieQuest = QuestieLoader and QuestieLoader:ImportModule("QuestieQuest")

        local categoryName = QuestieQuest and "Questie" or "Questie (not loaded)"
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(categoryName))

        local name = "Highlight Turn-in Icons"
        local variable = "DementiaHighlightQuestieTurnInIcons"
        local variableKey = "highlightQuestieTurnInIcons"
        local variableTbl = DementiaDB
        local defaultValue = false

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)

        setting:SetValueChangedCallback(function()
            if QuestieQuest then QuestieQuest:SmoothReset() end
        end)

        local tooltip = "Makes Questie's turn-in icons on the world map larger and green, so finished quests stand out. Requires Questie."
        local init = Settings.CreateCheckbox(category, setting, tooltip)

        local colorSetting = Settings.RegisterAddOnSetting(category, "DementiaHighlightQuestieTurnInIconColor",
        "highlightQuestieTurnInColor", DementiaDB, type(ns.COLORS.MAP_COLORS[1].hex), "Icon Color", ns.COLORS.MAP_COLORS[1].hex)
        local colorInit = Settings.CreateDropdown(category, colorSetting, function()
            return ns.COLORS.GetOptions(ns.COLORS.MAP_COLORS)
        end, "The color of the turn-in icons.")

        init:AddModifyPredicate(function()
            return QuestieQuest ~= nil
        end)

        colorSetting:SetValueChangedCallback(function()
            if QuestieQuest then QuestieQuest:SmoothReset() end
        end)

        colorInit:SetParentInitializer(init, function()
            if not QuestieQuest then return false end
            return setting:GetValue()
        end)
    end

    Settings.RegisterAddOnCategory(category)
end
