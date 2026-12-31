-- CursorGlow Effects Engine
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Shared by the Celebrations, Themes and Games modules:
--   * an overlay frame on UIParent that stays visible even when Combat Only mode
--     hides the main glow, so ready checks and fireworks still show
--   * a capped particle pool with a self stopping update loop
--   * arbitration for color, texture and position overrides, so Dance Party,
--     Mouseover Tint, Holiday and Class Themes and Drunk Cursor never fight
--   * the new tintable textures, added to every texture dropdown
--
-- Load order in the TOC: CursorGlow.lua, CursorGlow_Wacky.lua, then this file,
-- then CursorGlow_Celebrations.lua, CursorGlow_Themes.lua, CursorGlow_Games.lua.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local S = CursorGlow.shared

local sqrt, min, max = math.sqrt, math.min, math.max
local UIParent = UIParent
local GetCursorPosition, GetTime = GetCursorPosition, GetTime

local E = {}
CursorGlow.engine = E

local POOL_CAP     = 450
local LOW_CPU_CAP  = 200
local TEXTURE_DIR  = "Interface\\Addons\\CursorGlow\\Textures\\"

---------------------------------------------------------------------------
-- New textures
---------------------------------------------------------------------------

local NEW_TEXTURES = {
    { key = "cg_heart",   file = "Heart",   name = "Heart" },
    { key = "cg_bat",     file = "Bat",     name = "Bat" },
    { key = "cg_leaf",    file = "Leaf",    name = "Leaf" },
    { key = "cg_flame",   file = "Flame",   name = "Flame" },
    { key = "cg_sparkle", file = "Sparkle", name = "Sparkle" },
    { key = "cg_dot",     file = "Dot",     name = "Soft Dot" },
    { key = "cg_note",    file = "Note",    name = "Music Note" },
    { key = "cg_egg",     file = "Egg",     name = "Egg" },
    { key = "cg_shard",   file = "Shard",   name = "Ice Shard" },
    { key = "cg_rune",    file = "Rune",    name = "Rune" },
    { key = "cg_arrow",   file = "Arrow",   name = "Arrow" },
    { key = "cg_ring",    file = "Ring",    name = "Clean Ring" },
}

