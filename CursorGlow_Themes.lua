-- CursorGlow Themes
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Holiday Themes, Class and Spec Themes, Mouseover Tint, Presets and Share Strings.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local E = CursorGlow.engine
local S = CursorGlow.shared

local sin, cos, min, max, floor, random = math.sin, math.cos, math.min, math.max, math.floor, math.random
local TWO_PI = math.pi * 2

E.AddDefaults({
    holidayMode = "auto",
    holidayColor = false,
    holidayTexture = false,
    holidayAmbient = true,
    holidayDensity = 1,
    holidayNoCombat = true,

    classEnabled = false,
    classUseSpec = true,
    classColor = true,
    classTexture = false,
    classAmbient = true,
    classDensity = 1,
    classNoCombat = true,

    mouseoverEnabled = false,
    mouseoverStrength = 1,
    mouseoverHostileOn = true,
    mouseoverNeutralOn = true,
    mouseoverFriendlyOn = true,
    mouseoverHostile = { 1, 0.2, 0.2 },
    mouseoverNeutral = { 1, 0.9, 0.2 },
    mouseoverFriendly = { 0.2, 1, 0.35 },
})

---------------------------------------------------------------------------
-- Ambient particle motions
---------------------------------------------------------------------------

local function Sway(pt, dt)
    pt.x = pt.x + sin(pt.age * 3 + pt.data) * 22 * dt
end

local function Flutter(pt, dt)
    pt.vy = pt.vy + sin(pt.age * 16 + pt.data) * 260 * dt
end

local MOTIONS = {
    snow = function(pt)
        pt.vx, pt.vy = (random() * 2 - 1) * 12, -25 - random() * 30
        pt.life, pt.spin = 2.6, (random() * 2 - 1) * 1.2
        pt.onUpdate = Sway
    end,
    rise = function(pt)
        pt.vx, pt.vy = (random() * 2 - 1) * 15, 40 + random() * 45
        pt.life = 1.7
        pt.onUpdate = Sway
    end,
    fall = function(pt)
        pt.vx, pt.vy = (random() * 2 - 1) * 30, -20 - random() * 30
        pt.grav, pt.life, pt.spin = 70, 2, (random() * 2 - 1) * 4
        pt.onUpdate = Sway
    end,
    flutter = function(pt)
        pt.vx, pt.vy = (random() * 2 - 1) * 90, 25 + random() * 45
        pt.life = 1.6
        pt.onUpdate = Flutter
    end,
    drift = function(pt)
        local a = random() * TWO_PI
        pt.vx, pt.vy = cos(a) * 30, sin(a) * 30
        pt.drag, pt.life, pt.spin = 0.8, 1.4, (random() * 2 - 1) * 2
    end,
}

---------------------------------------------------------------------------
-- Holidays
-- Auto mode uses each holiday's usual dates. Blizzard moves a few by a day or two
-- from year to year, so you can also pick any theme by hand.
---------------------------------------------------------------------------

local HOLIDAYS = {
    winterveil = {
        name = "Feast of Winter Veil",
        colors = { { 1, 0.2, 0.2 }, { 1, 1, 1 }, { 0.2, 0.9, 0.3 } },
        texture = "ring30", particle = "ring30", motion = "snow",
    },
    loveair = {
        name = "Love is in the Air",
        colors = { { 1, 0.4, 0.7 }, { 1, 0.15, 0.35 }, { 1, 0.75, 0.85 } },
        texture = "cg_heart", particle = "cg_heart", motion = "rise",
    },
    lunar = {
        name = "Lunar Festival",
        colors = { { 1, 0.2, 0.15 }, { 1, 0.8, 0.2 } },
        texture = "cg_sparkle", particle = "cg_sparkle", motion = "rise",
    },
    noblegarden = {
        name = "Noblegarden",
        colors = { { 1, 0.75, 0.85 }, { 0.7, 0.9, 1 }, { 0.85, 1, 0.7 }, { 1, 1, 0.7 } },
        texture = "cg_egg", particle = "cg_egg", motion = "fall",
    },
    midsummer = {
        name = "Midsummer Fire Festival",
        colors = { { 1, 0.5, 0.1 }, { 1, 0.85, 0.2 }, { 1, 0.25, 0.05 } },
        texture = "cg_flame", particle = "cg_flame", motion = "rise",
    },
    brewfest = {
        name = "Brewfest",
        colors = { { 1, 0.75, 0.2 }, { 1, 0.95, 0.7 }, { 0.85, 0.5, 0.1 } },
        texture = "ring27", particle = "cg_ring", motion = "rise",
    },
    hallowsend = {
        name = "Hallow's End",
        colors = { { 1, 0.5, 0 }, { 0.6, 0.2, 1 }, { 0.3, 1, 0.2 } },
        texture = "cg_bat", particle = "cg_bat", motion = "flutter",
    },
    dayofdead = {
        name = "Day of the Dead",
        colors = { { 1, 0.6, 0.1 }, { 1, 0.3, 0.6 }, { 0.7, 0.4, 1 } },
        texture = "ring29", particle = "cg_leaf", motion = "fall",
    },
    pilgrims = {
        name = "Pilgrim's Bounty",
        colors = { { 0.9, 0.45, 0.1 }, { 0.85, 0.2, 0.1 }, { 1, 0.75, 0.2 } },
        texture = "cg_leaf", particle = "cg_leaf", motion = "fall",
    },
}
local HOLIDAY_ORDER = { "winterveil", "lunar", "loveair", "noblegarden", "midsummer", "brewfest", "hallowsend", "dayofdead", "pilgrims" }

local function Today()
    if C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime then
        local ok, t = pcall(C_DateAndTime.GetCurrentCalendarTime)
        if ok and type(t) == "table" and t.year then
            return t.year, t.month, t.monthDay
        end
    end
    local t = date("*t")
    return t.year, t.month, t.day
end

local function Stamp(y, m, d)
    return time({ year = y, month = m, day = d, hour = 12 })
end

-- Easter Sunday (anonymous Gregorian algorithm), Noblegarden starts then
local function Easter(y)
    local a = y % 19
    local b = floor(y / 100)
    local c = y % 100
    local d = floor(b / 4)
    local e = b % 4
    local f = floor((b + 8) / 25)
    local g = floor((b - f + 1) / 3)
    local h = (19 * a + b - d - g + 15) % 30
    local i = floor(c / 4)
    local k = c % 4
    local l = (32 + 2 * e + 2 * i - h - k) % 7
    local m = floor((a + 11 * h + 22 * l) / 451)
    local month = floor((h + l - 7 * m + 114) / 31)
    local day = ((h + l - 7 * m + 114) % 31) + 1
    return month, day
end

-- US Thanksgiving, the fourth Thursday of November, is the middle of Pilgrim's Bounty
local function Thanksgiving(y)
    local wday = date("*t", Stamp(y, 11, 1)).wday  -- 1 is Sunday, 5 is Thursday
    return 1 + (5 - wday) % 7 + 21
end

local DAY = 86400

local function AutoHoliday()
    local y, m, d = Today()
    local now = Stamp(y, m, d)
    local function within(y1, m1, d1, y2, m2, d2)
        return now >= Stamp(y1, m1, d1) and now <= Stamp(y2, m2, d2)
    end
    if within(y, 12, 16, y, 12, 31) or within(y, 1, 1, y, 1, 2) then return "winterveil" end
    if within(y, 2, 7, y, 2, 20) then return "loveair" end
    local em, ed = Easter(y)
    local es = Stamp(y, em, ed)
    if now >= es and now <= es + 7 * DAY then return "noblegarden" end
    if within(y, 6, 21, y, 7, 5) then return "midsummer" end
    if within(y, 9, 20, y, 10, 6) then return "brewfest" end
    if within(y, 10, 18, y, 10, 31) then return "hallowsend" end
    if within(y, 11, 1, y, 11, 3) then return "dayofdead" end
    local ts = Stamp(y, 11, Thanksgiving(y))
    if now >= ts - 3 * DAY and now <= ts + 3 * DAY then return "pilgrims" end
    return nil
end

