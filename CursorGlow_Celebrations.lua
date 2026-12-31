-- CursorGlow Celebrations
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Achievement Fireworks, Epic Loot Sparkle, Ready Check Pulse, Dance Party and
-- Drunk Cursor. Everything here is driven by game events and draws on the engine
-- overlay, so it still shows when Combat Only mode has the main glow hidden.
-- Every event payload is checked with E.Readable first, because Midnight can turn
-- chat and unit data into secret values inside instances.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local E = CursorGlow.engine
local S = CursorGlow.shared

local sin, cos, sqrt, min, max, floor, random = math.sin, math.cos, math.sqrt, math.min, math.max, math.floor, math.random
local TWO_PI = math.pi * 2
local UIParent = UIParent

E.AddDefaults({
    fwEnabled = true,
    fwAchievements = true,
    fwLevelUp = true,
    fwRockets = 4,
    fwScale = 1,
    fwRainbow = true,
    fwColor = { 1, 0.8, 0.3 },

    lootEnabled = true,
    lootMinQuality = 4,
    lootScale = 1,
    lootUseQualityColor = true,
    lootColor = { 1, 0.85, 0.3 },

    rcEnabled = true,
    rcIgnoreOwn = true,
    rcColor = { 1, 0.85, 0.2 },
    rcSize = 180,
    rcInterval = 0.6,

    danceEnabled = false,
    danceMaxTime = 30,
    danceParticles = true,

    drunkEnabled = false,
    drunkStrength = 1,
})

local QUALITY_COLORS = {
    [2] = { 0.12, 1, 0 },
    [3] = { 0, 0.44, 0.87 },
    [4] = { 0.64, 0.21, 0.93 },
    [5] = { 1, 0.5, 0 },
    [6] = { 0.9, 0.8, 0.5 },
    [7] = { 0, 0.8, 1 },
}

---------------------------------------------------------------------------
-- Achievement Fireworks
---------------------------------------------------------------------------

local pendingRockets = {}

local function Explode(rocket)
    local p = E.P()
    if not p then return end
    local scale = tonumber(p.fwScale) or 1
    local r, g, b = rocket.r, rocket.g, rocket.b
    local count = floor(36 * scale * (E.LowCPU() and 0.5 or 1))
    local sparkPath = E.TexturePath("cg_sparkle")
    local dotPath = E.TexturePath("cg_dot")

    local flash = E.Spawn(E.TexturePath("cg_ring"), rocket.x, rocket.y, 0.35, 10, r, g, b)
    if flash then
        flash.s1 = 130 * scale
        flash.a0, flash.fadeOut = 0.7, 0.1
    end

    for i = 1, count do
        local ang = (i / count) * TWO_PI + random() * 0.2
        local spd = (130 + random() * 130) * scale
        local pt = E.Spawn((i % 3 == 0) and sparkPath or dotPath, rocket.x, rocket.y,
            1.1 + random() * 0.7, 10 * scale, r, g, b)
        if not pt then break end
        -- A little white mixed in reads as hot sparks
        local w = random() * 0.35
        pt.r, pt.g, pt.b = r + (1 - r) * w, g + (1 - g) * w, b + (1 - b) * w
        pt.vx, pt.vy = cos(ang) * spd, sin(ang) * spd
        pt.grav, pt.drag = 140, 1.4
        pt.s1 = 3 * scale
        pt.fadeOut, pt.twinkle = 0.45, 0.45
    end
end

local function RocketTrail(pt, dt)
    pt.data = (pt.data or 0) + dt
    if pt.data >= 0.025 then
        pt.data = 0
        local s = E.Spawn(E.TexturePath("cg_dot"), pt.x, pt.y, 0.35, 7, 1, 0.85, 0.6)
        if s then
            s.vx, s.vy = (random() - 0.5) * 30, -20 - random() * 30
            s.s1 = 2
            s.twinkle = 0.3
        end
    end
end

