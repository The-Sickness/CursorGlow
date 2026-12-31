-- CursorGlow Wacky Effects
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Wisp Pet, Satellites, Echo Ghosts, Mirror Mode, Lightning Flick,
-- Comet Mode, Black Hole Idle and Idle Doodles.
--
-- Must load after CursorGlow.lua in the TOC. Everything is driven from the main
-- addon's OnUpdate through CursorGlow:WackyUpdate, so nothing here ticks on its own
-- and the existing Low CPU Mode, combat only mode and camera turn hiding all apply.
-- The effect frame is a child of the main glow frame, so it hides with it.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local S = CursorGlow.shared
local AceConfig       = LibStub("AceConfig-3.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")

local sin, cos, abs, sqrt, exp = math.sin, math.cos, math.abs, math.sqrt, math.exp
local atan2 = math.atan2 or atan2
local min, max, floor, random = math.min, math.max, math.floor, math.random
local PI = math.pi
local TWO_PI = PI * 2
local UIParent = UIParent

local textureOptions = S.textureOptions
local textureValues  = S.textureValues
local ResolveColor   = S.ResolveColor
local UnpackColor    = S.UnpackColor
local HSVtoRGB       = S.HSVtoRGB
local Clamp          = S.Clamp
local mainTexture    = S.texture

local LINE_TEXTURE      = "Interface\\Buttons\\WHITE8X8"
local FALLBACK_TEXTURE  = "ring14"
local HISTORY_SIZE      = 256
local MAX_SATELLITES    = 6
local MAX_GHOSTS        = 6
local MAX_MIRRORS       = 3
local POOL_HARD_CAP     = 500
local BOLT_POINTS       = 8     -- history samples along the bolt
local BOLT_SUB          = 3     -- pieces each sample gap is split into
local BOLT_SPAN         = 0.12  -- seconds of cursor path the bolt covers
local BOLT_MAIN_SEGS    = BOLT_POINTS * BOLT_SUB
local BOLT_BRANCHES     = 3
local BOLT_MAX_SEGS     = BOLT_MAIN_SEGS + BOLT_BRANCHES * 2
local BOLT_BEND_TIME      = 0.16
local DOODLE_DOT_STEP   = 0.012
local DOODLE_PAUSE      = 0.6
local SHAPE_LIST        = { "spiral", "heart", "infinity", "star", "flower" }

---------------------------------------------------------------------------
-- Defaults (merged into the main profile defaults before AceDB is created)
---------------------------------------------------------------------------

local wackyDefaults = {
    wackyMaxParticles = 200,

    wispEnabled = false,
    wispTexture = "ring15",
    wispMatchMain = true,
    wispColor = { 0.6, 1, 0.8 },
    wispSize = 22,
    wispLag = 40,
    wispOrbitRadius = 32,
    wispOrbitSpeed = 0.6,
    wispTrail = true,

    satEnabled = false,
    satCount = 3,
    satTexture = "ring14",
    satMatchMain = true,
    satColor = { 1, 0.85, 0.3 },
    satSize = 10,
    satRadius = 36,
    satSpeed = 0.4,
    satBoost = 3,
    satTilt = true,

    ghostEnabled = false,
    ghostCount = 4,
    ghostDelay = 0.06,
    ghostOpacity = 0.6,
    ghostRainbow = false,

    mirrorEnabled = false,
    mirrorMode = "horizontal",
    mirrorOpacity = 0.8,

    boltEnabled = false,
    boltThreshold = 1500,
    boltMatchMain = false,
    boltColor = { 0.55, 0.8, 1 },
    boltThickness = 2,
    boltBranches = true,

    cometEnabled = false,
    cometTexture = "ring11",
    cometMatchMain = true,
    cometColor = { 1, 0.6, 0.2 },
    cometRate = 40,
    cometGravity = 700,
    cometBounce = 0.55,
    cometLifetime = 2,
    cometSize = 10,

    holeEnabled = false,
    holeDelay = 3,
    holeDuration = 1.5,
    holeRadius = 90,
    holeTexture = "ring14",
    holeMatchMain = true,
    holeColor = { 0.7, 0.4, 1 },
    holeSize = 8,
    holePop = true,

    doodleEnabled = false,
    doodleDelay = 30,
    doodleShape = "cycle",
    doodleSize = 60,
    doodleDrawTime = 3,
    doodleRainbow = true,
    doodleTexture = "ring14",
    doodleColor = { 1, 1, 1 },
    doodleDotSize = 8,
}

do
    local target = S.defaults.profile
    for k, v in pairs(wackyDefaults) do
        if target[k] == nil then target[k] = v end
    end
end

local function P() return CursorGlow.db.profile end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function TexPath(key, fallback)
    return textureOptions[key] or textureOptions[fallback or FALLBACK_TEXTURE] or textureOptions[FALLBACK_TEXTURE]
end

-- Follows whatever the main glow is actually drawing, including theme textures
local function MainPath(p)
    if p.texture == "none" or CursorGlow.noTexture then return nil end
    return CursorGlow.mainTexturePath or textureOptions[p.texture] or textureOptions[FALLBACK_TEXTURE]
end

-- Only calls SetTexture when the path actually changes.
-- Textures are desaturated by default so the chosen color tints them cleanly.
-- Several built in textures (Star 5, Starburst) are already yellow or orange, and
-- tinting a colored texture multiplies the colors together, which is why picking
-- blue or green barely changed anything before.
local function SetTex(tex, path, desaturate)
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

local function Place(tex, x, y, w, h, r, g, b, a)
    if a <= 0 or w <= 0 or h <= 0 then
        if tex:IsShown() then tex:Hide() end
        return
    end
    tex:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
    tex:SetSize(w, h)
    tex:SetVertexColor(r, g, b, 1)
    tex:SetAlpha(a)
    if not tex:IsShown() then tex:Show() end
end

local function HideAll(list, count)
    for i = 1, count or #list do
        local t = list[i]
        if t and t:IsShown() then t:Hide() end
    end
end

-- Live color when matching the main glow, otherwise the effect's own color
local function EffectColor(matchMain, color, cr, cg, cb, fr, fg, fb)
    if matchMain then return cr, cg, cb end
    return ResolveColor(UnpackColor(color, fr, fg, fb))
end

---------------------------------------------------------------------------
-- Effect frame and fixed textures
---------------------------------------------------------------------------

local fx = CreateFrame("Frame", nil, S.frame)
fx:SetFrameLevel((S.frame:GetFrameLevel() or 0) + 2)

local function NewTex(layer)
    local t = fx:CreateTexture(nil, layer or "ARTWORK")
    t:SetBlendMode("ADD")
    t:Hide()
    return t
end

local wispHalo = NewTex("BORDER")
local wispCore = NewTex("ARTWORK")

local satTex = {}
for i = 1, MAX_SATELLITES do satTex[i] = NewTex("ARTWORK") end

