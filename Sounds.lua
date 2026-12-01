-- Character emote voice lines for all WoW Forever races.
-- No Skyborne male yawn exists in the game files.

local _, ns = ...

local SOUNDS = {}
ns.SOUNDS = SOUNDS

local MALE, FEMALE = 2, 3

SOUNDS.RANDOM_ID_DEPRECATED = 1

SOUNDS.SIGH = {
    { id = 540729, name = "Human Male", race = "Human", sex = MALE },
    { id = 540524, name = "Human Female", race = "Human", sex = FEMALE },
    { id = 539873, name = "Dwarf Male", race = "Dwarf", sex = MALE },
    { id = 539794, name = "Dwarf Female", race = "Dwarf", sex = FEMALE },
    { id = 540952, name = "Night Elf Male", race = "NightElf", sex = MALE },
    { id = 540865, name = "Night Elf Female", race = "NightElf", sex = FEMALE },
    { id = 540277, name = "Gnome Male", race = "Gnome", sex = MALE },
    { id = 540266, name = "Gnome Female", race = "Gnome", sex = FEMALE },
    { id = 8062305, name = "Skyborne Male", race = "Skyborne", sex = MALE },
    { id = 8036503, name = "Skyborne Female", race = "Skyborne", sex = FEMALE },
    { id = 541236, name = "Orc Male", race = "Orc", sex = MALE },
    { id = 541151, name = "Orc Female", race = "Orc", sex = FEMALE },
    { id = 542610, name = "Undead Male", race = "Scourge", sex = MALE },
    { id = 542524, name = "Undead Female", race = "Scourge", sex = FEMALE },
    { id = 542900, name = "Tauren Male", race = "Tauren", sex = MALE },
    { id = 542813, name = "Tauren Female", race = "Tauren", sex = FEMALE },
    { id = 543088, name = "Troll Male", race = "Troll", sex = MALE },
    { id = 543089, name = "Troll Female", race = "Troll", sex = FEMALE },

    -- not playable in Forever, but the files exist
    { id = 539170, name = "Blood Elf Male", race = "BloodElf", sex = MALE },
    { id = 539187, name = "Blood Elf Female", race = "BloodElf", sex = FEMALE },
    { id = 539495, name = "Draenei Male", race = "Draenei", sex = MALE },
    { id = 539682, name = "Draenei Female", race = "Draenei", sex = FEMALE },
    { id = 641340, name = "Pandaren Male", race = "Pandaren", sex = MALE },
    { id = 644726, name = "Pandaren Female", race = "Pandaren", sex = FEMALE },
    { id = 4738599, name = "Dracthyr Male", race = "Dracthyr", sex = MALE },
    { id = 4739527, name = "Dracthyr Female", race = "Dracthyr", sex = FEMALE },

    -- class variants: no race/sex, so "my race" never picks them
    { id = 1304917, name = "Night Elf Male (Demon Hunter)" },
    { id = 1316213, name = "Night Elf Female (Demon Hunter)" },
}

SOUNDS.YAWN = {
    { id = 540740, name = "Human Male", race = "Human", sex = MALE },
    { id = 540531, name = "Human Female", race = "Human", sex = FEMALE },
    { id = 539879, name = "Dwarf Male", race = "Dwarf", sex = MALE },
    { id = 539801, name = "Dwarf Female", race = "Dwarf", sex = FEMALE },
    { id = 540944, name = "Night Elf Male", race = "NightElf", sex = MALE },
    { id = 540871, name = "Night Elf Female", race = "NightElf", sex = FEMALE },
    { id = 540274, name = "Gnome Male", race = "Gnome", sex = MALE },
    { id = 540269, name = "Gnome Female", race = "Gnome", sex = FEMALE },
    { id = 4738613, name = "Skyborne Male", race = "Skyborne", sex = MALE }, -- placeholder: Dracthyr Male, no Skyborne male yawn found
    { id = 8036525, name = "Skyborne Female", race = "Skyborne", sex = FEMALE },
    { id = 541232, name = "Orc Male", race = "Orc", sex = MALE },
    { id = 541145, name = "Orc Female", race = "Orc", sex = FEMALE },
    { id = 542606, name = "Undead Male", race = "Scourge", sex = MALE },
    { id = 542529, name = "Undead Female", race = "Scourge", sex = FEMALE },
    { id = 542890, name = "Tauren Male", race = "Tauren", sex = MALE },
    { id = 542811, name = "Tauren Female", race = "Tauren", sex = FEMALE },
    { id = 543083, name = "Troll Male", race = "Troll", sex = MALE },
    { id = 543095, name = "Troll Female", race = "Troll", sex = FEMALE },

    -- not playable in Forever, but the files exist
    { id = 539271, name = "Blood Elf Male", race = "BloodElf", sex = MALE },
    { id = 539212, name = "Blood Elf Female", race = "BloodElf", sex = FEMALE },
    { id = 539621, name = "Draenei Male", race = "Draenei", sex = MALE },
    { id = 539585, name = "Draenei Female", race = "Draenei", sex = FEMALE },
    { id = 641346, name = "Pandaren Male", race = "Pandaren", sex = MALE },
    { id = 644782, name = "Pandaren Female", race = "Pandaren", sex = FEMALE },

    -- class variants: no race/sex, so "my race" never picks them
    { id = 1304923, name = "Night Elf Male (Demon Hunter)" },
    { id = 1316212, name = "Night Elf Female (Demon Hunter)" },
    { id = 1536193, name = "Blood Elf Male (Demon Hunter)" },
    { id = 1536192, name = "Blood Elf Female (Demon Hunter)" },
}