local function LaunchRocket(x, y)
    local p = E.P()
    local scale = tonumber(p.fwScale) or 1
    local H = UIParent:GetHeight()
    local rise = (180 + random() * 140) * scale
    rise = max(min(rise, H - y - 40), 80)
    local grav = 520
    local vy = sqrt(2 * grav * rise)

    local r, g, b
    if p.fwRainbow then
        r, g, b = E.Pick(E.RAINBOW)
    else
        r, g, b = S.UnpackColor(p.fwColor, 1, 0.8, 0.3)
    end
    r, g, b = S.ResolveColor(r, g, b)

    local pt = E.Spawn(E.TexturePath("cg_dot"), x, y, vy / grav * 0.95, 12 * scale, 1, 0.95, 0.8)
    if not pt then return end
    pt.vx = (random() * 2 - 1) * 90 * scale
    pt.vy = vy
    pt.grav = grav
    pt.fadeOut = 1
    pt.onUpdate = RocketTrail
    pt.onDeath = function(rk)
        rk.r, rk.g, rk.b = r, g, b
        Explode(rk)
    end
end

function CursorGlow:CelebrateFireworks()
    local p = E.P()
    if not p or not E.Allowed() then return end
    local x, y = E.Cursor()
    local n = floor(S.Clamp(p.fwRockets or 4, 1, 10))
    local now = GetTime()
    for i = 1, n do
        pendingRockets[#pendingRockets + 1] = { t = now + (i - 1) * 0.18, x = x + (random() * 2 - 1) * 20, y = y }
    end
    E.Wake()
end

E.AddTicker(function(dt, now)
    local n = #pendingRockets
    if n == 0 then return false end
    if not E.Allowed() then wipe(pendingRockets) return false end
    for i = n, 1, -1 do
        local r = pendingRockets[i]
        if now >= r.t then
            table.remove(pendingRockets, i)
            LaunchRocket(r.x, r.y)
        end
    end
    return #pendingRockets > 0
end)

---------------------------------------------------------------------------
-- Epic Loot Sparkle
---------------------------------------------------------------------------

function CursorGlow:CelebrateLoot(quality)
    local p = E.P()
    if not p or not E.Allowed() then return end
    quality = quality or 4
    local scale = tonumber(p.lootScale) or 1
    local r, g, b
    if p.lootUseQualityColor and QUALITY_COLORS[quality] then
        local c = QUALITY_COLORS[quality]
        r, g, b = c[1], c[2], c[3]
    else
        r, g, b = S.UnpackColor(p.lootColor, 1, 0.85, 0.3)
    end
    r, g, b = S.ResolveColor(r, g, b)

    local x, y = E.Cursor()
    local ring = E.Spawn(E.TexturePath("cg_ring"), x, y, 0.6, 20, r, g, b)
    if ring then
        ring.s1 = 160 * scale
        ring.a0, ring.fadeOut = 0.8, 0.2
    end

    local count = floor(34 * scale * (E.LowCPU() and 0.5 or 1))
    local spark = E.TexturePath("cg_sparkle")
    for i = 1, count do
        local pt = E.Spawn(spark, x + (random() * 2 - 1) * 70 * scale, y + (40 + random() * 70) * scale,
            1.4 + random() * 0.8, (8 + random() * 8) * scale, r, g, b)
        if not pt then break end
        -- Every fourth one is gold so even blue and purple showers glitter
        if i % 4 == 0 then pt.r, pt.g, pt.b = S.ResolveColor(1, 0.85, 0.35) end
        pt.vx = (random() * 2 - 1) * 25
        pt.vy = -30 - random() * 60
        pt.grav = 120
        pt.fadeIn, pt.fadeOut, pt.twinkle = 0.15, 0.5, 0.5
        pt.spin = (random() * 2 - 1) * 4
    end
end

-- Turns "You receive loot: %s." into a Lua pattern
local selfLootPatterns
local function BuildLootPatterns()
    selfLootPatterns = {}
    local names = {
        "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE",
        "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE",
        "LOOT_ITEM_BONUS_ROLL_SELF", "LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE",
        "LOOT_ITEM_CREATED_SELF", "LOOT_ITEM_CREATED_SELF_MULTIPLE",
    }
    for _, name in ipairs(names) do
        local fmt = _G[name]
        if type(fmt) == "string" then
            -- Escape magic characters, then turn %s and %d into captures
            local pat = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
            pat = pat:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)")
            selfLootPatterns[#selfLootPatterns + 1] = "^" .. pat .. "$"
        end
    end
end

local function ItemQuality(link)
    if C_Item and C_Item.GetItemQualityByID then
        local ok, q = pcall(C_Item.GetItemQualityByID, link)
        if ok and type(q) == "number" then return q end
    end
    if GetItemInfo then
        local ok, _, _, q = pcall(GetItemInfo, link)
        if ok and type(q) == "number" then return q end
    end
    -- Newer links carry the quality as |cnIQ4:
    local q = link:match("|cnIQ(%d+)")
    return q and tonumber(q) or nil
end

local lastLootTime = 0

local function OnLootMessage(msg)
    local p = E.P()
    if not (p and p.lootEnabled and E.Readable(msg) and type(msg) == "string") then return end
    if not selfLootPatterns then BuildLootPatterns() end
    local mine = false
    for i = 1, #selfLootPatterns do
        if msg:match(selfLootPatterns[i]) then
            mine = true
            break
        end
    end
    if not mine then return end
    local link = msg:match("|c.-|Hitem:.-|h.-|h|r") or msg:match("|Hitem:.-|h.-|h")
    if not link then return end
    local quality = ItemQuality(link)
    if not quality or quality < (tonumber(p.lootMinQuality) or 4) then return end
    -- Several pieces at once only get one shower
    local now = GetTime()
    if now - lastLootTime < 1 then return end
    lastLootTime = now
    CursorGlow:CelebrateLoot(quality)
end

---------------------------------------------------------------------------
-- Ready Check Pulse
---------------------------------------------------------------------------

local rc = { active = false, ends = 0, acc = 0 }

function CursorGlow:StartReadyCheckPulse(seconds)
    local p = E.P()
    if not p or not E.Allowed() then return end
    rc.active = true
    rc.ends = GetTime() + (tonumber(seconds) or 35)
    rc.acc = 99
    E.Wake()
end

function CursorGlow:StopReadyCheckPulse()
    rc.active = false
end

E.AddTicker(function(dt, now)
    if not rc.active then return false end
    local p = E.P()
    if not p or not p.rcEnabled or not E.Allowed() or now >= rc.ends then
        rc.active = false
        return false
    end
    rc.acc = rc.acc + dt
    local interval = max(tonumber(p.rcInterval) or 0.6, 0.2)
    if rc.acc >= interval then
        rc.acc = 0
        local x, y = E.Cursor()
        local r, g, b = S.ResolveColor(S.UnpackColor(p.rcColor, 1, 0.85, 0.2))
        local ring = E.Spawn(E.TexturePath("cg_ring"), x, y, 0.9, 18, r, g, b)
        if ring then
            ring.s1 = tonumber(p.rcSize) or 180
            ring.a0, ring.fadeOut = 0.95, 0.25
        end
        local dot = E.Spawn(E.TexturePath("cg_dot"), x, y, interval, 70, r, g, b)
        if dot then
            dot.s1 = 30
            dot.a0, dot.fadeOut = 0.8, 0.3
        end
    end
    return true
end)

local function IsMe(unit)
    if not E.Readable(unit) then return false end
    if unit == "player" then return true end
    if UnitIsUnit then
        local ok, same = pcall(UnitIsUnit, unit, "player")
        if ok and E.Readable(same) and same then return true end
    end
    return false
end

---------------------------------------------------------------------------
-- Dance Party
---------------------------------------------------------------------------

local dance = { active = false, ends = 0, acc = 0 }
local DANCE_EMITS = { "cg_note", "cg_sparkle", "cg_note", "cg_heart" }

function CursorGlow:StartDanceParty()
    local p = E.P()
    if not p or not E.Allowed() then return end
    dance.active = true
    dance.ends = GetTime() + max(tonumber(p.danceMaxTime) or 30, 3)
    E.Wake()
end

function CursorGlow:StopDanceParty()
    dance.active = false
end

function CursorGlow:IsDancing()
    return dance.active
end

E.AddColorProvider(100, function(now)
    if not dance.active then return nil end
    return S.HSVtoRGB((now * 0.8) % 1, 1, 1)
end)

E.AddTicker(function(dt, now)
    if not dance.active then return false end
    local p = E.P()
    if not p or not p.danceEnabled or now >= dance.ends or not E.Allowed() then
        dance.active = false
        return false
    end
    if p.danceParticles then
        dance.acc = dance.acc + dt
        local step = E.LowCPU() and 0.16 or 0.08
        while dance.acc >= step do
            dance.acc = dance.acc - step
            local x, y = E.Cursor()
            local r, g, b = S.ResolveColor(S.HSVtoRGB(random(), 0.9, 1))
            local key = DANCE_EMITS[random(1, #DANCE_EMITS)]
            local pt = E.Spawn(E.TexturePath(key), x, y, 1.2, 16, r, g, b)
            if pt then
                local ang = random() * TWO_PI
                local spd = 70 + random() * 80
                pt.vx, pt.vy = cos(ang) * spd, sin(ang) * spd + 30
                pt.drag = 1.5
                pt.s0, pt.s1 = 8, 18
                pt.spin = (random() * 2 - 1) * 3
                pt.fadeIn, pt.fadeOut = 0.1, 0.5
            end
        end
    end
    return true
end)

local function OnEmote(token)
    if type(token) ~= "string" then return end
    local p = E.P()
    if not p or not p.danceEnabled then return end
    if token:upper() == "DANCE" then
        CursorGlow:StartDanceParty()
    end
end

-- DoEmote was deprecated in 12.0 in favor of C_ChatInfo.PerformEmote. Hook both so
-- /dance is caught whichever one the chat frame ends up calling.
if type(DoEmote) == "function" then
    hooksecurefunc("DoEmote", OnEmote)
end
if C_ChatInfo and type(C_ChatInfo.PerformEmote) == "function" then
    hooksecurefunc(C_ChatInfo, "PerformEmote", OnEmote)
end

---------------------------------------------------------------------------
-- Drunk Cursor
---------------------------------------------------------------------------

local drunk = { level = 0, amp = 0, x = nil, y = nil, vx = 0, vy = 0 }
local drunkMessages

local function BuildDrunkMessages()
    drunkMessages = {}
    -- SELF1 is sobering up, 2 to 4 are tipsy, drunk and smashed
    for _, prefix in ipairs({ "DRUNK_MESSAGE_SELF", "DRUNK_MESSAGE_ITEM_SELF" }) do
        for i = 1, 4 do
            local msg = _G[prefix .. i]
            if type(msg) == "string" then
                -- Item versions say what you drank, so only match the part before the %s
                local key = msg:match("^(.-)%%s") or msg
                drunkMessages[#drunkMessages + 1] = { text = key, level = i - 1, exact = not msg:find("%%s") }
            end
        end
    end
end

local function DrunkLevelFromMessage(msg)
    if not drunkMessages then BuildDrunkMessages() end
    for _, m in ipairs(drunkMessages) do
        if m.text ~= "" then
            if (m.exact and msg == m.text) or (not m.exact and msg:sub(1, #m.text) == m.text) then
                return m.level
            end
        end
    end
    return nil
end

function CursorGlow:SetDrunkLevel(level)
    drunk.level = S.Clamp(level or 0, 0, 3)
end

function CursorGlow:GetDrunkLevel()
    return drunk.level
end

E.AddPositionProvider(10, function(x, y, dt, now)
    local p = E.P()
    if not p or not p.drunkEnabled then
        drunk.level, drunk.amp, drunk.x = 0, 0, nil
        return x, y
    end
    local target = drunk.level * (tonumber(p.drunkStrength) or 1)
    drunk.amp = drunk.amp + (target - drunk.amp) * min(dt * 1.5, 1)
    if drunk.amp < 0.01 and drunk.level == 0 then
        drunk.amp, drunk.x = 0, nil
        return x, y
    end

    -- Laggy: a sloppy spring that gets looser the drunker you are
    if not drunk.x then drunk.x, drunk.y, drunk.vx, drunk.vy = x, y, 0, 0 end
    local k = 220 / (1 + drunk.amp * 1.5)
    local damping = 2 * sqrt(k) * 0.55
    local remaining = min(dt, 0.25)
    while remaining > 0 do
        local h = min(remaining, 1 / 120)
        drunk.vx = drunk.vx + (k * (x - drunk.x) - damping * drunk.vx) * h
        drunk.vy = drunk.vy + (k * (y - drunk.y) - damping * drunk.vy) * h
        drunk.x = drunk.x + drunk.vx * h
        drunk.y = drunk.y + drunk.vy * h
        remaining = remaining - h
    end

    -- Wobbly: two out of step sine waves so it never quite repeats
    local a = drunk.amp * 9
    local wx = sin(now * 1.7) * a + sin(now * 3.1 + 1) * a * 0.4
    local wy = sin(now * 1.3 + 2) * a * 0.7 + cos(now * 2.6) * a * 0.3
    -- Blend from the real cursor so turning the effect on never snaps
    local blend = min(drunk.amp, 1)
    return x + (drunk.x - x) * blend + wx, y + (drunk.y - y) * blend + wy
end)

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("ACHIEVEMENT_EARNED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("CHAT_MSG_LOOT")
ev:RegisterEvent("CHAT_MSG_SYSTEM")
ev:RegisterEvent("READY_CHECK")
ev:RegisterEvent("READY_CHECK_CONFIRM")
ev:RegisterEvent("READY_CHECK_FINISHED")
ev:RegisterEvent("PLAYER_STARTED_MOVING")
ev:SetScript("OnEvent", function(_, event, a1, a2)
    local p = E.P()
    if not p then return end

    if event == "ACHIEVEMENT_EARNED" then
        if p.fwEnabled and p.fwAchievements then CursorGlow:CelebrateFireworks() end
    elseif event == "PLAYER_LEVEL_UP" then
        if p.fwEnabled and p.fwLevelUp then CursorGlow:CelebrateFireworks() end
    elseif event == "CHAT_MSG_LOOT" then
        OnLootMessage(a1)
    elseif event == "CHAT_MSG_SYSTEM" then
        if p.drunkEnabled and E.Readable(a1) and type(a1) == "string" then
            local level = DrunkLevelFromMessage(a1)
            if level then CursorGlow:SetDrunkLevel(level) end
        end
    elseif event == "READY_CHECK" then
        if not p.rcEnabled then return end
        -- Whoever starts the check is already marked ready
        if p.rcIgnoreOwn and E.Readable(a1) and a1 == UnitName("player") then return end
        CursorGlow:StartReadyCheckPulse(E.Readable(a2) and a2 or 35)
    elseif event == "READY_CHECK_CONFIRM" then
        if IsMe(a1) then CursorGlow:StopReadyCheckPulse() end
    elseif event == "READY_CHECK_FINISHED" then
        CursorGlow:StopReadyCheckPulse()
    elseif event == "PLAYER_STARTED_MOVING" then
        if dance.active then CursorGlow:StopDanceParty() end
    end
end)

E.OnRefresh(function()
    local p = E.P()
    if not p.rcEnabled then rc.active = false end
    if not p.danceEnabled then dance.active = false end
    if not p.drunkEnabled then drunk.level = 0 end
end)

E.OnInit(function(self)
    self:RegisterChatCommand("cgdisco", function()
        local p = E.P()
        if dance.active then
            CursorGlow:StopDanceParty()
        elseif p.danceEnabled then
            CursorGlow:StartDanceParty()
        else
            self:Print("Dance Party is turned off. Turn it on under CursorGlow > Celebrations.")
        end
    end)
end)

---------------------------------------------------------------------------
-- Options: CursorGlow > Celebrations
---------------------------------------------------------------------------

local Off = E.Off

local options = {
    name = "Celebrations",
    type = "group",
    get = E.Get,
    set = E.Set,
    args = {
        intro = {
            type = "description", order = 0, fontSize = "medium",
            name = "Effects that go off when something happens in game. These still show when Combat Only mode has your glow hidden, and the Test buttons let you preview each one.",
        },

        fwHeader = { type = "header", name = "Achievement Fireworks", order = 1 },
        fw = {
            type = "group", name = "Achievement Fireworks", order = 2, inline = true,
            args = {
                fwEnabled = {
                    type = "toggle", name = "Enable Fireworks", order = 1,
                    desc = "Rockets launch from your cursor and burst in the air.",
                },
                fwAchievements = { type = "toggle", name = "On Achievements", order = 2, disabled = Off("fwEnabled") },
                fwLevelUp = { type = "toggle", name = "On Level Up", order = 3, disabled = Off("fwEnabled") },
                fwRockets = {
                    type = "range", name = "Rockets", order = 4, min = 1, max = 10, step = 1,
                    disabled = Off("fwEnabled"),
                },
                fwScale = {
                    type = "range", name = "Size", order = 5, min = 0.5, max = 2, step = 0.1,
                    disabled = Off("fwEnabled"),
                },
                fwRainbow = {
                    type = "toggle", name = "Random Colors", order = 6,
                    desc = "Each rocket picks its own color. Turn off to use one color.",
                    disabled = Off("fwEnabled"),
                },
                fwColor = {
                    type = "color", name = "Firework Color", order = 7,
                    get = E.ColorGet, set = E.ColorSet,
                    disabled = function() local p = E.P() return not p.fwEnabled or p.fwRainbow end,
                },
                fwTest = {
                    type = "execute", name = "Test Fireworks", order = 8,
                    func = function() CursorGlow:CelebrateFireworks() end,
                },
            },
        },

        lootHeader = { type = "header", name = "Epic Loot Sparkle", order = 3 },
        loot = {
            type = "group", name = "Epic Loot Sparkle", order = 4, inline = true,
            args = {
                lootEnabled = {
                    type = "toggle", name = "Enable Loot Sparkle", order = 1,
                    desc = "A shower of sparkles when you loot something good.",
                },
                lootMinQuality = {
                    type = "select", name = "Minimum Quality", order = 2,
                    values = { [3] = "Rare", [4] = "Epic", [5] = "Legendary" },
                    sorting = { 3, 4, 5 },
                    disabled = Off("lootEnabled"),
                },
                lootScale = {
                    type = "range", name = "Size", order = 3, min = 0.5, max = 2, step = 0.1,
                    disabled = Off("lootEnabled"),
                },
                lootUseQualityColor = {
                    type = "toggle", name = "Use Item Quality Color", order = 4,
                    desc = "Blue for rare, purple for epic, orange for legendary.",
                    disabled = Off("lootEnabled"),
                },
                lootColor = {
                    type = "color", name = "Sparkle Color", order = 5,
                    get = E.ColorGet, set = E.ColorSet,
                    disabled = function() local p = E.P() return not p.lootEnabled or p.lootUseQualityColor end,
                },
                lootTest = {
                    type = "execute", name = "Test Loot Sparkle", order = 6,
                    func = function() CursorGlow:CelebrateLoot(4) end,
                },
                lootNote = {
                    type = "description", order = 7,
                    name = "Note: inside dungeons and raids, Midnight can hide loot messages from addons during some fights. When that happens the sparkle simply skips that item.",
                },
            },
        },

        rcHeader = { type = "header", name = "Ready Check Pulse", order = 5 },
        rc = {
            type = "group", name = "Ready Check Pulse", order = 6, inline = true,
            args = {
                rcEnabled = {
                    type = "toggle", name = "Enable Ready Check Pulse", order = 1,
                    desc = "Rings pulse out from your cursor during a ready check until you answer it.",
                },
                rcIgnoreOwn = {
                    type = "toggle", name = "Skip My Own Checks", order = 2,
                    desc = "No pulse when you started the ready check yourself.",
                    disabled = Off("rcEnabled"),
                },
                rcColor = {
                    type = "color", name = "Pulse Color", order = 3,
                    get = E.ColorGet, set = E.ColorSet, disabled = Off("rcEnabled"),
                },
                rcSize = {
                    type = "range", name = "Ring Size", order = 4, min = 60, max = 400, step = 10,
                    disabled = Off("rcEnabled"),
                },
                rcInterval = {
                    type = "range", name = "Seconds Between Pulses", order = 5, min = 0.2, max = 2, step = 0.1,
                    disabled = Off("rcEnabled"),
                },
                rcTest = {
                    type = "execute", name = "Test Pulse (5 sec)", order = 6,
                    func = function() CursorGlow:StartReadyCheckPulse(5) end,
                },
            },
        },

        danceHeader = { type = "header", name = "Dance Party", order = 7 },
        dance = {
            type = "group", name = "Dance Party", order = 8, inline = true,
            args = {
                danceEnabled = {
                    type = "toggle", name = "Enable Dance Party", order = 1,
                    desc = "Type /dance and your glow goes disco: rainbow colors and flying music notes until you move. You can also start it any time with /cgdisco.",
                },
                danceMaxTime = {
                    type = "range", name = "Max Length (s)", order = 2, min = 5, max = 120, step = 5,
                    desc = "The party ends when you start moving, or after this long.",
                    disabled = Off("danceEnabled"),
                },
                danceParticles = {
                    type = "toggle", name = "Music Notes", order = 3,
                    disabled = Off("danceEnabled"),
                },
                danceTest = {
                    type = "execute", name = "Start or Stop", order = 4,
                    disabled = Off("danceEnabled"),
                    func = function()
                        if dance.active then CursorGlow:StopDanceParty() else CursorGlow:StartDanceParty() end
                    end,
                },
            },
        },

        drunkHeader = { type = "header", name = "Drunk Cursor", order = 9 },
        drunk = {
            type = "group", name = "Drunk Cursor", order = 10, inline = true,
            args = {
                drunkEnabled = {
                    type = "toggle", name = "Enable Drunk Cursor", order = 1,
                    desc = "When the game says you feel tipsy, your glow starts to wobble and lag behind. It gets worse the drunker you are and settles down when you sober up. Your real cursor is never affected.",
                },
                drunkStrength = {
                    type = "range", name = "Strength", order = 2, min = 0.25, max = 3, step = 0.25,
                    disabled = Off("drunkEnabled"),
                },
                drunkTest = {
                    type = "execute", name = "Test: Drink One More", order = 3,
                    desc = "Steps through tipsy, drunk, smashed, then sober.",
                    disabled = Off("drunkEnabled"),
                    func = function()
                        CursorGlow:SetDrunkLevel((drunk.level + 1) % 4)
                        local names = { [0] = "sober", "tipsy", "drunk", "completely smashed" }
                        CursorGlow:Print("Glow is now " .. names[drunk.level] .. ".")
                    end,
                },
            },
        },
    },
}

E.AddOptionsPage("CursorGlow Celebrations", "Celebrations", 10, options)