local ghostTex = {}
for i = 1, MAX_GHOSTS do ghostTex[i] = NewTex("BACKGROUND") end

local mirrorTex = {}
for i = 1, MAX_MIRRORS do mirrorTex[i] = NewTex("ARTWORK") end

local boltCore, boltGlow = {}, {}
for i = 1, BOLT_MAX_SEGS do
    local g = fx:CreateLine(nil, "BORDER")
    g:SetTexture(LINE_TEXTURE)
    g:SetBlendMode("ADD")
    g:Hide()
    boltGlow[i] = g
    local c = fx:CreateLine(nil, "OVERLAY")
    c:SetTexture(LINE_TEXTURE)
    c:SetBlendMode("ADD")
    c:Hide()
    boltCore[i] = c
end

---------------------------------------------------------------------------
-- Runtime state
---------------------------------------------------------------------------

local paused = true
local anyEnabled = false
local maxParticles = 200

-- Motion tracking (UI units)
local lastX, lastY
local velX, velY, fSpeed = 0, 0, 0

-- Position history of the glow, used by ghosts and lightning
local hist = {}
for i = 1, HISTORY_SIZE do hist[i] = { x = 0, y = 0, t = 0 } end
local histHead, histCount = 0, 0

local function PushHistory(x, y, t)
    histHead = histHead % HISTORY_SIZE + 1
    local e = hist[histHead]
    e.x, e.y, e.t = x, y, t
    if histCount < HISTORY_SIZE then histCount = histCount + 1 end
end

-- Position at time t, interpolated between the two samples around it
local function SampleHistory(t)
    if histCount == 0 then return nil end
    local newer
    for i = 0, histCount - 1 do
        local e = hist[((histHead - 1 - i) % HISTORY_SIZE) + 1]
        if e.t <= t then
            if newer and newer.t > e.t then
                local k = (t - e.t) / (newer.t - e.t)
                return e.x + (newer.x - e.x) * k, e.y + (newer.y - e.y) * k
            end
            return e.x, e.y
        end
        newer = e
    end
    return newer.x, newer.y
end

-- Wisp
local wisp = { x = nil, y = nil, vx = 0, vy = 0, ang = 0, orbiting = false, trailAcc = 0 }

-- Satellites
local satAngle = 0

-- Lightning
local bolt = { intensity = 0, bendPhase = BOLT_BEND_TIME, drawn = 0, jitter = {}, branch = {}, pts = {} }
for i = 1, BOLT_MAIN_SEGS + 1 do bolt.jitter[i] = 0 end
for b = 1, BOLT_BRANCHES do bolt.branch[b] = { idx = 2, ang = 0, ang2 = 0, len = 20 } end
for i = 1, (BOLT_MAIN_SEGS + 1) * 2 do bolt.pts[i] = 0 end

-- Comet
local cometAcc = 0

-- Black hole: "ready" waits for idle, "collapse" is running, "done" waits for movement
local hole = { state = "ready", t = 0, cx = 0, cy = 0, spawnAcc = 0 }

-- Doodles
local doodle = { active = false, shape = "heart", index = 0, t = 0, pause = 0, acc = 0, cx = 0, cy = 0, count = 0 }

---------------------------------------------------------------------------
-- Shared particle pool
-- Comet, black hole, pop bursts, doodle ink and the wisp trail all draw from one
-- capped pool so stacking effects can never run away with frame rate.
---------------------------------------------------------------------------

local live, liveCount = {}, 0
local freeList, freeCount = {}, 0
local createdCount = 0

local function Acquire()
    if liveCount >= maxParticles or (liveCount >= 100 and S.IsLowCPU()) then return nil end
    local pt
    if freeCount > 0 then
        pt = freeList[freeCount]
        freeList[freeCount] = nil
        freeCount = freeCount - 1
    else
        if createdCount >= POOL_HARD_CAP then return nil end
        createdCount = createdCount + 1
        pt = { tex = NewTex("ARTWORK") }
    end
    liveCount = liveCount + 1
    live[liveCount] = pt
    return pt
end

-- Swap remove. Safe while iterating the live list backwards.
local function KillAt(i)
    local pt = live[i]
    pt.tex:Hide()
    live[i] = live[liveCount]
    live[liveCount] = nil
    liveCount = liveCount - 1
    freeCount = freeCount + 1
    freeList[freeCount] = pt
end

local function KillAll()
    for i = liveCount, 1, -1 do KillAt(i) end
end

local function KillKind(kind)
    for i = liveCount, 1, -1 do
        if live[i].kind == kind then KillAt(i) end
    end
end

local function Spawn(kind, x, y, vx, vy, life, size, r, g, b, path)
    local pt = Acquire()
    if not pt then return nil end
    pt.kind = kind
    pt.x, pt.y, pt.vx, pt.vy = x, y, vx, vy
    pt.age, pt.life, pt.size = 0, max(life, 0.05), size
    pt.r, pt.g, pt.b = r, g, b
    pt.grav, pt.bounce = 0, 0
    SetTex(pt.tex, path)
    return pt
end

local function MakeHoleParticle(pt, cx, cy)
    local dx, dy = pt.x - cx, pt.y - cy
    local rad = max(sqrt(dx * dx + dy * dy), 4)
    pt.kind = "hole"
    pt.cx, pt.cy = cx, cy
    pt.rad, pt.rad0 = rad, max(rad, 20)
    pt.ang = atan2(dy, dx)
    pt.life = 30
end

local function UpdateParticles(dt, W, opacity)
    for i = liveCount, 1, -1 do
        local pt = live[i]
        local age = pt.age + dt
        pt.age = age
        local t = age / pt.life
        if t >= 1 then
            KillAt(i)
        else
            local kind = pt.kind
            local a, s
            local dead = false
            if kind == "comet" then
                pt.vy = pt.vy - pt.grav * dt
                pt.x = pt.x + pt.vx * dt
                pt.y = pt.y + pt.vy * dt
                if pt.y < 2 then
                    pt.y = 2
                    if pt.vy < 0 then
                        pt.vy = -pt.vy * pt.bounce
                        pt.vx = pt.vx * 0.8
                    end
                end
                if pt.x < 0 then
                    pt.x = 0
                    pt.vx = abs(pt.vx) * pt.bounce
                elseif pt.x > W then
                    pt.x = W
                    pt.vx = -abs(pt.vx) * pt.bounce
                end
                a = (t < 0.6) and 1 or (1 - (t - 0.6) / 0.4)
                s = pt.size * (1 - 0.4 * t)
            elseif kind == "hole" then
                local r = pt.rad
                r = r - (40 + 3 * (pt.rad0 - r)) * dt
                if r < 3 then
                    dead = true
                else
                    pt.rad = r
                    pt.ang = pt.ang + pt.spin * sqrt(pt.rad0 / max(r, 6)) * dt
                    pt.x = pt.cx + r * cos(pt.ang)
                    pt.y = pt.cy + r * sin(pt.ang)
                    a = min(age / 0.15, 1)
                    s = pt.size * (0.35 + 0.65 * r / pt.rad0)
                end
            elseif kind == "pop" then
                local drag = max(1 - 4 * dt, 0)
                pt.vx, pt.vy = pt.vx * drag, pt.vy * drag
                pt.x = pt.x + pt.vx * dt
                pt.y = pt.y + pt.vy * dt
                a = 1 - t
                s = pt.size * (1 - 0.5 * t)
            else -- ink
                pt.x = pt.x + pt.vx * dt
                pt.y = pt.y + pt.vy * dt
                a = 1 - t
                s = pt.size * (1 - 0.3 * t)
            end
            if dead then
                KillAt(i)
            else
                Place(pt.tex, pt.x, pt.y, s, s, pt.r, pt.g, pt.b, a * opacity)
            end
        end
    end