SOUNDS.CRY = {
    { id = 540736, name = "Human Male", race = "Human", sex = MALE },
    { id = 540533, name = "Human Female", race = "Human", sex = FEMALE },
    { id = 539875, name = "Dwarf Male", race = "Dwarf", sex = MALE },
    { id = 539792, name = "Dwarf Female", race = "Dwarf", sex = FEMALE },
    { id = 540957, name = "Night Elf Male", race = "NightElf", sex = MALE },
    { id = 540873, name = "Night Elf Female", race = "NightElf", sex = FEMALE },
    { id = 540264, name = "Gnome Male", race = "Gnome", sex = MALE },
    { id = 540273, name = "Gnome Female", race = "Gnome", sex = FEMALE },
    { id = 8036417, name = "Skyborne Female", race = "Skyborne", sex = FEMALE },
    { id = 4738565, name = "Skyborne Male", race = "Skyborne", sex = MALE }, -- placeholder: Dracthyr Male (visage), no Skyborne male cry found
    { id = 541240, name = "Orc Male", race = "Orc", sex = MALE },
    { id = 541149, name = "Orc Female", race = "Orc", sex = FEMALE },
    { id = 542601, name = "Undead Male", race = "Scourge", sex = MALE },
    { id = 542519, name = "Undead Female", race = "Scourge", sex = FEMALE },
    { id = 542887, name = "Tauren Male", race = "Tauren", sex = MALE },
    { id = 542815, name = "Tauren Female", race = "Tauren", sex = FEMALE },
    { id = 543090, name = "Troll Male", race = "Troll", sex = MALE },
    { id = 543084, name = "Troll Female", race = "Troll", sex = FEMALE },

    -- not playable in Forever, but the files exist
    { id = 539355, name = "Blood Elf Male", race = "BloodElf", sex = MALE },
    { id = 539295, name = "Blood Elf Female", race = "BloodElf", sex = FEMALE },
    { id = 539609, name = "Draenei Male", race = "Draenei", sex = MALE },
    { id = 539674, name = "Draenei Female", race = "Draenei", sex = FEMALE },
    { id = 630074, name = "Pandaren Male", race = "Pandaren", sex = MALE },
    { id = 636423, name = "Pandaren Female", race = "Pandaren", sex = FEMALE },
    { id = 4738565, name = "Dracthyr Male", race = "Dracthyr", sex = MALE },
    { id = 4739497, name = "Dracthyr Female", race = "Dracthyr", sex = FEMALE },

    -- class variants: no race/sex, so "my race" never picks them
    { id = 1306480, name = "Blood Elf Male (Demon Hunter)" },
    { id = 1313708, name = "Blood Elf Female (Demon Hunter)" },
}

SOUNDS.ALERT = {
    { id = 567436, name = "Alarm 1" },
    { id = 567399, name = "Alarm 2" },
    { id = 567458, name = "Alarm 3" },
    { id = 567459, name = "Quest Failed" },
    { id = 566894, name = "Grandfather Clock" },
    { id = 566564, name = "Bell (Alliance)" },
    { id = 565853, name = "Bell (Horde)" },
    { id = 566558, name = "Bell (Night Elf)" },
    { id = 566027, name = "Bell (Tribal)" },
    { id = 566254, name = "Bell (Karazhan)" },
    { id = 568154, name = "Shay's Bell" },
    { id = 565564, name = "Troll Gong" },
    { id = 566064, name = "Dwarf Horn" },
    { id = 567094, name = "Foghorn" },
    { id = 5259954, name = "Magic Sparkle 1" },
    { id = 5259958, name = "Magic Sparkle 2" },
    { id = 5259962, name = "Magic Sparkle 3" },
    { id = 569553, name = "Detect Invisibility" },
    { id = 568500, name = "Sense Demons" },
    { id = 567455, name = "Magic Click" },
}

SOUNDS.CATEGORIES = {
    { key = "YAWN",  label = "Yawn",   hasRaces = true },
    { key = "SIGH",  label = "Sigh",   hasRaces = true },
    { key = "CRY",   label = "Cry",    hasRaces = true },
    { key = "ALERT", label = "Alerts", hasRaces = false },
}

local CATEGORY_BY_KEY = {}
local ID_TO_CATEGORY = {}

for _, category in ipairs(SOUNDS.CATEGORIES) do
    CATEGORY_BY_KEY[category.key] = category
    for _, sound in ipairs(SOUNDS[category.key]) do
        ID_TO_CATEGORY[sound.id] = category.key
    end
end

function SOUNDS.CategoryByKey(key)
    return CATEGORY_BY_KEY[key]
end

function SOUNDS.CategoryOf(choice)
    if type(choice) ~= "string" then return nil end

    local mode, value = strsplit(":", choice)

    if mode == "file" then
        return ID_TO_CATEGORY[tonumber(value)]
    end

    if mode == "mine" or mode == "random" then
        return CATEGORY_BY_KEY[value] and value or nil
    end
end

function SOUNDS.DefaultChoice(categoryKey)
    local category = CATEGORY_BY_KEY[categoryKey]
    if not category then return nil end

    if category.hasRaces then
        return "mine:" .. categoryKey
    end
    return "file:" .. SOUNDS[categoryKey][1].id
end

function SOUNDS.FindMine(list)
    local _, race = UnitRace("player")
    local sex = UnitSex("player")
    for _, sound in ipairs(list) do
        if sound.race == race and sound.sex == sex then return sound end
    end
end

function SOUNDS.Resolve(choice)
    local mode, value = strsplit(":", choice)

    if mode == "file" then
        return tonumber(value)
    end

    local category = SOUNDS[value]
    if type(category) ~= "table" then return nil end

    if mode == "mine" then
        local sound = SOUNDS.FindMine(category)
        return sound and sound.id
    end

    if mode == "random" then
        return category[math.random(#category)].id
    end
end