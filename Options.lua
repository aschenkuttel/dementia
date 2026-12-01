local _, ns = ...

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
    highlightQuestieTurnInIcons = false,
    highlightQuestieTurnInColor = ns.COLORS.MAP_COLORS[1].hex
}

ns.initDB = function()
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

ns.initOptions = function()
    local category, layout = Settings.RegisterVerticalLayoutCategory(ADDON_NAME)

    do
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Gathering"))

        local name = "Restore Gathering Tracking"
        local variable = "DementiaEnableGatheringTracking"
        local variableKey = "enableGatheringTracking"
        local variableTbl = DementiaDB

        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(DEFAULTS.enableGatheringTracking), name, DEFAULTS.enableGatheringTracking)

        setting:SetValueChangedCallback(function(_, value)
            if value then
                ns.restoreGatheringTracking()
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

        local soundSetting = Settings.RegisterAddOnSetting(category, "DementiaSleepingBagSound",
        "sleepingBagSound", DementiaDB, "number", "Sleeping Bag Sound", DEFAULTS.sleepingBagSound)
        local soundInit = Settings.CreateDropdown(category, soundSetting, function()
            return SOUNDS.GetOptions(SOUNDS.YAWN)
        end, "The yawn that plays when you're missing Well Rested. Random picks a different one each time.")

        soundSetting:SetValueChangedCallback(function(_, value)
            local fileID = ns.SOUNDS.Resolve(value)
            PlaySoundFile(fileID, "Master")
        end)

        soundInit:SetParentInitializer(init, function()
            return setting:GetValue()
        end)

        local minValue = 2
        local maxValue = 30
        local step = 1

        local tooltip = "The duration in minutes before the reminder starts"
        local options = Settings.CreateSliderOptions(minValue, maxValue, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)

        local warnSetting = Settings.RegisterAddOnSetting(category, "DementiaSleepingBagWarnBeforeExpiry",
        "sleepingBagWarnBeforeExpiry", DementiaDB, "number", "Warn Before Expiry (min)", DEFAULTS.sleepingBagWarnBeforeExpiry)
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

        local soundSetting = Settings.RegisterAddOnSetting(category, "DementiaBuffFoodSound",
        "buffFoodSound", DementiaDB, "number", "Buff Food Sound", SOUNDS.RANDOM_ID)
        local soundInit = Settings.CreateDropdown(category, soundSetting, function()
            return SOUNDS.GetOptions(SOUNDS.SIGH)
        end, "The sigh that plays when you're missing Well Fed. Random picks a different one each time.")

        soundSetting:SetValueChangedCallback(function(_, value)
            local fileID = SOUNDS.Resolve(SOUNDS.SIGH, value)
            PlaySoundFile(fileID, "Master")
        end)

        soundInit:SetParentInitializer(init, function()
            return setting:GetValue()
        end)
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

        local soundSetting = Settings.RegisterAddOnSetting(category, "DementiaMagicalAwarenessSound",
        "magicalAwarenessSound", DementiaDB, "number", "Magical Awareness Sound", SOUNDS.RANDOM_ID)
        local soundInit = Settings.CreateDropdown(category, soundSetting, function()
            return SOUNDS.GetOptions(SOUNDS.SIGH)
        end, "The sound that plays when you're missing Magical Awareness.")

        soundSetting:SetValueChangedCallback(function(_, value)
            local fileID = SOUNDS.Resolve(SOUNDS.SIGH, value)
            PlaySoundFile(fileID, "Master")
        end)

        soundInit:SetParentInitializer(init, function()
            return setting:GetValue()
        end)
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
        "highlightQuestieTurnInColor", DementiaDB, type(COLORS.MAP_COLORS[1].hex), "Icon Color", COLORS.MAP_COLORS[1].hex)
        local colorInit = Settings.CreateDropdown(category, colorSetting, function()
            return COLORS.GetOptions(COLORS.MAP_COLORS)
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

local function CreateSoundSelector(category, key, label, tooltip, parentInit, parentSetting)
    local id = "Dementia" .. key:gsub("^%l", string.upper)

    local soundSetting = Settings.RegisterAddOnSetting(category, id, key, DementiaDB, "string", label, DEFAULTS[key])
    local soundInit = Settings.CreateDropdown(category, soundSetting, function()
        return ns.SOUNDS.GetOptions(SOUNDS.SIGH)
    end, "The sigh that plays when you're missing Well Fed. Random picks a different one each time.")

    local categorySetting = Settings.RegisterProxySetting(category, id .. "Category", "string", "Sound Type",
        ns.SOUNDS.CategoryOf(DEFAULTS[key]),
        function() return ns.SOUNDS.CategoryOf(soundSetting:GetValue()) end,
        function(newCategory)
            if newCategory ~= ns.SOUNDS.CategoryOf(soundSetting:GetValue()) then
                soundSetting:SetValue(ns.SOUNDS.DefaultChoice(newCategory))
            end
        end)







    soundSetting:SetValueChangedCallback(function(_, value)
        local fileID = SOUNDS.Resolve(SOUNDS.SIGH, value)
        PlaySoundFile(fileID, "Master")
    end)

    if parentInit and parentSetting then
        soundInit:SetParentInitializer(parentInit, function()
            return parentSetting:GetValue()
        end)
    end

end