end

---------------------------------------------------------------------------
-- 1. Wisp Pet
---------------------------------------------------------------------------

local function HideWisp()
    wispCore:Hide()
    wispHalo:Hide()
    wisp.x = nil
    wisp.orbiting = false
end

local function UpdateWisp(p, x, y, stillTime, dt, now, cr, cg, cb, opacity, lowCPU)
    if not wisp.x then
        wisp.x, wisp.y, wisp.vx, wisp.vy = x, y, 0, 0
    end

    local orbitR = tonumber(p.wispOrbitRadius) or 32
    local tx, ty
    if stillTime > 0.6 then
        if not wisp.orbiting then
            wisp.orbiting = true
            wisp.ang = atan2(wisp.y - y, wisp.x - x)
        end
        wisp.ang = wisp.ang + (tonumber(p.wispOrbitSpeed) or 0.6) * TWO_PI * dt
        tx = x + orbitR * cos(wisp.ang)
        ty = y + orbitR * 0.8 * sin(wisp.ang)
    else
        wisp.orbiting = false
        tx, ty = x + 18, y + 18
    end

    -- Slightly underdamped spring so it overshoots a little like it has a mind of its own
    local k = Clamp(p.wispLag or 40, 5, 400)
    local damping = 2 * sqrt(k) * 0.7
    local remaining = min(dt, 0.25)
    while remaining > 0 do
        local h = min(remaining, 1 / 120)
        wisp.vx = wisp.vx + (k * (tx - wisp.x) - damping * wisp.vx) * h
        wisp.vy = wisp.vy + (k * (ty - wisp.y) - damping * wisp.vy) * h
        wisp.x = wisp.x + wisp.vx * h
        wisp.y = wisp.y + wisp.vy * h
        remaining = remaining - h
    end

    local r, g, b = EffectColor(p.wispMatchMain, p.wispColor, cr, cg, cb, 0.6, 1, 0.8)
    local size = tonumber(p.wispSize) or 22
    local dx = wisp.x
    local dy = wisp.y + sin(now * 3) * 3
    local flicker = 0.85 + 0.15 * sin(now * 11)
    local path = TexPath(p.wispTexture, "ring15")
    SetTex(wispCore, path)
    SetTex(wispHalo, path)
    Place(wispHalo, dx, dy, size * 2.6, size * 2.6, r, g, b, 0.35 * opacity * flicker)
    Place(wispCore, dx, dy, size, size, r, g, b, opacity * flicker)

    if p.wispTrail then
        wisp.trailAcc = wisp.trailAcc + dt
        local step = lowCPU and 0.08 or 0.04
        if wisp.trailAcc >= step then
            wisp.trailAcc = 0
            Spawn("ink", dx + (random() * 2 - 1) * 3, dy + (random() * 2 - 1) * 3,
                0, 8 + random() * 10, 0.5, size * 0.45, r, g, b, path)
        end
    end
end

---------------------------------------------------------------------------
-- 2. Satellites
---------------------------------------------------------------------------

local function UpdateSatellites(p, cx, cy, dt, cr, cg, cb, opacity)
    local n = floor(Clamp(p.satCount or 3, 1, MAX_SATELLITES))
    local k = min(fSpeed / 1500, 3)
    local revs = (tonumber(p.satSpeed) or 0.4) + (tonumber(p.satBoost) or 3) * k
    satAngle = (satAngle + revs * TWO_PI * dt) % TWO_PI

    local radius = (tonumber(p.satRadius) or 36) * (1 + 0.25 * min(k, 1))
    local size = tonumber(p.satSize) or 10
    local tilt = p.satTilt
    local r, g, b = EffectColor(p.satMatchMain, p.satColor, cr, cg, cb, 1, 0.85, 0.3)
    local path = TexPath(p.satTexture, "ring14")

    for i = 1, MAX_SATELLITES do
        local t = satTex[i]
        if i <= n then
            SetTex(t, path)
            local a = satAngle + (i - 1) * TWO_PI / n
            local sa = sin(a)
            local sx = cx + radius * cos(a)
            local sy, s, alpha
            if tilt then
                -- Flattened orbit: lower half reads as "in front", so it is bigger and brighter
                local depth = (1 - sa) / 2
                sy = cy + radius * sa * 0.45
                s = size * (0.65 + 0.5 * depth)
                alpha = opacity * (0.45 + 0.55 * depth)
            else
                sy = cy + radius * sa
                s = size
                alpha = opacity
            end
            Place(t, sx, sy, s, s, r, g, b, alpha)
        elseif t:IsShown() then
            t:Hide()
        end
    end
end

---------------------------------------------------------------------------
-- 3. Echo Ghosts
---------------------------------------------------------------------------

local function UpdateGhosts(p, mainSize, stillTime, now, cr, cg, cb, opacity)
    local path = MainPath(p)
    local n = floor(Clamp(p.ghostCount or 4, 1, MAX_GHOSTS))
    local delay = Clamp(p.ghostDelay or 0.06, 0.01, 0.5)

    -- Once the cursor has been still long enough every ghost sits on the cursor, so hide them
    if not path or stillTime > n * delay + 0.05 then
        HideAll(ghostTex)
        return
    end

    local gOp = tonumber(p.ghostOpacity) or 0.6
    local angle = p.rotationEnabled and (CursorGlow.rotationAngle or 0) or 0
    for i = 1, MAX_GHOSTS do
        local t = ghostTex[i]
        if i <= n then
            local hx, hy = SampleHistory(now - i * delay)
            if hx then
                -- Plain ghosts copy the main glow exactly. Rainbow ghosts need a neutral texture to tint.
                SetTex(t, path, p.ghostRainbow and true or false)
                t:SetRotation(angle)
                local r, g, b
                if p.ghostRainbow then
                    r, g, b = ResolveColor(HSVtoRGB((now * 0.5 + i / n) % 1, 1, 1))
                else
                    r, g, b = cr, cg, cb
                end
                local s = mainSize * max(1 - 0.08 * i, 0.4)
                local alpha = opacity * gOp * (n - i + 1) / (n + 1)
                Place(t, hx, hy, s, s, r, g, b, alpha)
            elseif t:IsShown() then
                t:Hide()
            end
        elseif t:IsShown() then
            t:Hide()
        end
    end