local activeHoliday  -- key or nil

local function EvaluateHoliday()
    local p = E.P()
    local mode = p and p.holidayMode or "off"
    if mode == "off" then
        activeHoliday = nil
    elseif mode == "auto" then
        activeHoliday = AutoHoliday()
    else
        activeHoliday = HOLIDAYS[mode] and mode or nil
    end
end

---------------------------------------------------------------------------
-- Class and Spec Themes
---------------------------------------------------------------------------

local CLASS_THEMES = {
    WARRIOR     = { texture = "ring23",     particle = "cg_dot",     motion = "rise" },
    PALADIN     = { texture = "ring15",     particle = "cg_sparkle", motion = "rise" },
    HUNTER      = { texture = "cg_arrow",   particle = "cg_arrow",   motion = "drift" },
    ROGUE       = { texture = "cg_dot",     particle = "cg_dot",     motion = "fall" },
    PRIEST      = { texture = "ring15",     particle = "cg_sparkle", motion = "rise" },
    DEATHKNIGHT = { texture = "cg_rune",    particle = "cg_rune",    motion = "drift" },
    SHAMAN      = { texture = "ring19",     particle = "cg_sparkle", motion = "drift" },
    MAGE        = { texture = "cg_sparkle", particle = "cg_sparkle", motion = "drift" },
    WARLOCK     = { texture = "ring24",     particle = "cg_flame",   motion = "rise" },
    MONK        = { texture = "ring19",     particle = "cg_sparkle", motion = "drift" },
    DRUID       = { texture = "cg_leaf",    particle = "cg_leaf",    motion = "fall" },
    DEMONHUNTER = { texture = "cg_flame",   particle = "cg_flame",   motion = "rise" },
    EVOKER      = { texture = "ring15",     particle = "cg_sparkle", motion = "drift" },
}

-- Spec overrides by specialization ID. Anything not listed uses the class theme and color.
local SPEC_THEMES = {
    [71]  = { color = { 0.8, 0.6, 0.4 } },                                     -- Arms
    [72]  = { color = { 1, 0.3, 0.2 } },                                       -- Fury
    [73]  = { color = { 0.7, 0.75, 0.9 }, particle = "cg_sparkle" },           -- Protection Warrior
    [65]  = { color = { 1, 0.9, 0.5 } },                                       -- Holy Paladin
    [66]  = { color = { 1, 0.8, 0.35 } },                                      -- Protection Paladin
    [70]  = { color = { 1, 0.65, 0.2 } },                                      -- Retribution
    [253] = { color = { 0.75, 0.55, 0.3 }, particle = "ring31" },              -- Beast Mastery
    [254] = { color = { 0.65, 0.85, 0.45 } },                                  -- Marksmanship
    [255] = { color = { 0.6, 0.75, 0.3 } },                                    -- Survival
    [259] = { color = { 0.4, 1, 0.3 } },                                       -- Assassination
    [260] = { color = { 1, 0.85, 0.3 } },                                      -- Outlaw
    [261] = { color = { 0.55, 0.35, 0.85 }, motion = "drift" },                -- Subtlety
    [256] = { color = { 1, 0.95, 0.7 } },                                      -- Discipline
    [257] = { color = { 1, 1, 0.85 } },                                        -- Holy Priest
    [258] = { color = { 0.6, 0.2, 1 }, texture = "ring28", particle = "cg_dot", motion = "drift" }, -- Shadow
    [250] = { color = { 0.85, 0.1, 0.15 } },                                   -- Blood
    [251] = { color = { 0.45, 0.8, 1 }, particle = "cg_shard", motion = "fall" }, -- Frost DK
    [252] = { color = { 0.4, 0.9, 0.3 }, particle = "ring29" },                -- Unholy
    [262] = { color = { 0.4, 0.6, 1 } },                                       -- Elemental
    [263] = { color = { 0.3, 0.8, 1 } },                                       -- Enhancement
    [264] = { color = { 0.2, 0.6, 1 }, particle = "cg_ring", motion = "rise" }, -- Restoration Shaman
    [62]  = { color = { 0.75, 0.4, 1 } },                                      -- Arcane
    [63]  = { color = { 1, 0.45, 0.1 }, texture = "ring24", particle = "cg_flame", motion = "rise" }, -- Fire
    [64]  = { color = { 0.5, 0.85, 1 }, texture = "ring30", particle = "cg_shard", motion = "fall" }, -- Frost Mage
    [265] = { color = { 0.55, 0.9, 0.3 } },                                    -- Affliction
    [266] = { color = { 0.7, 0.35, 1 } },                                      -- Demonology
    [267] = { color = { 0.4, 1, 0.2 } },                                       -- Destruction (fel)
    [268] = { color = { 1, 0.75, 0.3 }, particle = "cg_ring", motion = "rise" }, -- Brewmaster
    [269] = { color = { 0.3, 0.9, 1 } },                                       -- Windwalker
    [270] = { color = { 0.3, 1, 0.7 } },                                       -- Mistweaver
    [102] = { color = { 0.5, 0.6, 1 }, texture = "cg_sparkle", particle = "cg_sparkle", motion = "drift" }, -- Balance
    [103] = { color = { 1, 0.55, 0.1 }, particle = "ring31", motion = "drift" }, -- Feral
    [104] = { color = { 0.75, 0.5, 0.25 }, texture = "ring31", particle = "ring31", motion = "drift" }, -- Guardian
    [105] = { color = { 0.35, 1, 0.45 } },                                     -- Restoration Druid
    [577] = { color = { 0.4, 1, 0.2 } },                                       -- Havoc (fel)
    [581] = { color = { 0.6, 0.25, 1 } },                                      -- Vengeance
    [1467] = { color = { 1, 0.35, 0.15 } },                                    -- Devastation
    [1468] = { color = { 0.3, 0.95, 0.7 } },                                   -- Preservation
    [1473] = { color = { 0.95, 0.75, 0.3 } },                                  -- Augmentation
}

local classTheme = nil  -- resolved { color, texture, particle, motion, label }

local function EvaluateClass()
    local p = E.P()
    classTheme = nil
    if not (p and p.classEnabled) then return end
    local className, classFile = UnitClass("player")
    local base = classFile and CLASS_THEMES[classFile]
    if not base then return end

    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    local t = {
        color = c and { c.r, c.g, c.b } or { 1, 1, 1 },
        texture = base.texture, particle = base.particle, motion = base.motion,
        label = className or classFile,
    }
    if p.classUseSpec and GetSpecialization and GetSpecializationInfo then
        local okIdx, idx = pcall(GetSpecialization)
        if okIdx and idx then
            local okInfo, specID, specName = pcall(GetSpecializationInfo, idx)
            local spec = okInfo and specID and SPEC_THEMES[specID]
            if spec then
                t.color = spec.color or t.color
                t.texture = spec.texture or t.texture
                t.particle = spec.particle or t.particle
                t.motion = spec.motion or t.motion
            end
            if okInfo and specName then t.label = specName .. " " .. t.label end
        end
    end
    classTheme = t
end

-- For the settings preview's holiday button
CursorGlow.holidayInfo = { order = HOLIDAY_ORDER, list = HOLIDAYS }

local function Evaluate()
    EvaluateHoliday()
    EvaluateClass()
    E.RefreshTexture()
end

-- Holiday color sits above class color
E.AddColorProvider(30, function()
    local p = E.P()
    if classTheme and p.classColor and not (activeHoliday and p.holidayColor) then
        local c = classTheme.color
        return c[1], c[2], c[3]
    end
end)

E.AddColorProvider(40, function(now)
    local p = E.P()
    if activeHoliday and p.holidayColor then
        return E.Palette(HOLIDAYS[activeHoliday].colors, now, 2.5)
    end
end)

E.AddTextureProvider(40, function()
    local p = E.P()
    if activeHoliday and p.holidayTexture then return HOLIDAYS[activeHoliday].texture end
end)

E.AddTextureProvider(30, function()
    local p = E.P()
    if classTheme and p.classTexture then return classTheme.texture end
end)

-- Ambient particles shed from the glow while it's showing
local ambientAcc = 0
local recheckAt = 0

