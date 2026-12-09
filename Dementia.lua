local ADDON_NAME, ns = ...
local SOUNDS = ns.SOUNDS
local COLORS = ns.COLORS
local GAME = ns.GAME

local state = {
    soundBusyUntil = 0,
    legacyTip = nil,
    pendingLegacyTip = false,
    lastBlockedAt = GetTime(), -- grace period after start as well
    loopErrorReported = false
}

local function isRestricted()
    for _, restrictionType in pairs(Enum.AddOnRestrictionType) do
        if C_RestrictedActions.IsAddOnRestrictionActive(restrictionType) then
            return true
        end
    end
    return false
end

local function PlayCue(sound, msg, length)
    local now = GetTime()
    if now < state.soundBusyUntil then
        return false -- next tick retries, since the timestamp wasn't updated
    end
    state.soundBusyUntil = now + length + 3

    RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo.RAID_WARNING, 5)

    PlaySoundFile(sound, "Master")
    return true
end

local sleepingBagReminder = {
    pendingTicks = 0,
    lastAt = 0,
    isNeeded = function()
        -- we currently don't remind in instances
        if IsInInstance() then
            return false
        end

        local wellRestedAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.WELL_RESTED)
        local hasMaxStacks = wellRestedAura and wellRestedAura.applications >= GAME.WELL_RESTED_MAX_STACKS
        local isExpiringSoon = wellRestedAura
        and wellRestedAura.expirationTime > 0
        and (wellRestedAura.expirationTime - GetTime()) < (DementiaDB.sleepingBagWarnBeforeExpiry * 60)
        local sleepingAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.RESTING)

        local needsBuff = not hasMaxStacks or isExpiringSoon -- missing, under 3 stacks, or running out

        return DementiaDB.enableSleepingBagReminder -- setting on
        and not IsInInstance()
        and needsBuff
        and not sleepingAura -- not laying in the sleeping bag
        and not IsResting() -- not in a city or inn
        , isExpiringSoon and hasMaxStacks
    end,
    play = function(isExpiringSoon)
        local fileID = SOUNDS.Resolve(DementiaDB.sleepingBagSound)
        local msg = isExpiringSoon and "you're getting tired..." or "you're tired..."
        return PlayCue(fileID, msg, 2)
    end,
}

local WELL_FED_NAME = C_Spell.GetSpellName(GAME.SPELL_IDS.WELL_FED_REFERENCE)
local EATING_NAME = C_Spell.GetSpellName(GAME.SPELL_IDS.EATING_REFERENCE)

local buffFoodReminder = {
    pendingTicks = 0,
    lastAt = 0,
    isNeeded = function()
        local wellFedAura = C_UnitAuras.GetAuraDataBySpellName("player", WELL_FED_NAME, "HELPFUL")
        local eatingAura = C_UnitAuras.GetAuraDataBySpellName("player", EATING_NAME, "HELPFUL")

        return DementiaDB.enableBuffFoodReminder -- setting on
        and not wellFedAura -- buff missing
        and not eatingAura -- bro is eating
        and not IsResting() -- not in a city or inn
    end,
    play = function()
        local fileID = SOUNDS.Resolve(DementiaDB.buffFoodSound)
        return PlayCue(fileID, "you're hungry...", 3)
    end
}

local magicalAwarenessReminder = {
    pendingTicks = 0,
    lastAt = 0,

    isNeeded = function()
        local magicalAwarenessAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.MAGICAL_AWARENESS)

        return DementiaDB.enableMagicalAwarenessReminder -- setting on
        and not magicalAwarenessAura -- buff missing
        and not IsResting() -- not in a city or inn
    end,
    play = function()
        local fileID = SOUNDS.Resolve(DementiaDB.magicalAwarenessSound)
        return PlayCue(fileID, "you're missing Magical Awareness...", 3)
    end
}


local REMINDERS = { sleepingBagReminder, buffFoodReminder, magicalAwarenessReminder }

local function restoreGatheringTracking()
    local numTrackingTypes = C_Minimap.GetNumTrackingTypes()

    for i = 1, numTrackingTypes do
        local info = C_Minimap.GetTrackingInfo(i)

        if (info.spellID == GAME.SPELL_IDS.FIND_MINERALS or info.spellID == GAME.SPELL_IDS.FIND_HERBS) and not info.active then
            C_Minimap.SetTracking(i, true)
        end
    end
end

local function GetUnspentLegacyPoints()
    local treeID = GAME.LEGACY_TREE_ID
    local configID = C_Traits.GetConfigIDByTreeID(treeID)
    if not configID then return nil end
    local info = C_Traits.GetTreeCurrencyInfo(configID, treeID, true)
    return info and info[1] and info[1].quantity
end

local function hideLegacyNotification()
    if state.legacyTip then
        state.legacyTip:Hide()
    end
end

local function displayLegacyNotificationIfUnspent()
    hideLegacyNotification()

    local unspent = GetUnspentLegacyPoints()
    if not unspent or unspent <= 0 then return end

    local message = "You have " .. unspent .. " unspent Legacy point" .. (unspent > 1 and "s" or "") .. "."

    -- own frame from Blizzard's template; HelpTip:Show() would taint HelpTip's shared pool
    if not state.legacyTip then
        state.legacyTip = CreateFrame("Frame", nil, UIParent, "HelpTipTemplate")
        state.legacyTip.Close = state.legacyTip.Hide -- Close() would release the frame into that pool
    end

    state.legacyTip:Init(UIParent, { text = message, buttonStyle = HelpTip.ButtonStyle.Close, targetPoint = HelpTip.Point.TopEdgeCenter }, LegacyMicroButton)
    state.legacyTip:Show()