end

---------------------------------------------------------------------------
-- 4. Mirror Mode
---------------------------------------------------------------------------

local mirrorPos = { 0, 0, 0, 0, 0, 0 }
local mirrorRot = { 0, 0, 0 }

local function UpdateMirrors(p, gx, gy, mainSize, mainDrawn, cr, cg, cb, W, H)
    local path = MainPath(p)
    if not mainDrawn or not path then
        HideAll(mirrorTex)
        return
    end

    local angle = p.rotationEnabled and (CursorGlow.rotationAngle or 0) or 0
    local mode = p.mirrorMode or "horizontal"
    local n
    if mode == "vertical" then
        mirrorPos[1], mirrorPos[2], mirrorRot[1] = gx, H - gy, -angle
        n = 1
    elseif mode == "point" then
        mirrorPos[1], mirrorPos[2], mirrorRot[1] = W - gx, H - gy, angle
        n = 1
    elseif mode == "quad" then
        mirrorPos[1], mirrorPos[2], mirrorRot[1] = W - gx, gy, -angle
        mirrorPos[3], mirrorPos[4], mirrorRot[2] = gx, H - gy, -angle
        mirrorPos[5], mirrorPos[6], mirrorRot[3] = W - gx, H - gy, angle
        n = 3
    else
        mirrorPos[1], mirrorPos[2], mirrorRot[1] = W - gx, gy, -angle
        n = 1
    end

    local alpha = (mainTexture:GetAlpha() or 1) * (tonumber(p.mirrorOpacity) or 0.8)
    for i = 1, MAX_MIRRORS do
        local t = mirrorTex[i]
        if i <= n then
            SetTex(t, path, false)  -- mirrors copy the main glow exactly
            t:SetRotation(mirrorRot[i])
            Place(t, mirrorPos[i * 2 - 1], mirrorPos[i * 2], mainSize, mainSize, cr, cg, cb, alpha)
        elseif t:IsShown() then
            t:Hide()
        end
    end
end

---------------------------------------------------------------------------
-- 5. Lightning Flick
---------------------------------------------------------------------------

local function HideBolt()
    for i = 1, bolt.drawn do
        boltCore[i]:Hide()
        boltGlow[i]:Hide()
    end
    bolt.drawn = 0
end

local function ChooseBoltBranches()
    for b = 1, BOLT_BRANCHES do
        local br = bolt.branch[b]
        br.idx = random(3, BOLT_MAIN_SEGS - 1)
        br.ang = random() * TWO_PI
        br.ang2 = br.ang + (random() * 2 - 1) * 0.9
        br.len = 10 + random() * 18
    end
end

local function DrawSeg(idx, x1, y1, x2, y2, thick, r, g, b, a)
    local c, gl = boltCore[idx], boltGlow[idx]
    c:SetStartPoint("BOTTOMLEFT", UIParent, x1, y1)
    c:SetEndPoint("BOTTOMLEFT", UIParent, x2, y2)
    c:SetThickness(thick)
    c:SetVertexColor(r + (1 - r) * 0.6, g + (1 - g) * 0.6, b + (1 - b) * 0.6, a)
    gl:SetStartPoint("BOTTOMLEFT", UIParent, x1, y1)
    gl:SetEndPoint("BOTTOMLEFT", UIParent, x2, y2)
    gl:SetThickness(thick * 3.5)
    gl:SetVertexColor(r, g, b, a * 0.45)
    if not c:IsShown() then c:Show() end
    if not gl:IsShown() then gl:Show() end
end

local function UpdateBolt(p, dt, now, cr, cg, cb, opacity)
    local threshold = max(tonumber(p.boltThreshold) or 1500, 100)
    local target = 0
    if fSpeed >= threshold then
        target = min((fSpeed - threshold) / (threshold * 0.5), 1)
    end
    if target > bolt.intensity then
        bolt.intensity = target
    else
        bolt.intensity = max(target, bolt.intensity - dt * 4)
    end
    local intensity = bolt.intensity
    if intensity <= 0.01 or histCount < 2 then
        HideBolt()
        return
    end

    -- Choose branches once per flick and gently bend the active bolt.
    if bolt.drawn == 0 then ChooseBoltBranches() end
    bolt.bendPhase = (bolt.bendPhase + dt / BOLT_BEND_TIME) % TWO_PI
    for i=1,#bolt.jitter do
        bolt.jitter[i]=sin(i*2.39+bolt.bendPhase)*.72
    end

    -- Build the jagged polyline from the recent cursor path
    local pts, jitter = bolt.pts, bolt.jitter
    local amp = 5 + 9 * intensity
    local n = 0
    local px, py = SampleHistory(now)
    for j = 1, BOLT_POINTS do
        local qx, qy = SampleHistory(now - j * BOLT_SPAN / BOLT_POINTS)
        local dx, dy = qx - px, qy - py
        local len = sqrt(dx * dx + dy * dy)
        local nx, ny = 0, 0
        if len > 0.001 then nx, ny = -dy / len, dx / len end
        for s = 0, BOLT_SUB - 1 do
            n = n + 1
            local f = s / BOLT_SUB
            local off = (n == 1) and 0 or jitter[n] * amp
            pts[n * 2 - 1] = px + dx * f + nx * off
            pts[n * 2] = py + dy * f + ny * off
        end
        px, py = qx, qy
    end
    n = n + 1
    pts[n * 2 - 1], pts[n * 2] = px, py

    local r, g, b = EffectColor(p.boltMatchMain, p.boltColor, cr, cg, cb, 0.55, 0.8, 1)
    local thick = tonumber(p.boltThickness) or 2
    local baseA = intensity * opacity
    local seg = 0
    for i = 1, n - 1 do
        seg = seg + 1
        local fade = 1 - (i / (n - 1)) * 0.7
        DrawSeg(seg, pts[i * 2 - 1], pts[i * 2], pts[i * 2 + 1], pts[i * 2 + 2], thick, r, g, b, baseA * fade)
    end

    if p.boltBranches then
        for bi = 1, BOLT_BRANCHES do
            local br = bolt.branch[bi]
            local idx = min(br.idx, n)
            local x1, y1 = pts[idx * 2 - 1], pts[idx * 2]
            local half = br.len * intensity * 0.5
            local x2, y2 = x1 + cos(br.ang) * half, y1 + sin(br.ang) * half
            local x3, y3 = x2 + cos(br.ang2) * half, y2 + sin(br.ang2) * half
            local fade = 1 - (idx / n) * 0.7
            seg = seg + 1
            DrawSeg(seg, x1, y1, x2, y2, thick * 0.7, r, g, b, baseA * fade * 0.8)
            seg = seg + 1
            DrawSeg(seg, x2, y2, x3, y3, thick * 0.5, r, g, b, baseA * fade * 0.5)
        end
    end

    for i = seg + 1, bolt.drawn do
        boltCore[i]:Hide()
        boltGlow[i]:Hide()
    end
    bolt.drawn = seg