E.AddTicker(function(dt, now)
    local p = E.P()
    if not p then return false end

    -- Catch the date rolling over while a theme is running. When nothing is active
    -- this ticker sleeps, and loading screens and settings changes re-check the date.
    if now >= recheckAt then
        recheckAt = now + 60
        local before = activeHoliday
        EvaluateHoliday()
        if before ~= activeHoliday then E.RefreshTexture() end
    end

    E.ambientWaiting = false
    local source, density, noCombat, colors
    if activeHoliday and p.holidayAmbient then
        local h = HOLIDAYS[activeHoliday]
        source, density, noCombat, colors = h, p.holidayDensity, p.holidayNoCombat, h.colors
    elseif classTheme and p.classAmbient then
        source, density, noCombat = classTheme, p.classDensity, p.classNoCombat
    else
        return false
    end

    if not E.Allowed() or not S.texture:IsVisible() or (noCombat and UnitAffectingCombat("player")) then
        ambientAcc = 0
        E.ambientWaiting = true
        return false
    end

    local rate = 10 * (tonumber(density) or 1) * (E.LowCPU() and 0.5 or 1)
    ambientAcc = ambientAcc + dt * rate
    if ambientAcc >= 1 then
        local x, y = E.Cursor()
        local path = E.TexturePath(source.particle)
        local motion = MOTIONS[source.motion] or MOTIONS.drift
        while ambientAcc >= 1 do
            ambientAcc = ambientAcc - 1
            local r, g, b
            if colors then
                r, g, b = E.Pick(colors)
            else
                local c = source.color
                r, g, b = c[1], c[2], c[3]
            end
            r, g, b = S.ResolveColor(r, g, b)
            local pt = E.Spawn(path, x + (random() * 2 - 1) * 18, y + (random() * 2 - 1) * 18, 2, 8 + random() * 7, r, g, b)
            if not pt then
                ambientAcc = 0
                break
            end
            pt.data = random() * TWO_PI
            pt.fadeIn, pt.fadeOut = 0.15, 0.55
            motion(pt)
            pt.s1 = pt.s0 * 0.6
        end
    end
    return true
end)

---------------------------------------------------------------------------
-- Mouseover Tint
---------------------------------------------------------------------------

local tint = { amount = 0, kind = nil, r = 1, g = 1, b = 1, acc = 0 }

local function SafeCall(fn, ...)
    if not fn then return nil end
    local ok, v = pcall(fn, ...)
    if ok and E.Readable(v) then return v end
    return nil
end

-- Returns "hostile", "neutral", "friendly" or nil. Under Midnight some of these can
-- come back secret inside instances, in which case the tint just doesn't apply.
local function ClassifyMouseover()
    -- The settings preview fakes a mouseover so you can see each tint
    if CursorGlow.previewMouseover then return CursorGlow.previewMouseover end
    if not SafeCall(UnitExists, "mouseover") then return nil end
    local reaction = SafeCall(UnitReaction, "mouseover", "player")
    if type(reaction) == "number" then
        if reaction <= 3 then return "hostile" end
        if reaction == 4 then return "neutral" end
        return "friendly"
    end
    if SafeCall(UnitCanAttack, "player", "mouseover") then return "hostile" end
    if SafeCall(UnitIsFriend, "player", "mouseover") then return "friendly" end
    return nil
end

E.AddTicker(function(dt)
    local p = E.P()
    if not (p and p.mouseoverEnabled and E.Allowed()) then
        tint.amount, tint.kind, tint.acc = 0, nil, 1
        return false
    end
    tint.acc = tint.acc + dt
    if tint.acc >= 0.08 then
        tint.acc = 0
        local kind = ClassifyMouseover()
        if kind and not p["mouseover" .. kind:sub(1, 1):upper() .. kind:sub(2) .. "On"] then kind = nil end
        if kind then
            local key = "mouseover" .. kind:sub(1, 1):upper() .. kind:sub(2)
            tint.r, tint.g, tint.b = S.UnpackColor(p[key], 1, 1, 1)
        end
        tint.kind = kind
    end
    local target = tint.kind and 1 or 0
    tint.amount = tint.amount + (target - tint.amount) * min(dt * 10, 1)
    -- Once the fade finishes, the next mouseover event wakes the ticker.
    if not tint.kind and tint.amount < 0.01 and not CursorGlow.previewMouseover then
        tint.amount = 0
        return false
    end
    return true
end)

E.AddColorProvider(80, function(now, r, g, b)
    if tint.amount < 0.01 then return nil end
    local p = E.P()
    local k = tint.amount * (tonumber(p.mouseoverStrength) or 1)
    return r + (tint.r - r) * k, g + (tint.g - g) * k, b + (tint.b - b) * k
end)

---------------------------------------------------------------------------
-- Presets and Share Strings
---------------------------------------------------------------------------

-- Settings about how the addon behaves rather than how it looks. Presets and
-- imported share strings never touch these.
local PRESERVE = {
    operationMode = true, minimap = true,
    lowCPUMode = true, lowCPUUpdateInterval = true, lowCPUTailLength = true,
    autoDisableLowFPS = true, lowFPSThreshold = true, lowFPSFallback = true,
    hideWhileMouselooking = true, mouselookFadeTime = true,
    shakeEnabled = true, shakeSensitivity = true, shakeBoostSize = true,
    shakeDuration = true, shakeCooldown = true, shakeWhenHidden = true,
    colorblindEnabled = true, colorblindMode = true, colorblindHighContrastThreshold = true,
    colorblindHighContrastDark = true, colorblindHighContrastLight = true,
    wackyMaxParticles = true, idleIndicatorEnabled = true, idleThreshold = true,
}

local function Copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = Copy(x) end
    return t
end

-- Look keys from the main page and Wacky Effects. Module pages are left alone by presets.
local function IsPresetKey(k)
    return not PRESERVE[k] and not E.moduleKeys[k]
end

local function IsShareKey(k)
    return not PRESERVE[k]
end

-- Preset groups. Each group is a page in the Presets chapter of the spellbook.
local PRESET_GROUPS = {
    { key = "clean", name = "Clean & Subtle", icon = "Interface\\Icons\\Ability_Hunter_SniperShot",
      about = "For raiding and dungeons. Easy to find your cursor without anything getting in the way." },
    { key = "elemental", name = "Elemental", icon = "Interface\\Icons\\Spell_Fire_Fireball02",
      about = "Fire, frost, storm, shadow, light and nature. Big looks with a theme." },
    { key = "class", name = "Class Looks", icon = "Interface\\Icons\\Ability_Warrior_BattleShout",
      about = "One for every class, built around its color and feel. Pair one with Match My Class in Custom Cursor." },
    { key = "fun", name = "Fun & Wacky", icon = "Interface\\Icons\\Spell_Nature_WispSplode",
      about = "Silly, flashy and great for screenshots, streams and sitting in town." },
    { key = "access", name = "Easy to See", icon = "Interface\\Icons\\INV_Misc_Spyglass_02",
      about = "Big, bright and steady looks for low vision, color blindness or motion sensitivity. For full color blind support, also turn on Accessibility in Setup & Profiles." },
}