end

local function HookLegacyFrame()
    if not LegacySystemFrame then return false end
    LegacySystemFrame:HookScript("OnShow", function() hideLegacyNotification() end)
    return true
end

if not HookLegacyFrame() then
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self)
        if HookLegacyFrame() then self:UnregisterAllEvents() end
    end)
end

local function MapScale(frame)
    local d = frame.data
    if not d then return end

    if d.Type == "available" then return 1 end

    if d.Type == "complete" then return 1.75 end -- all turn-ins
end

local function MapColor(frame)
    local d = frame.data
    if not d then return end

    if d.Type ~= "complete" then return end
    return CreateColorFromHexString(DementiaDB.highlightQuestieTurnInColor)
end

local function Wrap(frame)
    if frame.__dementiaWrapped then return end
    frame.__dementiaWrapped = true
    local orig = frame.SetSize
    local origColor = frame.texture.SetVertexColor

    frame.SetSize = function(self, w, h)
        local m = DementiaDB.highlightQuestieTurnInIcons and not self.miniMapIcon and MapScale(self)
        if m then w, h = w * m, h * m end
        return orig(self, w, h)
    end

    frame.texture.SetVertexColor = function(self, r, g, b, a)
        local m = DementiaDB.highlightQuestieTurnInIcons and not frame.miniMapIcon and MapColor(frame)
        if m then
            if DementiaDB.highlightQuestieTurnInColor ~= COLORS.MAP_COLORS[1].hex then
                self:SetDesaturated(false)
            end

            local r, g, b = m:GetRGB()
            return origColor(self, r, g, b, a)
        end
        return origColor(self, r, g, b, a)
    end
end

local main = CreateFrame("Frame")

main:RegisterEvent("ADDON_LOADED")

main:SetScript("OnEvent", function(_, _, addonName)
    if addonName ~= ADDON_NAME then
        return
    end

    ns.InitDB()
    ns.InitOptions()

    -- features
    do
        local frame = CreateFrame("Frame")

        frame:RegisterEvent("PLAYER_ALIVE")
        frame:RegisterEvent("PLAYER_UNGHOST")
        frame:RegisterEvent("PLAYER_LOGIN")

        frame:SetScript("OnEvent", function(_, event)
            if DementiaDB.enableGatheringTracking then
                restoreGatheringTracking()
            end

            if event == "PLAYER_LOGIN" and DementiaDB.enableLegacyPointReminder then
                displayLegacyNotificationIfUnspent()
            end
        end)
    end

    do
        local frame = CreateFrame("Frame")

        frame:RegisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
        frame:RegisterEvent("PLAYER_REGEN_ENABLED")

        frame:SetScript("OnEvent", function(_, event, factionID)
            if not DementiaDB.enableLegacyPointReminder or factionID ~= GAME.LEGACY_FACTION_ID then
                return
            end

            if event == "MAJOR_FACTION_RENOWN_LEVEL_CHANGED" then
                if InCombatLockdown() then
                    state.pendingLegacyTip = true
                    return
                end

                displayLegacyNotificationIfUnspent()
            elseif event == "PLAYER_REGEN_ENABLED" and state.pendingLegacyTip then
                state.pendingLegacyTip = false
                displayLegacyNotificationIfUnspent()
            end
        end)
    end

    local BASE_LOOP_INTERVAL = 2
    local DEBOUNCE_TICKS = 2
    local GRACE_PERIOD = 15

    local function baseLoop()
        if C_Secrets.ShouldAurasBeSecret() or InCombatLockdown() or UnitIsDeadOrGhost("player") then
            state.lastBlockedAt = GetTime()
            for _, reminder in ipairs(REMINDERS) do
                reminder.pendingTicks = 0
            end
            return
        end

        local afk = UnitIsAFK("player")
        if UnitOnTaxi("player") or issecretvalue(afk) or afk then
            return
        end

        if (GetTime() - state.lastBlockedAt) < GRACE_PERIOD then
            return
        end

        local playedThisTick = false

        for _, reminder in ipairs(REMINDERS) do
            local isNeeded, reason = reminder.isNeeded()

            if not isNeeded then
                reminder.pendingTicks = 0
            else
                reminder.pendingTicks = reminder.pendingTicks + 1

                local isDebounced = reminder.pendingTicks >= DEBOUNCE_TICKS
                local isIntervalOver = GetTime() - reminder.lastAt >= DementiaDB.reminderInterval

                if isDebounced and isIntervalOver and not playedThisTick then
                    local hasPlayed = reminder.play(reason)
                    if hasPlayed then
                        reminder.lastAt = GetTime()
                        playedThisTick = true
                    end
                end
            end
        end
    end

    C_Timer.NewTicker(BASE_LOOP_INTERVAL, function()
        local ok, err = pcall(baseLoop)

        if not ok and not state.loopErrorReported then
            state.loopErrorReported = true
            print("Dementia: An error occurred in the reminder loop. Please report this to the addon author. Error: " .. err)
        end
    end)

    if QuestieLoader then
        local FramePool = QuestieLoader:ImportModule("QuestieFramePool")

        local getFrame = FramePool.GetFrame
        FramePool.GetFrame = function(...)
            local f = getFrame(...)
            Wrap(f)
            return f
        end
    end
end)

-- defined for setting callbacks in Options.lua
ns.RestoreGatheringTracking = restoreGatheringTracking

ns.ResetLegacyReminder = function()
    hideLegacyNotification()
    state.pendingLegacyTip = false
end