end

---------------------------------------------------------------------------
-- 6. Comet Mode
---------------------------------------------------------------------------

local function UpdateComet(p, x, y, oldX, oldY, moving, dt, cr, cg, cb, lowCPU)
    if not moving then
        return
    end
    local mf = Clamp(fSpeed / 800, 0.25, 1.5)
    local rate = tonumber(p.cometRate) or 40
    if lowCPU then rate = rate * 0.5 end
    local amount = dt * rate * mf
    cometAcc = cometAcc + amount

    if cometAcc < 1 then return end
    local r, g, b = EffectColor(p.cometMatchMain, p.cometColor, cr, cg, cb, 1, 0.6, 0.2)
    local path = TexPath(p.cometTexture, "ring11")
    local life = tonumber(p.cometLifetime) or 2
    local size = tonumber(p.cometSize) or 10
    local grav = tonumber(p.cometGravity) or 700
    local bounce = tonumber(p.cometBounce) or 0.55

    while cometAcc >= 1 do
        cometAcc = cometAcc - 1
        local t = 1 - cometAcc / amount
        local sx,sy=oldX+(x-oldX)*t,oldY+(y-oldY)*t
        local pt = Spawn("comet",
            sx + (random() * 2 - 1) * 3, sy + (random() * 2 - 1) * 3,
            -velX * 0.12 + (random() * 2 - 1) * 50,
            -velY * 0.12 + 30 + random() * 70,
            life * (0.7 + 0.6 * random()), size * (0.7 + 0.6 * random()),
            r, g, b, path)
        if not pt then
            cometAcc = 0
            break
        end
        pt.grav, pt.bounce = grav, bounce
    end
end

---------------------------------------------------------------------------
-- 7. Black Hole Idle
---------------------------------------------------------------------------

local function UpdateHole(p, x, y, moving, stillTime, dt, cr, cg, cb, lowCPU)
    if moving then
        hole.state = "ready"
        return
    end

    local r, g, b = EffectColor(p.holeMatchMain, p.holeColor, cr, cg, cb, 0.7, 0.4, 1)
    local path = TexPath(p.holeTexture, "ring14")
    local radius = tonumber(p.holeRadius) or 90
    local size = tonumber(p.holeSize) or 8

    if hole.state == "ready" then
        if stillTime < (tonumber(p.holeDelay) or 3) then return end
        hole.state = "collapse"
        hole.t, hole.spawnAcc = 0, 0
        hole.cx, hole.cy = x, y
        -- Leftover comet debris gets pulled in too
        for i = 1, liveCount do
            local pt = live[i]
            if pt.kind == "comet" then
                MakeHoleParticle(pt, x, y)
                pt.spin = 3
                pt.age = 0.15
            end
        end
    end

    if hole.state ~= "collapse" then return end

    local duration = max(tonumber(p.holeDuration) or 1.5, 0.2)
    hole.t = hole.t + dt

    -- Stop feeding the swirl near the end so the last ones have time to fall in
    if hole.t < duration - 0.35 then
        hole.spawnAcc = hole.spawnAcc + dt * (lowCPU and 30 or 60)
        while hole.spawnAcc >= 1 do
            hole.spawnAcc = hole.spawnAcc - 1
            local ang = random() * TWO_PI
            local rad = radius * (0.7 + 0.5 * random())
            local pt = Spawn("ink", hole.cx + rad * cos(ang), hole.cy + rad * sin(ang),
                0, 0, 30, size * (0.7 + 0.6 * random()), r, g, b, path)
            if not pt then
                hole.spawnAcc = 0
                break
            end
            MakeHoleParticle(pt, hole.cx, hole.cy)
            pt.age = 0
            pt.spin = 3
        end
    end

    if hole.t >= duration then
        KillKind("hole")
        if p.holePop then
            local popR, popG, popB = r + (1 - r) * 0.4, g + (1 - g) * 0.4, b + (1 - b) * 0.4
            for _ = 1, 28 do
                local ang = random() * TWO_PI
                local spd = 120 + random() * 200
                if not Spawn("pop", hole.cx, hole.cy, cos(ang) * spd, sin(ang) * spd,
                    0.5 + random() * 0.3, size * 1.2, popR, popG, popB, path) then
                    break
                end
            end
        end
        hole.state = "done"
    end
end

---------------------------------------------------------------------------
-- 8. Idle Doodles
-- Each shape is a function of t from 0 to 1 returning a point roughly inside -1..1.
---------------------------------------------------------------------------

local shapeFn = {}

shapeFn.spiral = function(t)
    local a = t * 6 * PI
    return t * cos(a), t * sin(a)
end