local PRESETS = {
    ---------------------------------------------------------------- Clean & Subtle
    { id = "default", group = "clean", name = "Clean Slate", desc = "The default glow with every extra effect off.", values = {} },
    {
        id = "minimal", group = "clean", name = "Minimal",
        desc = "A small, soft dot. No tail, no extras.",
        values = { texture = "cg_dot", color = { 1, 1, 1 }, opacity = 0.55, minSize = 16, maxSize = 60 },
    },
    {
        id = "raid", group = "clean", name = "Raid Ready",
        desc = "A clean ring, an outline on your pointer and click ripples. Easy to spot, never in the way.",
        values = {
            texture = "cg_ring", color = { 0.3, 0.9, 1 }, opacity = 0.8, minSize = 24, maxSize = 90,
            outlineEnabled = true, outlineMatchMain = true, rippleEnabled = true,
        },
    },
    {
        id = "pinpoint", group = "clean", name = "Pinpoint",
        desc = "A tiny gold ring right on your pointer tip, with an outline. For players who want exact aim.",
        values = {
            texture = "cg_ring", color = { 1, 0.85, 0.25 }, opacity = 0.9, minSize = 16, maxSize = 40,
            outlineEnabled = true, outlineMatchMain = true,
        },
    },
    {
        id = "halo", group = "clean", name = "Soft Halo",
        desc = "A faint white halo that slowly breathes when you stop. Barely there until you need it.",
        values = {
            texture = "cg_dot", color = { 0.85, 0.92, 1 }, opacity = 0.45, minSize = 30, maxSize = 70,
            pulseEnabled = true,
        },
    },
    {
        id = "healer", group = "clean", name = "Healer's Focus",
        desc = "A calm green ring with ripples on every click, so you can see exactly where your heals land.",
        values = {
            texture = "cg_ring", color = { 0.4, 1, 0.6 }, opacity = 0.75, minSize = 20, maxSize = 70,
            rippleEnabled = true, rippleLeftColor = { 0.4, 1, 0.6 }, rippleRightColor = { 1, 0.9, 0.4 },
        },
    },
    {
        id = "beacon", group = "clean", name = "Tank Beacon",
        desc = "A big bright red ring with an outline. You will never lose this one, even in the worst pull.",
        values = {
            texture = "cg_ring", color = { 1, 0.3, 0.2 }, opacity = 1, minSize = 40, maxSize = 110,
            outlineEnabled = true, outlineMatchMain = true, pulseEnabled = true,
        },
    },

    ---------------------------------------------------------------- Elemental
    {
        id = "inferno", group = "elemental", name = "Inferno",
        desc = "A blazing fireball with a fire tail, flame bursts on click and embers that fall as you move.",
        values = {
            texture = "ring24", color = { 1, 0.5, 0.1 },
            enableTail = true, tailEffectStyle = "fire", tailLength = 50,
            enableExplosion = true, explosionTexture = "cg_flame", explosionColor = { 1, 0.55, 0.1 },
            cometEnabled = true, cometTexture = "cg_flame", cometMatchMain = true, cometRate = 30,
        },
    },
    {
        id = "frost", group = "elemental", name = "Frostbite",
        desc = "A slowly turning snowflake that drops ice shards.",
        values = {
            texture = "ring30", color = { 0.55, 0.85, 1 }, rotationEnabled = true, rotationSpeed = 25,
            enableTail = true, tailEffectStyle = "sparkle",
            cometEnabled = true, cometTexture = "cg_shard", cometMatchMain = true,
            cometGravity = 350, cometBounce = 0.3, cometRate = 25,
        },
    },
    {
        id = "storm", group = "elemental", name = "Stormcaller",
        desc = "A crackling blue burst with an electric tail and forked lightning on every flick.",
        values = {
            texture = "ring23", color = { 0.4, 0.7, 1 },
            enableTail = true, tailEffectStyle = "electric", tailLength = 45,
            boltEnabled = true, boltMatchMain = true, boltThreshold = 900, boltBranches = true,
            rippleEnabled = true, rippleLeftColor = { 0.5, 0.8, 1 }, rippleRightColor = { 0.5, 0.8, 1 },
        },
    },
    {
        id = "arcane", group = "elemental", name = "Arcane Storm",
        desc = "Spinning purple swirl, electric tail, lightning flicks and three satellites.",
        values = {
            texture = "ring19", color = { 0.6, 0.4, 1 }, rotationEnabled = true, rotationSpeed = 60,
            enableTail = true, tailEffectStyle = "electric", tailLength = 40,
            boltEnabled = true, boltMatchMain = false, boltColor = { 0.75, 0.55, 1 }, boltThreshold = 1200,
            satEnabled = true, satCount = 3, satMatchMain = true,
        },
    },
    {
        id = "tide", group = "elemental", name = "Tidecaller",
        desc = "Bubbles that drift between ocean blue and sea green, with a bubbly tail and ripples like water.",
        values = {
            texture = "ring27", color = { 0.2, 0.6, 1 },
            enableTail = true, tailEffectStyle = "bubble",
            colorCycleEnabled = true, colorCycleMode = "breathe", colorCycleSecondColor = { 0.3, 1, 0.85 }, colorCycleSpeed = 0.25,
            rippleEnabled = true, rippleLeftColor = { 0.4, 0.8, 1 }, rippleRightColor = { 0.3, 1, 0.85 },
        },
    },
    {
        id = "earthen", group = "elemental", name = "Earthen",
        desc = "A heavy golden rune on a spring, with a wobbling tail and a rock burst on every click.",
        values = {
            texture = "cg_rune", color = { 0.85, 0.6, 0.25 },
            enableTail = true, tailEffectStyle = "wobble",
            elasticEnabled = true, elasticStiffness = 180,
            enableExplosion = true, explosionColor = { 0.75, 0.55, 0.3 },
        },
    },
    {
        id = "fel", group = "elemental", name = "Fel Comet",
        desc = "Fel green fireball that sheds bouncing embers and swallows them in a black hole when you stop.",
        values = {
            texture = "ring24", color = { 0.35, 1, 0.2 },
            enableTail = true, tailEffectStyle = "fire", tailLength = 50,
            cometEnabled = true, cometMatchMain = true, cometRate = 50,
            holeEnabled = true, holeMatchMain = true, holeDelay = 2,
        },
    },
    {
        id = "void", group = "elemental", name = "Void Touched",
        desc = "A dark purple swirl that pulls light into a black hole and leaves shadowy afterimages.",
        values = {
            texture = "ring19", color = { 0.55, 0.2, 0.9 }, rotationEnabled = true, rotationSpeed = 40,
            ghostEnabled = true, ghostCount = 4,
            holeEnabled = true, holeMatchMain = true, holeDelay = 2, holePop = true,
        },
    },
    {
        id = "light", group = "elemental", name = "Lightbringer",
        desc = "A golden starburst that glitters with holy sparkles and breathes softly when you stop.",
        values = {
            texture = "ring15", color = { 1, 0.9, 0.5 },
            enableTail = true, tailEffectStyle = "sparkle",
            pulseEnabled = true,
            stationarySparkleEnabled = true, stationarySparkleColor = { 1, 0.95, 0.7 },
        },
    },
    {
        id = "wild", group = "elemental", name = "Wildgrowth",
        desc = "A green leaf that drops falling leaves as you move, with a little nature wisp following along.",
        values = {
            texture = "cg_leaf", color = { 0.4, 0.9, 0.3 },
            cometEnabled = true, cometTexture = "cg_leaf", cometMatchMain = true, cometGravity = 120, cometRate = 15,
            wispEnabled = true, wispMatchMain = false, wispColor = { 0.7, 1, 0.5 },
        },
    },

    ---------------------------------------------------------------- Class Looks
    {
        id = "c_warrior", group = "class", name = "Warrior: Battle Cry", swatch = { 0.78, 0.61, 0.43 },
        desc = "A heavy burst in warrior tan. Every click hits with a shockwave.",
        values = {
            texture = "ring23", color = { 0.78, 0.61, 0.43 },
            enableExplosion = true, explosionColor = { 1, 0.7, 0.4 },
            rippleEnabled = true, rippleLeftColor = { 0.78, 0.61, 0.43 }, rippleRightColor = { 1, 0.4, 0.2 },
        },
    },
    {
        id = "c_paladin", group = "class", name = "Paladin: Divine Light", swatch = { 0.96, 0.55, 0.73 },
        desc = "A holy starburst that fades between paladin pink and gold, with glittering sparkles.",
        values = {
            texture = "ring15", color = { 0.96, 0.55, 0.73 },
            colorCycleEnabled = true, colorCycleMode = "breathe", colorCycleSecondColor = { 1, 0.85, 0.4 }, colorCycleSpeed = 0.2,
            stationarySparkleEnabled = true, stationarySparkleColor = { 1, 0.9, 0.6 },
        },
    },
    {
        id = "c_hunter", group = "class", name = "Hunter: Marked", swatch = { 0.67, 0.83, 0.45 },
        desc = "An arrow in hunter green with a loyal pet wisp at your side.",
        values = {
            texture = "cg_arrow", color = { 0.67, 0.83, 0.45 },
            enableTail = true, tailEffectStyle = "classic", tailLength = 30,
            wispEnabled = true, wispMatchMain = true,
        },
    },
    {
        id = "c_rogue", group = "class", name = "Rogue: Shadowstep", swatch = { 1, 0.96, 0.41 },
        desc = "A faint yellow dot that leaves fading shadows behind. Quiet until it isn't.",
        values = {
            texture = "cg_dot", color = { 1, 0.96, 0.41 }, opacity = 0.6, minSize = 16, maxSize = 60,
            ghostEnabled = true, ghostCount = 4, ghostOpacity = 0.35,
        },
    },
    {
        id = "c_priest", group = "class", name = "Priest: Holy Word", swatch = { 1, 1, 1 },
        desc = "A pure white starburst that breathes and glitters, with a soft sparkle tail.",
        values = {
            texture = "ring15", color = { 1, 1, 1 },
            enableTail = true, tailEffectStyle = "sparkle",
            pulseEnabled = true, stationarySparkleEnabled = true,
        },
    },
    {
        id = "c_dk", group = "class", name = "Death Knight: Runeforged", swatch = { 0.77, 0.12, 0.23 },
        desc = "A blood red rune circled by three more runes, like a runeblade's glow.",
        values = {
            texture = "cg_rune", color = { 0.77, 0.12, 0.23 },
            satEnabled = true, satCount = 3, satTexture = "cg_rune", satMatchMain = false, satColor = { 0.5, 0.85, 1 },
            enableTail = true, tailEffectStyle = "wobble",
        },
    },
    {
        id = "c_shaman", group = "class", name = "Shaman: Lightning Shield", swatch = { 0, 0.44, 0.87 },
        desc = "Shaman blue with orbs circling you like Lightning Shield, and real lightning on fast flicks.",
        values = {
            texture = "ring23", color = { 0, 0.44, 0.87 },
            satEnabled = true, satCount = 3, satMatchMain = false, satColor = { 0.6, 0.85, 1 },
            boltEnabled = true, boltMatchMain = false, boltColor = { 0.6, 0.85, 1 }, boltThreshold = 1000,
        },
    },
    {
        id = "c_mage", group = "class", name = "Mage: Arcane Flux", swatch = { 0.41, 0.8, 0.94 },
        desc = "A spinning swirl in mage blue that sheds ice shards and trails sparkles.",
        values = {
            texture = "ring19", color = { 0.41, 0.8, 0.94 }, rotationEnabled = true, rotationSpeed = 45,
            enableTail = true, tailEffectStyle = "sparkle",
            cometEnabled = true, cometTexture = "cg_shard", cometMatchMain = true, cometRate = 15,
        },
    },
    {
        id = "c_warlock", group = "class", name = "Warlock: Soul Drain", swatch = { 0.58, 0.51, 0.79 },
        desc = "A purple flame with a fel tail that drains every particle into a black hole when you stop.",
        values = {
            texture = "cg_flame", color = { 0.58, 0.51, 0.79 },
            enableTail = true, tailEffectStyle = "fire",
            holeEnabled = true, holeMatchMain = false, holeColor = { 0.5, 1, 0.25 }, holeDelay = 2,
        },
    },
    {
        id = "c_monk", group = "class", name = "Monk: Flowing Chi", swatch = { 0, 1, 0.59 },
        desc = "Jade green chi that flows behind you like a ribbon and settles gently on a spring.",
        values = {
            texture = "cg_dot", color = { 0, 1, 0.59 },
            enableTail = true, tailEffectStyle = "ribbon",
            elasticEnabled = true, elasticStiffness = 160,
            rippleEnabled = true, rippleLeftColor = { 0, 1, 0.59 }, rippleRightColor = { 0.5, 1, 0.8 },
        },
    },
    {
        id = "c_druid", group = "class", name = "Druid: Wild Bloom", swatch = { 1, 0.49, 0.04 },
        desc = "A druid orange leaf with falling leaves and a little forest wisp.",
        values = {
            texture = "cg_leaf", color = { 1, 0.49, 0.04 },
            cometEnabled = true, cometTexture = "cg_leaf", cometMatchMain = false, cometColor = { 0.5, 0.9, 0.3 },
            cometGravity = 120, cometRate = 15,
            wispEnabled = true, wispMatchMain = false, wispColor = { 0.6, 1, 0.5 },
        },
    },
    {
        id = "c_dh", group = "class", name = "Demon Hunter: Fel Rush", swatch = { 0.64, 0.19, 0.79 },
        desc = "Fel green fire with a burning tail and afterimages that streak behind you like Fel Rush.",
        values = {
            texture = "ring24", color = { 0.5, 1, 0.25 },
            enableTail = true, tailEffectStyle = "fire", tailLength = 45,
            ghostEnabled = true, ghostCount = 5, ghostDelay = 0.04,
        },
    },
    {
        id = "c_evoker", group = "class", name = "Evoker: Dragonflight", swatch = { 0.2, 0.58, 0.5 },
        desc = "An evoker teal glow that breathes into red flame, with a flowing ribbon tail.",
        values = {
            texture = "ring23", color = { 0.2, 0.58, 0.5 },
            colorCycleEnabled = true, colorCycleMode = "breathe", colorCycleSecondColor = { 1, 0.4, 0.25 }, colorCycleSpeed = 0.25,
            enableTail = true, tailEffectStyle = "ribbon",
        },
    },

    ---------------------------------------------------------------- Fun & Wacky
    {
        id = "fairy", group = "fun", name = "Fairy Garden",
        desc = "A pink butterfly that breathes into blue, with a wisp companion and idle sparkles.",
        values = {
            texture = "ring16", color = { 1, 0.55, 0.9 },
            enableTail = true, tailEffectStyle = "sparkle",
            colorCycleEnabled = true, colorCycleMode = "breathe", colorCycleSecondColor = { 0.55, 0.8, 1 }, colorCycleSpeed = 0.2,
            wispEnabled = true, wispMatchMain = false, wispColor = { 0.7, 1, 0.8 }, wispTrail = true,
            stationarySparkleEnabled = true, stationarySparkleColor = { 1, 0.8, 1 },
        },
    },
    {
        id = "speedster", group = "fun", name = "Speedster",
        desc = "Golden starburst with six afterimages and lightning when you flick.",
        values = {
            texture = "ring15", color = { 1, 0.85, 0.15 },
            ghostEnabled = true, ghostCount = 6, ghostDelay = 0.04,
            boltEnabled = true, boltMatchMain = false, boltColor = { 1, 0.95, 0.5 }, boltThreshold = 1000,
            elasticEnabled = true, elasticStiffness = 250,
        },
    },
    {
        id = "disco", group = "fun", name = "Disco Ball",
        desc = "A fast spinning rainbow starburst with rainbow afterimages. Bring your own music.",
        values = {
            texture = "ring15", rotationEnabled = true, rotationSpeed = 200,
            colorCycleEnabled = true, colorCycleMode = "rainbow", colorCycleSpeed = 0.8,
            ghostEnabled = true, ghostRainbow = true, ghostCount = 5,
            rippleEnabled = true,
        },
    },
    {
        id = "ghosttrain", group = "fun", name = "Ghost Train",
        desc = "Six rainbow copies of your glow follow your exact path, with a wavy tail out front.",
        values = {
            texture = "cg_ring", color = { 0.7, 0.9, 1 },
            ghostEnabled = true, ghostCount = 6, ghostDelay = 0.07, ghostRainbow = true,
            enableTail = true, tailEffectStyle = "wave",
        },
    },
    {
        id = "blackholesun", group = "fun", name = "Black Hole Sun",
        desc = "A burning orange swirl that collapses into a black hole and pops every time you stop.",
        values = {
            texture = "ring19", color = { 1, 0.55, 0.15 }, rotationEnabled = true, rotationSpeed = 90,
            holeEnabled = true, holeMatchMain = true, holeDelay = 1.5, holePop = true,
            enableTail = true, tailEffectStyle = "fire",
        },
    },
    {
        id = "spooky", group = "fun", name = "Spooky",
        desc = "A ghoulish green skull with a wobbly tail and bats flying off as you move.",
        values = {
            texture = "ring29", color = { 0.5, 1, 0.4 },
            enableTail = true, tailEffectStyle = "wobble",
            cometEnabled = true, cometTexture = "cg_bat", cometMatchMain = false, cometColor = { 0.6, 0.4, 0.9 },
            cometGravity = 100, cometRate = 12,
        },
    },
    {
        id = "lovebug", group = "fun", name = "Love Bug",
        desc = "A pink heart that throws hearts when you click, and doodles hearts when you walk away.",
        values = {
            texture = "cg_heart", color = { 1, 0.4, 0.65 },
            enableTail = true, tailEffectStyle = "bubble",
            enableExplosion = true, explosionTexture = "cg_heart", explosionColor = { 1, 0.5, 0.7 },
            doodleEnabled = true, doodleShape = "heart", doodleDelay = 15,
        },
    },
    {
        id = "kitty", group = "fun", name = "Kitty Prints",
        desc = "A little paw that pads along on a spring and leaves a trail of sparkles.",
        values = {
            texture = "ring31", color = { 1, 0.75, 0.55 },
            elasticEnabled = true, elasticStiffness = 220,
            enableTail = true, tailEffectStyle = "sparkle",
        },
    },
    {
        id = "chaos", group = "fun", name = "Total Chaos",
        desc = "Everything on at once. Not recommended for raiding. Highly recommended for screenshots.",
        values = {
            texture = "ring15", colorCycleEnabled = true, colorCycleMode = "rainbow", colorCycleSpeed = 0.6,
            colorCycleTail = true, enableTail = true, numTails = 3, tailEffectStyle = "rainbow",
            rotationEnabled = true, rotationSpeed = 180, enableExplosion = true, rippleEnabled = true,
            wispEnabled = true, satEnabled = true, satCount = 6, ghostEnabled = true, ghostRainbow = true,
            mirrorEnabled = true, mirrorMode = "quad", boltEnabled = true, cometEnabled = true,
            holeEnabled = true, doodleEnabled = true, doodleDelay = 10,
        },
    },

    ---------------------------------------------------------------- Easy to See
    {
        id = "hivis", group = "access", name = "High Visibility",
        desc = "A large, solid yellow ring with an outline and ripples. The easiest look to spot on any background.",
        values = {
            texture = "cg_ring", color = { 1, 1, 0 }, opacity = 1, minSize = 50, maxSize = 120,
            outlineEnabled = true, outlineMatchMain = true, rippleEnabled = true,
            rippleLeftColor = { 1, 1, 0 }, rippleRightColor = { 1, 1, 1 },
        },
    },
    {
        id = "bigbold", group = "access", name = "Big & Bold",
        desc = "A big white glow that stays at full size all the time, so it never shrinks out of sight.",
        values = {
            texture = "cg_dot", color = { 1, 1, 1 }, opacity = 0.9, maxSize = 128, staticSizeEnabled = true,
            outlineEnabled = true, outlineMatchMain = true,
        },
    },
    {
        id = "colorsafe", group = "access", name = "Color Safe",
        desc = "Blue and orange only, the pair most people with color blindness can tell apart. Blue ring, orange outline, a ripple color for each mouse button.",
        values = {
            texture = "cg_ring", color = { 0.2, 0.6, 1 }, opacity = 1, minSize = 30, maxSize = 90,
            outlineEnabled = true, outlineMatchMain = false, outlineColor = { 1, 0.6, 0.1 },
            rippleEnabled = true, rippleLeftColor = { 0.2, 0.6, 1 }, rippleRightColor = { 1, 0.6, 0.1 },
        },
    },
    {
        id = "calm", group = "access", name = "Calm Motion",
        desc = "A steady ring that never spins, pulses, bounces or trails. For anyone bothered by motion on screen.",
        values = {
            texture = "cg_ring", color = { 0.95, 0.95, 0.8 }, opacity = 0.85, maxSize = 70, staticSizeEnabled = true,
        },
    },
}