for _, t in ipairs(NEW_TEXTURES) do
    if not S.textureOptions[t.key] then
        S.textureOptions[t.key] = TEXTURE_DIR .. t.file .. ".png"
        S.textureValues[t.key] = t.name
        S.orderedKeys[#S.orderedKeys + 1] = t.key
    end
end

function E.TexturePath(key, fallback)
    return S.textureOptions[key] or S.textureOptions[fallback or "cg_dot"] or S.textureOptions["ring14"]
end

---------------------------------------------------------------------------
-- Defaults and option pages helpers
---------------------------------------------------------------------------

-- Keys added by modules. Presets leave these alone, share strings include them.
E.moduleKeys = {}

function E.AddDefaults(tbl)
    local target = S.defaults.profile
    for k, v in pairs(tbl) do
        if target[k] == nil then target[k] = v end
        E.moduleKeys[k] = true
    end
end

function E.AddOptionsPage(id, title, order, options)
    local pages = CursorGlow.extraOptionPages
    pages[#pages + 1] = { id = id, title = title, order = order, options = options }
end

function E.OnRefresh(fn)
    local list = CursorGlow.refreshHooks
    list[#list + 1] = fn
end

function E.OnInit(fn)
    local list = CursorGlow.initHooks
    list[#list + 1] = fn
end

function E.P()
    return CursorGlow.db and CursorGlow.db.profile
end

-- The main visibility decision includes combat mode and the settings preview.
function E.Allowed()
    local p = E.P()
    if not p then return false end
    return CursorGlow.effectsActive == true and p.operationMode ~= "disabled" and not CursorGlow._tempDisabled
end

function E.LowCPU()
    return S.IsLowCPU and S.IsLowCPU() or false
end

-- Where effects should appear: the real mouse, or the settings window's preview
-- cursor while it is running
function E.Cursor()
    local preview = CursorGlow.PreviewCursor
    if preview then
        local x, y = preview()
        if x then return x, y end
    end
    local scale = UIParent:GetEffectiveScale()
    local x, y = GetCursorPosition()
    return x / scale, y / scale
end

-- Always the real mouse (custom cursor icon, Ink Mode, Snake)
function E.RealCursor()
    local scale = UIParent:GetEffectiveScale()
    local x, y = GetCursorPosition()
    return x / scale, y / scale
end

-- Midnight can hand addons "secret" values inside instances. Anything that came from
-- an event payload or a unit API goes through this before it is compared or used.
local issecretvalue = issecretvalue
function E.Readable(v)
    if v == nil then return false end
    if issecretvalue and issecretvalue(v) then return false end
    return true
end

function E.NotifyAll()
    local reg = LibStub("AceConfigRegistry-3.0", true)
    if not reg then return end
    reg:NotifyChange("CursorGlow")
    reg:NotifyChange("CursorGlow Wacky")
    for _, page in ipairs(CursorGlow.extraOptionPages) do
        reg:NotifyChange(page.id)
    end
end

-- Shared option table helpers. Every module page stores straight into the profile.
function E.ColorGet(info)
    return S.UnpackColor(E.P()[info[#info]], 1, 1, 1)
end

function E.ColorSet(info, r, g, b)
    E.P()[info[#info]] = { r, g, b }
    if CursorGlow.ApplySettings then CursorGlow:ApplySettings() end
end

function E.Off(key)
    return function() return not E.P()[key] end
end

function E.Get(info)
    return E.P()[info[#info]]
end

function E.Set(info, value)
    E.P()[info[#info]] = value
    CursorGlow:ApplySettings()
end

---------------------------------------------------------------------------
-- Overlay frame
---------------------------------------------------------------------------

local overlay = CreateFrame("Frame", nil, UIParent)
overlay:SetFrameStrata("TOOLTIP")
overlay:SetFrameLevel(50)
overlay:SetAllPoints(UIParent)
overlay:EnableMouse(false)
E.frame = overlay

function E.NewTexture(layer)
    local t = overlay:CreateTexture(nil, layer or "ARTWORK")
    t:SetBlendMode("ADD")
    t:Hide()
    return t
end

function E.SetTex(tex, path, desaturate)
    if desaturate == nil then desaturate = true end
    if tex.cgPath ~= path then
        tex:SetTexture(path)
        tex.cgPath = path
        tex.cgDesat = nil
    end
    if tex.cgDesat ~= desaturate then
        tex:SetDesaturated(desaturate)
        tex.cgDesat = desaturate
    end
end

function E.Place(tex, x, y, w, h, r, g, b, a)
    if a <= 0 or w <= 0 or h <= 0 then
        if tex:IsShown() then tex:Hide() end
        return
    end
    tex:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
    tex:SetSize(w, h)
    tex:SetVertexColor(r, g, b, 1)
    tex:SetAlpha(min(a, 1))
    if not tex:IsShown() then tex:Show() end
end

---------------------------------------------------------------------------
-- Particle pool
-- A particle is a plain table. Fields the update loop understands:
--   x, y, vx, vy       position and velocity (UI units, per second)
--   grav               downward acceleration
--   drag               velocity loss per second (0 to about 6)
--   life               seconds
--   s0, s1             size at birth and at death
--   a0                 peak alpha
--   fadeIn             seconds to fade in
--   fadeOut            fraction of life (0 to 1) where the fade out starts
--   twinkle            0 to 1, random sparkle flicker
--   spin               radians per second (rotation only when set)
--   r, g, b            color
--   onUpdate(pt, dt)   optional, return false to kill early
--   onDeath(pt)        optional, called when the particle dies of old age
---------------------------------------------------------------------------

local live, liveCount = {}, 0
local free, freeCount = {}, 0
local created = 0

local function Cap()
    return E.LowCPU() and LOW_CPU_CAP or POOL_CAP
end

function E.Spawn(path, x, y, life, size, r, g, b)
    if liveCount >= Cap() then return nil end
    local pt
    if freeCount > 0 then
        pt = free[freeCount]
        free[freeCount] = nil
        freeCount = freeCount - 1
    else
        if created >= POOL_CAP then return nil end
        created = created + 1
        pt = { tex = E.NewTexture("ARTWORK") }
    end
    pt.x, pt.y, pt.vx, pt.vy = x, y, 0, 0
    pt.grav, pt.drag = 0, 0
    pt.age, pt.life = 0, max(life or 1, 0.05)
    pt.s0, pt.s1 = size or 10, size or 10
    pt.a0, pt.fadeIn, pt.fadeOut, pt.twinkle = 1, 0, 0.6, 0
    pt.spin, pt.rot = nil, 0
    pt.r, pt.g, pt.b = r or 1, g or 1, b or 1
    pt.onUpdate, pt.onDeath = nil, nil
    pt.data = nil
    E.SetTex(pt.tex, path, true)
    pt.tex:SetRotation(0)
    liveCount = liveCount + 1
    live[liveCount] = pt
    E.Wake()
    return pt
end

local function KillAt(i, natural)
    local pt = live[i]
    pt.tex:Hide()
    live[i] = live[liveCount]
    live[liveCount] = nil
    liveCount = liveCount - 1
    freeCount = freeCount + 1
    free[freeCount] = pt
    if natural and pt.onDeath then
        local fn = pt.onDeath
        pt.onDeath = nil
        fn(pt)
    end
end

function E.KillWhere(test)
    for i = liveCount, 1, -1 do
        if test(live[i]) then KillAt(i, false) end
    end
end

function E.KillAll()
    for i = liveCount, 1, -1 do KillAt(i, false) end
end

function E.LiveCount()
    return liveCount
end

local random = math.random

local function UpdateParticles(dt)
    for i = liveCount, 1, -1 do
        local pt = live[i]
        local age = pt.age + dt
        pt.age = age
        local t = age / pt.life
        if t >= 1 then
            KillAt(i, true)
        elseif pt.onUpdate and pt.onUpdate(pt, dt) == false then
            KillAt(i, false)
        else
            if pt.drag > 0 then
                local k = max(1 - pt.drag * dt, 0)
                pt.vx, pt.vy = pt.vx * k, pt.vy * k
            end
            pt.vy = pt.vy - pt.grav * dt
            pt.x = pt.x + pt.vx * dt
            pt.y = pt.y + pt.vy * dt

            local a = pt.a0
            if pt.fadeIn > 0 and age < pt.fadeIn then a = a * age / pt.fadeIn end
            local fo = pt.fadeOut
            if t > fo then a = a * (1 - (t - fo) / (1 - fo)) end
            if pt.twinkle > 0 then a = a * (1 - pt.twinkle * random()) end

            local s = pt.s0 + (pt.s1 - pt.s0) * t
            if pt.spin then
                pt.rot = pt.rot + pt.spin * dt
                pt.tex:SetRotation(pt.rot)
            end
            E.Place(pt.tex, pt.x, pt.y, s, s, pt.r, pt.g, pt.b, a)
        end
    end
end

---------------------------------------------------------------------------
-- Tickers and the update loop
-- A ticker is fn(dt, now) that returns true while it still has work to do.
-- The loop switches itself off when no ticker is busy and no particle is alive,
-- so this file costs nothing while nothing is happening.
---------------------------------------------------------------------------

local tickers, interactive = {}, {}
local running, elapsed = false, 0
local active, index, updates = {}, {}, {}

function E.AddTicker(fn)
    tickers[#tickers + 1] = fn
end

-- Ink input and Snake run at render speed even when decorations are throttled.
function E.AddInteractiveTicker(fn)
    interactive[#interactive + 1] = fn
end

-- A new click can restart an effect before its previous animation ends.
-- Keep one entry per frame and remove completed entries by swapping the last.
function E.Animate(f, update)
    if not index[f] then
        local n = #active + 1
        index[f], active[n], updates[n] = n, f, update
    end
    f:Show()
    if not running then E.Wake() end
end

local function Remove(i)
    local n = #active
    index[active[i]] = nil
    if i ~= n then
        active[i], updates[i] = active[n], updates[n]
        index[active[i]] = i
    end
    active[n], updates[n] = nil, nil
end

local function Sleep()
    running, elapsed = false, 0
    overlay:SetScript("OnUpdate", nil)
end

function E.Suspend()
    E.KillAll()
    for i = #active, 1, -1 do
        active[i]:Hide()
        Remove(i)
    end
    -- Give stateful tickers a cleanup pass, including pending celebrations.
    for i = 1, #tickers do tickers[i](0, GetTime()) end
    if E.SuspendInk then E.SuspendInk() end
    Sleep()
    if E.SnakeRunning and E.SnakeRunning() then E.Wake() end
end

local function OnUpdate(_, dt)
    dt = min(max(dt, 0.0001), 0.1)
    local now = GetTime()
    local busy = false
    for i = 1, #interactive do
        if interactive[i](dt, now) then busy = true end
    end
    elapsed = elapsed + dt
    local low = E.LowCPU()
    -- Cap the interval at 50 ms so even short click effects animate.
    if low and elapsed + 1e-7 < min(E.P().lowCPUUpdateInterval / 1000, 0.05) then return end
    dt, elapsed = min(elapsed, 0.1), 0
    local stats = CursorGlow.perf
    if stats then
        stats.effects = stats.effects + 1
        stats.peak = max(stats.peak, #active + liveCount)
    end
    for i = #active, 1, -1 do
        local f = active[i]
        if f:IsShown() then updates[i](f, dt) end
        if not f:IsShown() then Remove(i) end
    end
    for i = 1, #tickers do
        if tickers[i](dt, now) then busy = true end
    end
    if low then
        while liveCount > LOW_CPU_CAP do KillAt(liveCount, false) end
    end
    if liveCount > 0 then UpdateParticles(dt) end
    if not busy and liveCount == 0 and #active == 0 then Sleep() end
end

function E.Wake()
    if running then return end
    running = true
    overlay:SetScript("OnUpdate", OnUpdate)
end

-- Session-only counters. No profiling CVars or persistent timers.
function E.PerfReport()
    local s = CursorGlow.perf
    if not s then return "Diagnostics off. Use /cgperf on to start counting." end
    local duration = max(GetTime() - s.start, 0.01)
    return ("%.1fs | Glow %.1f/s | Effects %.1f/s | Click, sparkle and engine particles %d (peak %d) | Settings refreshes %d | Effects loop %s"):format(
        duration, s.glow / duration, s.effects / duration, #active + liveCount,
        s.peak, s.refresh, running and "running" or "asleep")
end

function E.Diagnostics(command)
    command = strtrim((command or ""):lower())
    if command == "on" or command == "reset" then
        CursorGlow.perf = { start = GetTime(), glow = 0, effects = 0, peak = 0, refresh = 0 }
    elseif command == "off" then
        CursorGlow.perf = nil
    end
    CursorGlow:Print(E.PerfReport())
end

E.OnInit(function(self) self:RegisterChatCommand("cgperf", E.Diagnostics) end)

---------------------------------------------------------------------------
-- Override arbitration
-- Color providers run as a chain from lowest priority up: each gets the color so far
-- and returns a new color, or nil to leave it alone. So a theme sets the base color,
-- Mouseover Tint blends over it, and Dance Party overrides everything.
-- Texture providers are tried from highest priority down and the first answer wins.
---------------------------------------------------------------------------

local colorProviders, textureProviders, positionProviders = {}, {}, {}

local function Insert(list, priority, fn, ascending)
    list[#list + 1] = { priority = priority, fn = fn }
    table.sort(list, function(a, b)
        if ascending then return a.priority < b.priority end
        return a.priority > b.priority
    end)
end

function E.AddColorProvider(priority, fn) Insert(colorProviders, priority, fn, true) end
function E.AddTextureProvider(priority, fn) Insert(textureProviders, priority, fn, false) end
function E.AddPositionProvider(priority, fn) Insert(positionProviders, priority, fn, true) end

function CursorGlow:ColorOverride(now, r, g, b)
    local changed = false
    for i = 1, #colorProviders do
        local nr, ng, nb = colorProviders[i].fn(now, r, g, b)
        if nr then
            r, g, b = nr, ng, nb
            changed = true
        end
    end
    if changed then return r, g, b end
    return nil
end

function CursorGlow:TextureOverride()
    for i = 1, #textureProviders do
        local key = textureProviders[i].fn()
        if key and S.textureOptions[key] then return key end
    end
    return nil
end

-- Position providers chain: each one gets the result of the one before
function CursorGlow:ModifyPosition(x, y, dt, now)
    for i = 1, #positionProviders do
        x, y = positionProviders[i].fn(x, y, dt, now)
    end
    return x, y
end

-- Call when a texture provider's answer may have changed
local lastTextureKey = false
function E.RefreshTexture()
    local key = CursorGlow:TextureOverride() or "none-override"
    if key == lastTextureKey then return end
    lastTextureKey = key
    if S.ApplyMainTexture then S.ApplyMainTexture() end
end

-- Settings changes always re-apply the texture, so reset the cache
E.OnRefresh(function()
    lastTextureKey = false
end)

---------------------------------------------------------------------------
-- Color helpers shared by the modules
---------------------------------------------------------------------------

-- Smoothly cycles through a list of {r, g, b} colors, secondsEach per color
function E.Palette(colors, now, secondsEach)
    local n = #colors
    if n == 1 then
        local c = colors[1]
        return c[1], c[2], c[3]
    end
    local pos = (now / (secondsEach or 2)) % n
    local i = math.floor(pos)
    local f = pos - i
    f = f * f * (3 - 2 * f)
    local a = colors[i + 1]
    local b = colors[(i + 1) % n + 1]
    return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
end

function E.Pick(colors)
    local c = colors[random(1, #colors)]
    return c[1], c[2], c[3]
end

function E.Lerp(a, b, t)
    return a + (b - a) * t
end

function E.Dist(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    return sqrt(dx * dx + dy * dy)
end

E.RAINBOW = {
    { 1, 0.2, 0.2 }, { 1, 0.6, 0.1 }, { 1, 1, 0.2 },
    { 0.3, 1, 0.3 }, { 0.2, 0.7, 1 }, { 0.7, 0.3, 1 },
}
