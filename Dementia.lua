local ADDON_NAME, ns = ...
local SOUNDS = ns.SOUNDS
local COLORS = ns.COLORS
local GAME = ns.GAME

local function isRestricted()
    for _, restrictionType in pairs(Enum.AddOnRestrictionType) do
        if C_RestrictedActions.IsAddOnRestrictionActive(restrictionType) then
            return true
        end
    end
    return false
end

local busyUntil = 0

local function PlayCue(sound, msg, length)
    local now = GetTime()
    if now < busyUntil then
        return false -- next tick retries, since the timestamp wasn't updated
    end
    busyUntil = now + length + 3

    RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo.RAID_WARNING, 5)

    PlaySoundFile(sound, "Master")
    return true
end

local sleepingBagReminder = {
    pendingTicks = 0,
    lastAt = 0,
    isNeeded = function()
        local wellRestedAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.WELL_RESTED)
        local hasMaxStacks = wellRestedAura and wellRestedAura.applications >= GAME.WELL_RESTED_MAX_STACKS
        local isExpiringSoon = wellRestedAura
                and wellRestedAura.expirationTime > 0
                and (wellRestedAura.expirationTime - GetTime()) < (DementiaDB.sleepingBagWarnBeforeExpiry * 60)
        local sleepingAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.RESTING)

        local needsBuff = not hasMaxStacks or isExpiringSoon -- missing, under 3 stacks, or running out

        return DementiaDB.enableSleepingBagReminder -- setting on
                and needsBuff
                and not sleepingAura                    -- not laying in the sleeping bag
                and not IsResting()                     -- not in a city or inn
        , isExpiringSoon and hasMaxStacks
    end,
    play = function(isExpiringSoon)
        local fileID = SOUNDS.Resolve(SOUNDS.YAWN, DementiaDB.sleepingBagSound)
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

        return DementiaDB.enableBuffFoodReminder                    -- setting on
                and not wellFedAura                                 -- buff missing
                and not eatingAura                                  -- bro is eating
                and not IsResting()                                 -- not in a city or inn
    end,
    play = function()
        local fileID = SOUNDS.Resolve(SOUNDS.SIGH, DementiaDB.buffFoodSound)
        return PlayCue(fileID, "you're hungry...", 3)
    end
}

local magicalAwarenessReminder = {
    pendingTicks = 0,
    lastAt = 0,
    isNeeded = function()
        local magicalAwarenessAura = C_UnitAuras.GetPlayerAuraBySpellID(GAME.SPELL_IDS.MAGICAL_AWARENESS)

        return DementiaDB.enableMagicalAwarenessReminder -- setting on
                and not magicalAwarenessAura             -- buff missing
                and not IsResting()                      -- not in a city or inn
    end,
    play = function()
        local fileID = SOUNDS.Resolve(SOUNDS.SIGH, DementiaDB.buffFoodSound)
        return PlayCue(fileID, "you're missing Magical Awareness...", 3)
    end
}

local REMINDERS = { sleepingBagReminder, buffFoodReminder, magicalAwarenessReminder }

local function restoreGatheringTracking()
    local numTrackingTypes = C_Minimap.GetNumTrackingTypes()

    for i = 1, numTrackingTypes do
        local info = C_Minimap.GetTrackingInfo(i)

        if (info.spellID == GAME.SPELL_IDS.FIND_MINING or info.spellID == GAME.SPELL_IDS.FIND_HERBS) and not info.active then
            C_Minimap.SetTracking(i, true)
        end
    end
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

    local d = frame.data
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

-- settings

local settings = CreateFrame("Frame")

settings:RegisterEvent("ADDON_LOADED")

settings:SetScript("OnEvent", function(_, _, addonName)
    if addonName ~= ADDON_NAME then
        return
    end

    ns.initDB()
    ns.initOptions()

    -- features
    do
        local frame = CreateFrame("Frame")

        frame:RegisterEvent("PLAYER_ALIVE")
        frame:RegisterEvent("PLAYER_UNGHOST")
        frame:RegisterEvent("PLAYER_LOGIN")

        frame:SetScript("OnEvent", function()
            if not DementiaDB.enableGatheringTracking then
                return
            end

            restoreGatheringTracking()
        end)
    end

    local BASE_LOOP_INTERVAL = 2
    local DEBOUNCE_TICKS = 2
    local GRACE_PERIOD = 20
    local lastBlockedAt = GetTime() -- grace period after start as well

    C_Timer.NewTicker(BASE_LOOP_INTERVAL, function()
        if isRestricted() or InCombatLockdown() or UnitIsDeadOrGhost("player") then
            lastBlockedAt = GetTime()
            for _, reminder in ipairs(REMINDERS) do
                reminder.pendingTicks = 0
            end
            return
        end

        if UnitOnTaxi("player") or UnitIsAFK("player") then
            return
        end

        if (GetTime() - lastBlockedAt) < GRACE_PERIOD then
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

    -- TEMP: dropdown test, delete later
    SLASH_DEMENTIATEST1 = "/dtest"
    local testDropdown

    SlashCmdList.DEMENTIATEST = function()
        if testDropdown then
            testDropdown:SetShown(not testDropdown:IsShown())
            return
        end

        local groups = {
            { label = "Alerts", sounds = {
                { label = "Ready check", kit = SOUNDKIT.READY_CHECK },
                { label = "Raid warning", kit = SOUNDKIT.RAID_WARNING },
            }},
            { label = "UI", sounds = {
                { label = "Whisper", kit = SOUNDKIT.TELL_MESSAGE },
                { label = "Menu open", kit = SOUNDKIT.IG_MAINMENU_OPEN },
            }},
        }

        local selected, handle

        testDropdown = CreateFrame("DropdownButton", nil, UIParent, "WowStyle1DropdownTemplate")
        testDropdown:SetPoint("CENTER")
        testDropdown:SetWidth(220)
        testDropdown:SetDefaultText("Pick a sound")

        testDropdown:SetupMenu(function(_, root)
            for _, group in ipairs(groups) do
                local submenu = root:CreateButton(group.label)
                for _, sound in ipairs(group.sounds) do
                    local radio = submenu:CreateRadio(sound.label,
                        function(kit) return selected == kit end,
                        function(kit) selected = kit end,
                        sound.kit)
                    radio:SetOnEnter(function()
                        if handle then StopSound(handle) end
                        local _, h = PlaySound(sound.kit, "Master")
                        handle = h
                    end)
                end
            end
        end)
    end
end)

-- defined for setting callback in Options.lua
ns.restoreGatheringTracking = restoreGatheringTracking