local selectedPreset = "arcane"

local function ApplyPreset(id)
    local preset
    for _, pr in ipairs(PRESETS) do
        if pr.id == id then preset = pr end
    end
    if not preset then return end
    local p = E.P()
    for k, v in pairs(S.defaults.profile) do
        if IsPresetKey(k) then p[k] = Copy(v) end
    end
    for k, v in pairs(preset.values) do
        p[k] = Copy(v)
    end
    CursorGlow:ApplySettings()
    E.NotifyAll()
    CursorGlow:Print(CursorGlow.Translate("In use") .. "  " .. CursorGlow.Translate(preset.name))
end
-- Used by the settings window's preset cards
-- Everything a preset sets, starting from the defaults. The spellbook uses
-- this to preview a preset before you keep it.
local function PresetLook(id)
    local preset
    for _, pr in ipairs(PRESETS) do
        if pr.id == id then preset = pr end
    end
    if not preset then return nil end
    local look = {}
    for k, v in pairs(S.defaults.profile) do
        if IsPresetKey(k) then look[k] = Copy(v) end
    end
    for k, v in pairs(preset.values) do look[k] = Copy(v) end
    return look, preset
end

CursorGlow.presets = {
    list = PRESETS, groups = PRESET_GROUPS,
    apply = function(id) ApplyPreset(id) end,
    look = PresetLook,
    isPresetKey = function(k) return IsPresetKey(k) end,
}