shapeFn.heart = function(t)
    local a = t * TWO_PI
    local s = sin(a)
    local hx = s * s * s
    local hy = (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 16
    return hx, hy + 0.35
end

shapeFn.infinity = function(t)
    local a = t * TWO_PI
    local s = sin(a)
    local d = 1 + s * s
    return cos(a) / d, s * cos(a) / d
end

local STAR_PTS = {}
for k = 0, 5 do
    local a = (90 + k * 144) * PI / 180
    STAR_PTS[k * 2 + 1] = cos(a)
    STAR_PTS[k * 2 + 2] = sin(a)
end
shapeFn.star = function(t)
    local seg = t * 5
    local k = min(floor(seg), 4)
    local f = seg - k
    local x1, y1 = STAR_PTS[k * 2 + 1], STAR_PTS[k * 2 + 2]
    local x2, y2 = STAR_PTS[k * 2 + 3], STAR_PTS[k * 2 + 4]
    return x1 + (x2 - x1) * f, y1 + (y2 - y1) * f
end

shapeFn.flower = function(t)
    local a = t * PI
    local r = cos(5 * a)
    return r * cos(a), r * sin(a)
end

local function PickShape(p)
    local mode = p.doodleShape or "cycle"
    if shapeFn[mode] then return mode end
    if mode == "random" then
        local pick
        repeat
            pick = SHAPE_LIST[random(1, #SHAPE_LIST)]
        until pick ~= doodle.shape or #SHAPE_LIST < 2
        return pick
    end
    doodle.index = doodle.index % #SHAPE_LIST + 1
    return SHAPE_LIST[doodle.index]
end

local function StartDoodleShape(p)
    doodle.shape = PickShape(p)
    doodle.t, doodle.acc, doodle.pause = 0, 0, 0
    doodle.count = doodle.count + 1
end

local function UpdateDoodle(p, x, y, moving, stillTime, dt)
    if moving then
        doodle.active = false
        return
    end
    if not doodle.active then
        if stillTime < (tonumber(p.doodleDelay) or 30) then return end
        doodle.active = true
        doodle.cx, doodle.cy = x, y
        StartDoodleShape(p)
    end

    if doodle.pause > 0 then
        doodle.pause = doodle.pause - dt
        if doodle.pause <= 0 then StartDoodleShape(p) end
        return
    end

    local drawTime = max(tonumber(p.doodleDrawTime) or 3, 0.5)
    local prevT = doodle.t
    local newT = min(prevT + dt / drawTime, 1)
    doodle.t = newT
    doodle.acc = doodle.acc + dt

    local dots = floor(doodle.acc / DOODLE_DOT_STEP)
    if dots > 0 then
        doodle.acc = doodle.acc - dots * DOODLE_DOT_STEP
        local fn = shapeFn[doodle.shape] or shapeFn.heart
        local size = tonumber(p.doodleSize) or 60
        local dotSize = tonumber(p.doodleDotSize) or 8
        local path = TexPath(p.doodleTexture, "ring14")
        local fr, fg, fb
        if not p.doodleRainbow then
            fr, fg, fb = ResolveColor(UnpackColor(p.doodleColor, 1, 1, 1))
        end
        for j = 1, dots do
            local tt = prevT + (newT - prevT) * (j / dots)
            local ux, uy = fn(tt)
            local r, g, b = fr, fg, fb
            if not r then
                r, g, b = ResolveColor(HSVtoRGB((tt + doodle.count * 0.2) % 1, 1, 1))
            end
            if not Spawn("ink", doodle.cx + ux * size, doodle.cy + uy * size, 0, 0, 1.5, dotSize, r, g, b, path) then
                break
            end
        end
    end

    if newT >= 1 then
        doodle.pause = DOODLE_PAUSE
    end
end

---------------------------------------------------------------------------
-- Public hooks called by CursorGlow.lua
---------------------------------------------------------------------------

local function ResetState()
    lastX, lastY = nil, nil
    velX, velY, fSpeed = 0, 0, 0
    histHead, histCount = 0, 0
    wisp.x, wisp.orbiting, wisp.trailAcc = nil, false, 0
    bolt.intensity = 0
    cometAcc = 0
    hole.state = "ready"
    doodle.active = false
end

function CursorGlow:WackyPause()
    if paused then return end
    paused = true
    HideWisp()
    HideAll(satTex)
    HideAll(ghostTex)
    HideAll(mirrorTex)
    HideBolt()
    KillAll()
    ResetState()
end

fx:SetScript("OnHide", function()
    CursorGlow:WackyPause()
end)

function CursorGlow:WackyRefresh()
    if not self.db then return end
    local p = self.db.profile
    maxParticles = floor(Clamp(p.wackyMaxParticles or 200, 25, POOL_HARD_CAP))

    anyEnabled = (p.wispEnabled or p.satEnabled or p.ghostEnabled or p.mirrorEnabled
        or p.boltEnabled or p.cometEnabled or p.holeEnabled or p.doodleEnabled) and true or false

    if not p.wispEnabled then
        HideWisp()
        KillKind("ink")
    end
    if not p.satEnabled then HideAll(satTex) end
    if not p.ghostEnabled then HideAll(ghostTex) end
    if not p.mirrorEnabled then HideAll(mirrorTex) end
    if not p.boltEnabled then
        HideBolt()
        bolt.intensity = 0
    end
    if not p.cometEnabled then
        KillKind("comet")
        cometAcc = 0
    end
    if not p.holeEnabled then
        KillKind("hole")
        KillKind("pop")
        hole.state = "ready"
    end
    if not p.doodleEnabled then
        doodle.active = false
    end
    -- Trim anything over a lowered particle cap
    while liveCount > maxParticles do KillAt(liveCount) end

    if not anyEnabled then
        self:WackyPause()
    end
end

function CursorGlow:WackyUpdate(p, x, y, gx, gy, mainSize, moving, stillTime, dt, now, cr, cg, cb, opacity, mainDrawn)
    if not anyEnabled then return end
    paused = false
    if dt <= 0 then dt = 0.0001 end

    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local lowCPU = S.IsLowCPU and S.IsLowCPU() or false

    -- Enforce the reduced budget on both manual and automatic transitions.
    if lowCPU and maxParticles > 100 then
        while liveCount > 100 do KillAt(liveCount) end
    end

    -- Smoothed cursor velocity in UI units per second
    if lastX then
        local ix, iy = (x - lastX) / dt, (y - lastY) / dt
        local a = 1 - exp(-dt * 12)
        velX = velX + (ix - velX) * a
        velY = velY + (iy - velY) * a
        fSpeed = sqrt(velX * velX + velY * velY)
    end
    local oldX,oldY=lastX or x,lastY or y
    lastX, lastY = x, y
    PushHistory(gx, gy, now)

    if p.ghostEnabled then UpdateGhosts(p, mainSize, stillTime, now, cr, cg, cb, opacity) end
    if p.mirrorEnabled then UpdateMirrors(p, gx, gy, mainSize, mainDrawn, cr, cg, cb, W, H) end
    if p.boltEnabled then UpdateBolt(p, dt, now, cr, cg, cb, opacity) end
    if p.cometEnabled then UpdateComet(p, x, y, oldX, oldY, moving, dt, cr, cg, cb, lowCPU) end
    if p.holeEnabled then UpdateHole(p, x, y, moving, stillTime, dt, cr, cg, cb, lowCPU) end
    if p.doodleEnabled then UpdateDoodle(p, x, y, moving, stillTime, dt) end
    if p.satEnabled then UpdateSatellites(p, gx, gy, dt, cr, cg, cb, opacity) end
    if p.wispEnabled then UpdateWisp(p, x, y, stillTime, dt, now, cr, cg, cb, opacity, lowCPU) end

    if liveCount > 0 then
        UpdateParticles(dt, W, opacity)
    end
end

---------------------------------------------------------------------------
-- Options (own subcategory: CursorGlow > Wacky Effects)
---------------------------------------------------------------------------

local function Refresh()
    CursorGlow:WackyRefresh()
end

local function Off(key)
    return function() return not P()[key] end
end

local function ColorOff(enableKey, matchKey)
    return function()
        local p = P()
        return not p[enableKey] or (matchKey and p[matchKey])
    end
end

local function ColorGet(info)
    return UnpackColor(P()[info[#info]], 1, 1, 1)
end

local function ColorSet(info, r, g, b)
    P()[info[#info]] = { r, g, b }
end

local wackyOptions = {
    name = "Wacky Effects",
    type = "group",
    get = function(info) return P()[info[#info]] end,
    set = function(info, value)
        P()[info[#info]] = value
        Refresh()
    end,
    args = {
        intro = {
            type = "description", order = 0, fontSize = "medium",
            name = "Extra effects that ride on top of your main glow. They share one particle pool, so turning on several at once stays capped.",
        },
        wackyMaxParticles = {
            type = "range", name = "Max Particles", order = 0.5, min = 25, max = POOL_HARD_CAP, step = 5,
            desc = "Hard cap shared by Comet Mode, Black Hole, Idle Doodles and the Wisp trail. Lower this if you notice frame drops.",
        },

        wispHeader = { type = "header", name = "Wisp Pet", order = 1 },
        wisp = {
            type = "group", name = "Wisp Pet", order = 2, inline = true,
            args = {
                wispEnabled = {
                    type = "toggle", name = "Enable Wisp Pet", order = 1,
                    desc = "A little glowing sprite that chases your cursor and orbits it when you stop moving.",
                },
                wispTexture = {
                    type = "select", name = "Wisp Texture", order = 2, values = textureValues,
                    disabled = Off("wispEnabled"),
                },
                wispMatchMain = {
                    type = "toggle", name = "Match Main Glow Color", order = 3,
                    disabled = Off("wispEnabled"),
                },
                wispColor = {
                    type = "color", name = "Wisp Color", order = 4,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("wispEnabled", "wispMatchMain"),
                },
                wispSize = {
                    type = "range", name = "Size", order = 5, min = 8, max = 64, step = 1,
                    disabled = Off("wispEnabled"),
                },
                wispLag = {
                    type = "range", name = "Eagerness", order = 6, min = 5, max = 300, step = 5,
                    desc = "Low values make a lazy wisp that drifts behind. High values keep it right on your heels.",
                    disabled = Off("wispEnabled"),
                },
                wispOrbitRadius = {
                    type = "range", name = "Orbit Radius", order = 7, min = 15, max = 100, step = 1,
                    disabled = Off("wispEnabled"),
                },
                wispOrbitSpeed = {
                    type = "range", name = "Orbit Speed", order = 8, min = 0.1, max = 3, step = 0.05,
                    desc = "Laps per second while orbiting.",
                    disabled = Off("wispEnabled"),
                },
                wispTrail = {
                    type = "toggle", name = "Sparkle Trail", order = 9,
                    desc = "The wisp leaves a faint trail of sparkles.",
                    disabled = Off("wispEnabled"),
                },
            },
        },

        satHeader = { type = "header", name = "Satellites", order = 3 },
        satellites = {
            type = "group", name = "Satellites", order = 4, inline = true,
            args = {
                satEnabled = {
                    type = "toggle", name = "Enable Satellites", order = 1,
                    desc = "Small orbs circle the cursor. Flick the mouse and they whip around faster.",
                },
                satCount = {
                    type = "range", name = "Count", order = 2, min = 1, max = MAX_SATELLITES, step = 1,
                    disabled = Off("satEnabled"),
                },
                satTexture = {
                    type = "select", name = "Satellite Texture", order = 3, values = textureValues,
                    disabled = Off("satEnabled"),
                },
                satMatchMain = {
                    type = "toggle", name = "Match Main Glow Color", order = 4,
                    disabled = Off("satEnabled"),
                },
                satColor = {
                    type = "color", name = "Satellite Color", order = 5,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("satEnabled", "satMatchMain"),
                },
                satSize = {
                    type = "range", name = "Size", order = 6, min = 4, max = 40, step = 1,
                    disabled = Off("satEnabled"),
                },
                satRadius = {
                    type = "range", name = "Orbit Radius", order = 7, min = 15, max = 150, step = 1,
                    disabled = Off("satEnabled"),
                },
                satSpeed = {
                    type = "range", name = "Base Speed", order = 8, min = 0.05, max = 2, step = 0.05,
                    desc = "Laps per second while the mouse is still.",
                    disabled = Off("satEnabled"),
                },
                satBoost = {
                    type = "range", name = "Flick Boost", order = 9, min = 0, max = 8, step = 0.5,
                    desc = "Extra laps per second added when you move the mouse fast.",
                    disabled = Off("satEnabled"),
                },
                satTilt = {
                    type = "toggle", name = "3D Tilt", order = 10,
                    desc = "Flatten the orbit and scale the orbs so they look like they swing in front of and behind the cursor.",
                    disabled = Off("satEnabled"),
                },
            },
        },

        ghostHeader = { type = "header", name = "Echo Ghosts", order = 5 },
        ghosts = {
            type = "group", name = "Echo Ghosts", order = 6, inline = true,
            args = {
                ghostEnabled = {
                    type = "toggle", name = "Enable Echo Ghosts", order = 1,
                    desc = "Faded copies of your glow follow your exact path a split second behind, like afterimages.",
                },
                ghostCount = {
                    type = "range", name = "Ghost Count", order = 2, min = 1, max = MAX_GHOSTS, step = 1,
                    disabled = Off("ghostEnabled"),
                },
                ghostDelay = {
                    type = "range", name = "Delay Between Ghosts (s)", order = 3, min = 0.02, max = 0.3, step = 0.01,
                    disabled = Off("ghostEnabled"),
                },
                ghostOpacity = {
                    type = "range", name = "Ghost Opacity", order = 4, min = 0.1, max = 1, step = 0.05,
                    disabled = Off("ghostEnabled"),
                },
                ghostRainbow = {
                    type = "toggle", name = "Rainbow Ghosts", order = 5,
                    desc = "Each ghost gets its own shifting hue.",
                    disabled = Off("ghostEnabled"),
                },
            },
        },

        mirrorHeader = { type = "header", name = "Mirror Mode", order = 7 },
        mirror = {
            type = "group", name = "Mirror Mode", order = 8, inline = true,
            args = {
                mirrorEnabled = {
                    type = "toggle", name = "Enable Mirror Mode", order = 1,
                    desc = "Copies of your glow mirrored across the center of the screen.",
                },
                mirrorMode = {
                    type = "select", name = "Mirror Style", order = 2,
                    values = {
                        horizontal = "Left and Right",
                        vertical = "Top and Bottom",
                        point = "Opposite Corner",
                        quad = "Kaleidoscope (all three)",
                    },
                    sorting = { "horizontal", "vertical", "point", "quad" },
                    disabled = Off("mirrorEnabled"),
                },
                mirrorOpacity = {
                    type = "range", name = "Mirror Opacity", order = 3, min = 0.1, max = 1, step = 0.05,
                    disabled = Off("mirrorEnabled"),
                },
            },
        },

        boltHeader = { type = "header", name = "Lightning Flick", order = 9 },
        bolt = {
            type = "group", name = "Lightning Flick", order = 10, inline = true,
            args = {
                boltEnabled = {
                    type = "toggle", name = "Enable Lightning Flick", order = 1,
                    desc = "Move the mouse fast enough and your trail cracks into lightning.",
                },
                boltThreshold = {
                    type = "range", name = "Speed Needed", order = 2, min = 400, max = 5000, step = 50,
                    desc = "How fast you have to flick before lightning appears. Lower is easier to trigger.",
                    disabled = Off("boltEnabled"),
                },
                boltMatchMain = {
                    type = "toggle", name = "Match Main Glow Color", order = 3,
                    disabled = Off("boltEnabled"),
                },
                boltColor = {
                    type = "color", name = "Lightning Color", order = 4,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("boltEnabled", "boltMatchMain"),
                },
                boltThickness = {
                    type = "range", name = "Thickness", order = 5, min = 1, max = 6, step = 0.5,
                    disabled = Off("boltEnabled"),
                },
                boltBranches = {
                    type = "toggle", name = "Forked Branches", order = 6,
                    desc = "Small forks crackle off the main bolt.",
                    disabled = Off("boltEnabled"),
                },
            },
        },

        cometHeader = { type = "header", name = "Comet Mode", order = 11 },
        comet = {
            type = "group", name = "Comet Mode", order = 12, inline = true,
            args = {
                cometEnabled = {
                    type = "toggle", name = "Enable Comet Mode", order = 1,
                    desc = "Your cursor sheds particles that fall with gravity and bounce off the bottom and sides of the screen.",
                },
                cometTexture = {
                    type = "select", name = "Particle Texture", order = 2, values = textureValues,
                    disabled = Off("cometEnabled"),
                },
                cometMatchMain = {
                    type = "toggle", name = "Match Main Glow Color", order = 3,
                    disabled = Off("cometEnabled"),
                },
                cometColor = {
                    type = "color", name = "Particle Color", order = 4,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("cometEnabled", "cometMatchMain"),
                },
                cometRate = {
                    type = "range", name = "Particles Per Second", order = 5, min = 5, max = 150, step = 5,
                    disabled = Off("cometEnabled"),
                },
                cometGravity = {
                    type = "range", name = "Gravity", order = 6, min = 100, max = 2000, step = 50,
                    disabled = Off("cometEnabled"),
                },
                cometBounce = {
                    type = "range", name = "Bounciness", order = 7, min = 0, max = 0.9, step = 0.05,
                    disabled = Off("cometEnabled"),
                },
                cometLifetime = {
                    type = "range", name = "Lifetime (s)", order = 8, min = 0.5, max = 5, step = 0.1,
                    disabled = Off("cometEnabled"),
                },
                cometSize = {
                    type = "range", name = "Particle Size", order = 9, min = 4, max = 32, step = 1,
                    disabled = Off("cometEnabled"),
                },
            },
        },

        holeHeader = { type = "header", name = "Black Hole Idle", order = 13 },
        hole = {
            type = "group", name = "Black Hole Idle", order = 14, inline = true,
            args = {
                holeEnabled = {
                    type = "toggle", name = "Enable Black Hole", order = 1,
                    desc = "Stop moving for a moment and particles spiral into your cursor, then collapse with a pop. Leftover comet particles get sucked in too.",
                },
                holeDelay = {
                    type = "range", name = "Idle Delay (s)", order = 2, min = 0.5, max = 15, step = 0.5,
                    disabled = Off("holeEnabled"),
                },
                holeDuration = {
                    type = "range", name = "Collapse Time (s)", order = 3, min = 0.5, max = 4, step = 0.1,
                    disabled = Off("holeEnabled"),
                },
                holeRadius = {
                    type = "range", name = "Pull Radius", order = 4, min = 30, max = 250, step = 5,
                    disabled = Off("holeEnabled"),
                },
                holeTexture = {
                    type = "select", name = "Particle Texture", order = 5, values = textureValues,
                    disabled = Off("holeEnabled"),
                },
                holeMatchMain = {
                    type = "toggle", name = "Match Main Glow Color", order = 6,
                    disabled = Off("holeEnabled"),
                },
                holeColor = {
                    type = "color", name = "Particle Color", order = 7,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("holeEnabled", "holeMatchMain"),
                },
                holeSize = {
                    type = "range", name = "Particle Size", order = 8, min = 3, max = 24, step = 1,
                    disabled = Off("holeEnabled"),
                },
                holePop = {
                    type = "toggle", name = "Pop at the End", order = 9,
                    desc = "Finish the collapse with a small burst.",
                    disabled = Off("holeEnabled"),
                },
            },
        },

        doodleHeader = { type = "header", name = "Idle Doodles", order = 15 },
        doodle = {
            type = "group", name = "Idle Doodles", order = 16, inline = true,
            args = {
                doodleEnabled = {
                    type = "toggle", name = "Enable Idle Doodles", order = 1,
                    desc = "Leave the mouse alone long enough and the glow starts drawing shapes around your cursor until you move it.",
                },
                doodleDelay = {
                    type = "range", name = "Idle Delay (s)", order = 2, min = 5, max = 180, step = 1,
                    disabled = Off("doodleEnabled"),
                },
                doodleShape = {
                    type = "select", name = "Shape", order = 3,
                    values = {
                        cycle = "Cycle Through All",
                        random = "Random",
                        spiral = "Spiral",
                        heart = "Heart",
                        infinity = "Infinity Loop",
                        star = "Star",
                        flower = "Flower",
                    },
                    sorting = { "cycle", "random", "spiral", "heart", "infinity", "star", "flower" },
                    disabled = Off("doodleEnabled"),
                },
                doodleSize = {
                    type = "range", name = "Drawing Size", order = 4, min = 20, max = 200, step = 5,
                    disabled = Off("doodleEnabled"),
                },
                doodleDrawTime = {
                    type = "range", name = "Seconds Per Shape", order = 5, min = 1, max = 10, step = 0.5,
                    disabled = Off("doodleEnabled"),
                },
                doodleDotSize = {
                    type = "range", name = "Ink Size", order = 6, min = 3, max = 24, step = 1,
                    disabled = Off("doodleEnabled"),
                },
                doodleTexture = {
                    type = "select", name = "Ink Texture", order = 7, values = textureValues,
                    disabled = Off("doodleEnabled"),
                },
                doodleRainbow = {
                    type = "toggle", name = "Rainbow Ink", order = 8,
                    disabled = Off("doodleEnabled"),
                },
                doodleColor = {
                    type = "color", name = "Ink Color", order = 9,
                    get = ColorGet, set = ColorSet, disabled = ColorOff("doodleEnabled", "doodleRainbow"),
                },
            },
        },
    },
}

-- Shown on the Effects page of CursorGlow's settings window
CursorGlow.wackyOptionsTable = wackyOptions

function CursorGlow:InitWackyOptions()
end