-- Share string format: "CG1:" followed by base64 of "key=value;key=value|checksum"
-- Values: b1/b0 booleans, n numbers, s strings (\ ; = and | escaped), c colors "r,g,b"

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64DEC = {}
for i = 1, 64 do B64DEC[B64:sub(i, i)] = i - 1 end

local function Base64Encode(str)
    local out = {}
    for i = 1, #str, 3 do
        local a, b, c = str:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local c1 = floor(n / 262144) % 64
        local c2 = floor(n / 4096) % 64
        local c3 = floor(n / 64) % 64
        local c4 = n % 64
        out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1)
            .. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "=")
    end
    return table.concat(out)
end

local function Base64Decode(str)
    str = str:gsub("[^%w%+/=]", "")
    local out = {}
    for i = 1, #str, 4 do
        local chunk = str:sub(i, i + 3)
        if #chunk < 4 then return nil end
        local n, pad = 0, 0
        for j = 1, 4 do
            local ch = chunk:sub(j, j)
            local v
            if ch == "=" then
                v, pad = 0, pad + 1
            else
                v = B64DEC[ch]
                if not v then return nil end
            end
            n = n * 64 + v
        end
        local a = floor(n / 65536) % 256
        local b = floor(n / 256) % 256
        local c = n % 256
        out[#out + 1] = string.char(a)
        if pad < 2 then out[#out + 1] = string.char(b) end
        if pad < 1 then out[#out + 1] = string.char(c) end
    end
    return table.concat(out)
end

local function Checksum(str)
    local a, b = 1, 0
    for i = 1, #str do
        a = (a + str:byte(i)) % 65521
        b = (b + a) % 65521
    end
    -- Two halves so the number never overflows a 32 bit format
    return string.format("%04x%04x", b, a)
end

local function EscapeStr(s)
    return (s:gsub("[\\;=|]", "\\%0"))
end

local function EncodeValue(v)
    local t = type(v)
    if t == "boolean" then return v and "b1" or "b0" end
    if t == "number" then return "n" .. string.format("%.6g", v) end
    if t == "string" then return "s" .. EscapeStr(v) end
    if t == "table" then
        local parts = {}
        for i = 1, 4 do
            if type(v[i]) == "number" then parts[#parts + 1] = string.format("%.3f", v[i]) end
        end
        return "c" .. table.concat(parts, ",")
    end
    return nil
end

function CursorGlow:ExportLook()
    local p = E.P()
    local keys = {}
    for k in pairs(S.defaults.profile) do
        if IsShareKey(k) then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do
        local enc = EncodeValue(p[k])
        if enc then parts[#parts + 1] = k .. "=" .. enc end
    end
    local body = table.concat(parts, ";")
    return "CG1:" .. Base64Encode(body .. "|" .. Checksum(body))
end

-- Splits on an unescaped separator and removes escapes
local function SplitEscaped(s, sep)
    local out, cur, i = {}, {}, 1
    while i <= #s do
        local ch = s:sub(i, i)
        if ch == "\\" and i < #s then
            cur[#cur + 1] = s:sub(i + 1, i + 1)
            i = i + 2
        elseif ch == sep then
            out[#out + 1] = table.concat(cur)
            cur = {}
            i = i + 1
        else
            cur[#cur + 1] = ch
            i = i + 1
        end
    end
    out[#out + 1] = table.concat(cur)
    return out
end

-- Resolve the actual settings controls once, after all modules have loaded.
local rules
local function ValidSetting(k, v)
    if not rules then
        rules = {}
        local function visit(group)
            for key, node in pairs(group and group.args or {}) do
                if node.args then visit(node) end
                if node.type == "range" or node.type == "select" then
                    local choices = node.values
                    if type(choices) == "function" then choices = choices() end
                    rules[key] = { lo = node.min, hi = node.max, step = node.step, choices = choices }
                end
            end
        end
        visit(S.options)
        visit(CursorGlow.wackyOptionsTable)
        for _, page in ipairs(CursorGlow.extraOptionPages) do visit(page.options) end
    end
    local default = S.defaults.profile[k]
    if type(v) ~= type(default) then return false end
    local rule = CursorGlow.collections.rules[k] or rules[k]
    if type(v) == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return false end
        if not rule then return v == default end
        if rule.lo and v < rule.lo or rule.hi and v > rule.hi then return false end
        if rule.step and rule.step >= 1 and v ~= floor(v) then return false end
    elseif type(v) == "table" then
        if #v ~= 3 and #v ~= 4 then return false end
        for i = 1, #v do
            local n = v[i]
            if type(n) ~= "number" or n ~= n or n < 0 or n > 1 then return false end
        end
    elseif type(v) == "string" and not rule then
        return v == default
    end
    return not rule or not rule.choices or rule.choices[v] ~= nil
end

function CursorGlow:ValidateProfile(p)
    for k, default in pairs(S.defaults.profile) do
        if k ~= "minimap" and not ValidSetting(k, p[k]) then
            p[k] = Copy(default)
        end
    end
end

local function DecodeValue(raw, default)
    local tag, rest = raw:sub(1, 1), raw:sub(2)
    local dt = type(default)
    if tag == "b" and dt == "boolean" and (rest == "1" or rest == "0") then return rest == "1" end
    if tag == "n" and dt == "number" then
        local n = tonumber(rest)
        if n and n == n and n > -1e6 and n < 1e6 then return n end
        return nil
    end
    if tag == "s" and dt == "string" then
        if #rest > 64 then return nil end
        return rest
    end
    if tag == "c" and dt == "table" then
        if rest:find(",,") or rest:find("^,") or rest:find(",$") then return nil end
        local c = {}
        for num in rest:gmatch("[^,]+") do
            local n = tonumber(num)
            if not n then return nil end
            c[#c + 1] = n
        end
        if #c < 3 then return nil end
        return c
    end
    return nil
end

local importStatus = ""
-- Session history belongs to the actual AceDB profile, including when
-- different characters use the same named setup. Never serialize it.
local histories = setmetatable({}, { __mode = "k" })

local function ApplyValues(p, values)
    local previous = {}
    for k in pairs(values) do previous[k] = Copy(p[k]) end
    for k, v in pairs(values) do p[k] = Copy(v) end
    local ok = pcall(CursorGlow.ApplySettings, CursorGlow)
    if not ok then
        for k, v in pairs(previous) do p[k] = v end
        pcall(CursorGlow.ApplySettings, CursorGlow)
        return nil
    end
    return previous
end

function CursorGlow:ClearImportHistory()
    histories[E.P()] = nil
end

function CursorGlow:UndoImport()
    local p = E.P()
    local stack = histories[p]
    if not stack or #stack == 0 then return false end
    if self.EndPreviewTrial then self.EndPreviewTrial() end
    if not ApplyValues(p, stack[#stack]) then return false end
    table.remove(stack)
    E.NotifyAll()
    return true
end

function CursorGlow:CanUndoImport()
    local stack = histories[E.P()]
    return stack and #stack > 0 or false
end

function CursorGlow:ImportMessage() return importStatus end

local function Status(key, detail)
    local message = CursorGlow.Translate(key)
    if detail then message = message .. "  " .. detail end
    importStatus = message
end

function CursorGlow:InspectLook(text)
    if type(text) ~= "string" or #text > 65536 then
        Status("Invalid share string")
        return false
    end
    text = text:gsub("%s", "")
    if text == "" then
        Status("Paste a share string")
        return false
    end
    local payload = text:match("^CG1:(.+)$")
    if not payload or #payload % 4 ~= 0 or not payload:match("^[%w+/]+=*$") then
        Status("Invalid share string")
        return false
    end
    local decoded = Base64Decode(payload)
    local body, sum
    if decoded then
        body, sum = decoded:match("^(.*)|(%x+)$")
    end
    if not body or Checksum(body) ~= sum or Base64Encode(decoded) ~= payload then
        Status("Invalid share string")
        return false
    end

    local values, skipped = {}, 0
    -- Entries are separated by unescaped ; and split on the first unescaped =
    for _, entry in ipairs(SplitEscaped(body, ";")) do
        local k, rawv = entry:match("^([%w_]+)=(.*)$")
        local default = k and S.defaults.profile[k]
        if k and default ~= nil and IsShareKey(k) then
            local v = DecodeValue(rawv, default)
            if v == nil or not ValidSetting(k, v) or values[k] ~= nil then
                Status("Invalid setting", k:sub(1, 64))
                return false
            end
            values[k] = v
        elseif not k then
            Status("Invalid share string")
            return false
        else
            skipped = skipped + 1
        end
    end

    if not next(values) then
        Status("No compatible settings")
        return false
    end
    return values, skipped
end

function CursorGlow:ImportLook(text)
    local values, skipped = self:InspectLook(text)
    if not values then return false end
    if self.EndPreviewTrial then self.EndPreviewTrial() end
    local p = E.P()
    local previous = ApplyValues(p, values)
    if not previous then
        Status("Import failed")
        return false
    end
    local stack = histories[p] or {}
    histories[p] = stack
    if #stack >= 5 then table.remove(stack, 1) end
    stack[#stack + 1] = previous
    local count = 0
    for _ in pairs(values) do count = count + 1 end
    E.NotifyAll()
    Status("Imported", count)
    if skipped > 0 then
        importStatus = importStatus .. "   " .. self.Translate("Skipped") .. "  " .. skipped
    end
    return true
end

---------------------------------------------------------------------------
-- Events and hooks
---------------------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
ev:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:SetScript("OnEvent", function(_, event, unit)
    if not E.P() then return end
    if event == "UPDATE_MOUSEOVER_UNIT" then
        if E.P().mouseoverEnabled and E.Allowed() then
            tint.acc = 1
            E.Wake()
        end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" then
        if E.Allowed() then tint.acc = 1; E.Wake() end
        return
    end
    if event == "PLAYER_SPECIALIZATION_CHANGED" and unit and unit ~= "player" then return end
    Evaluate()
    E.Wake()
end)

E.OnRefresh(function()
    tint.acc = 1
    Evaluate()
    E.Wake()
end)

---------------------------------------------------------------------------
-- Options: CursorGlow > Themes
---------------------------------------------------------------------------

local Off = E.Off

local function HolidayValues()
    local v = { auto = "Automatic (by date)", off = "Off" }
    for _, key in ipairs(HOLIDAY_ORDER) do v[key] = HOLIDAYS[key].name end
    return v
end

local function HolidaySorting()
    local t = { "auto", "off" }
    for _, key in ipairs(HOLIDAY_ORDER) do t[#t + 1] = key end
    return t
end

local function HolidayOff()
    return E.P().holidayMode == "off"
end

local themeOptions = {
    name = "Themes",
    type = "group",
    get = E.Get,
    set = E.Set,
    args = {
        holidayHeader = { type = "header", name = "Holiday Themes", order = 1 },
        holiday = {
            type = "group", name = "Holiday Themes", order = 2, inline = true,
            args = {
                holidayStatus = {
                    type = "description", order = 0, fontSize = "medium",
                    name = function()
                        if activeHoliday then
                            return "Active theme: |cffffd100" .. HOLIDAYS[activeHoliday].name .. "|r"
                        end
                        return "No holiday theme is active right now."
                    end,
                },
                holidayMode = {
                    type = "select", name = "Theme", order = 1, width = 1.5,
                    desc = "Automatic switches themes on each holiday's usual dates. You can also pick one to use all year.",
                    values = HolidayValues, sorting = HolidaySorting,
                },
                holidayAmbient = {
                    type = "toggle", name = "Seasonal Particles", order = 2,
                    desc = "Snowflakes, hearts, bats and more drift off your glow while it's showing.",
                    disabled = HolidayOff,
                },
                holidayColor = {
                    type = "toggle", name = "Recolor My Glow", order = 3,
                    desc = "Cycle your glow through the holiday's colors.",
                    disabled = HolidayOff,
                },
                holidayTexture = {
                    type = "toggle", name = "Swap My Glow Texture", order = 4,
                    desc = "Use the holiday's texture for your glow and tail.",
                    disabled = HolidayOff,
                },
                holidayDensity = {
                    type = "range", name = "Particle Amount", order = 5, min = 0.25, max = 4, step = 0.25,
                    disabled = function() return HolidayOff() or not E.P().holidayAmbient end,
                },
                holidayNoCombat = {
                    type = "toggle", name = "Hide Particles in Combat", order = 6,
                    disabled = function() return HolidayOff() or not E.P().holidayAmbient end,
                },
            },
        },

        classHeader = { type = "header", name = "Class and Spec Themes", order = 3 },
        class = {
            type = "group", name = "Class and Spec Themes", order = 4, inline = true,
            args = {
                classStatus = {
                    type = "description", order = 0, fontSize = "medium",
                    name = function()
                        if classTheme then return "Current theme: |cffffd100" .. classTheme.label .. "|r" end
                        return "Turn this on to theme your glow after your class and spec. A holiday theme takes over while it's active."
                    end,
                },
                classEnabled = { type = "toggle", name = "Enable Class Theme", order = 1 },
                classUseSpec = {
                    type = "toggle", name = "Match My Spec", order = 2,
                    desc = "Frost Mages get ice shards, Fire gets flames, Shadow Priests go void purple, and so on. Updates when you switch specs.",
                    disabled = Off("classEnabled"),
                },
                classColor = { type = "toggle", name = "Recolor My Glow", order = 3, disabled = Off("classEnabled") },
                classTexture = { type = "toggle", name = "Swap My Glow Texture", order = 4, disabled = Off("classEnabled") },
                classAmbient = {
                    type = "toggle", name = "Class Particles", order = 5,
                    desc = "Runes for Death Knights, leaves for Druids, fel flames for Warlocks and Demon Hunters, and more.",
                    disabled = Off("classEnabled"),
                },
                classDensity = {
                    type = "range", name = "Particle Amount", order = 6, min = 0.25, max = 4, step = 0.25,
                    disabled = function() local p = E.P() return not p.classEnabled or not p.classAmbient end,
                },
                classNoCombat = {
                    type = "toggle", name = "Hide Particles in Combat", order = 7,
                    disabled = function() local p = E.P() return not p.classEnabled or not p.classAmbient end,
                },
            },
        },

        mouseoverHeader = { type = "header", name = "Mouseover Tint", order = 5 },
        mouseover = {
            type = "group", name = "Mouseover Tint", order = 6, inline = true,
            args = {
                mouseoverEnabled = {
                    type = "toggle", name = "Enable Mouseover Tint", order = 1,
                    desc = "Your glow shifts color when you hover over a unit: red for enemies, yellow for neutral, green for friendly.",
                },
                mouseoverStrength = {
                    type = "range", name = "Tint Strength", order = 2, min = 0.2, max = 1, step = 0.05,
                    disabled = Off("mouseoverEnabled"),
                },
                mouseoverHostileOn = { type = "toggle", name = "Enemies", order = 3, disabled = Off("mouseoverEnabled") },
                mouseoverHostile = {
                    type = "color", name = "Enemy Color", order = 4,
                    get = E.ColorGet, set = E.ColorSet, disabled = Off("mouseoverEnabled"),
                },
                mouseoverNeutralOn = { type = "toggle", name = "Neutral", order = 5, disabled = Off("mouseoverEnabled") },
                mouseoverNeutral = {
                    type = "color", name = "Neutral Color", order = 6,
                    get = E.ColorGet, set = E.ColorSet, disabled = Off("mouseoverEnabled"),
                },
                mouseoverFriendlyOn = { type = "toggle", name = "Friendly", order = 7, disabled = Off("mouseoverEnabled") },
                mouseoverFriendly = {
                    type = "color", name = "Friendly Color", order = 8,
                    get = E.ColorGet, set = E.ColorSet, disabled = Off("mouseoverEnabled"),
                },
                mouseoverNote = {
                    type = "description", order = 9,
                    name = "Note: inside dungeons and raids, Midnight can hide who a unit is from addons. When it does, the tint simply doesn't apply to that unit.",
                },
            },
        },
    },
}

local function PresetValues()
    local v = {}
    for _, pr in ipairs(PRESETS) do v[pr.id] = pr.name end
    return v
end

local function PresetSorting()
    local t = {}
    for _, pr in ipairs(PRESETS) do t[#t + 1] = pr.id end
    return t
end

local presetOptions = {
    name = "Presets and Sharing",
    type = "group",
    args = {
        presetHeader = { type = "header", name = "Presets", order = 1 },
        presetIntro = {
            type = "description", order = 2, fontSize = "medium",
            name = "One click looks to get you started. A preset replaces your settings on the main page and Wacky Effects. It leaves Celebrations, Themes, Games, Shake to Find, accessibility and performance settings alone.",
        },
        preset = {
            type = "select", name = "Preset", order = 3, width = 1.5,
            values = PresetValues, sorting = PresetSorting,
            get = function() return selectedPreset end,
            set = function(_, v) selectedPreset = v end,
        },
        presetApply = {
            type = "execute", name = "Apply Preset", order = 4,
            confirm = true,
            confirmText = "This replaces your current look. Save it first with a share string below if you want to keep it. Continue?",
            func = function() ApplyPreset(selectedPreset) end,
        },
        presetDesc = {
            type = "description", order = 5,
            name = function()
                for _, pr in ipairs(PRESETS) do
                    if pr.id == selectedPreset then return pr.desc end
                end
                return ""
            end,
        },

        shareHeader = { type = "header", name = "Share Your Look", order = 10 },
        shareIntro = {
            type = "description", order = 11, fontSize = "medium",
            name = "Copy your share string and post it anywhere. Anyone with CursorGlow can paste it below to get your exact look. It's also a handy backup before trying presets.",
        },
        exportString = {
            type = "input", name = "Your Share String", order = 12, width = "full", multiline = 4,
            desc = "Click in the box, press Ctrl+A to select it all, then Ctrl+C to copy.",
            get = function() return CursorGlow:ExportLook() end,
            set = function() end,
        },
        importString = {
            type = "input", name = "Paste a Share String", order = 13, width = "full", multiline = 4,
            desc = "Paste with Ctrl+V, then click Accept. This replaces your current look.",
            get = function() return "" end,
            set = function(_, v) CursorGlow:ImportLook(v) end,
        },
        importStatus = {
            type = "description", order = 14, fontSize = "medium",
            name = function() return importStatus end,
        },
    },
}

E.AddOptionsPage("CursorGlow Themes", "Themes", 20, themeOptions)
E.AddOptionsPage("CursorGlow Presets", "Presets and Sharing", 30, presetOptions)
