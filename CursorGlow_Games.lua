-- CursorGlow Games
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Ink Mode: hold a modifier key and your cursor draws on the screen.
-- Snake: /cgsnake turns your glow into a snake that chases your cursor.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local E = CursorGlow.engine
local S = CursorGlow.shared

local sin, cos, sqrt, min, max, floor, random = math.sin, math.cos, math.sqrt, math.min, math.max, math.floor, math.random
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
local PI, TWO_PI = math.pi, math.pi * 2
local UIParent = UIParent

E.AddDefaults({
    inkEnabled = false,
    inkModifier = "ALT",
    inkFade = 4,
    inkThickness = 4,
    inkRainbow = true,
    inkColor = { 1, 0.35, 0.35 },
    inkGlow = true,

    snakeSpeed = 1,
    snakeRainbow = true,
    snakeColor = { 0.3, 1, 0.4 },
})

---------------------------------------------------------------------------
-- Ink Mode
---------------------------------------------------------------------------

local INK_MAX = 600
local INK_FADE_TAIL = 1   -- seconds the stroke takes to fade out at the end of its life

local ink = {
    segs = {},       -- ring buffer of segments
    head = 0,        -- index of the newest segment
    count = 0,
    penOn = false,   -- toggled with /cgink
    lastX = nil, lastY = nil,
    hue = 0,
}

local function NewLine(layer)
    local l = E.frame:CreateLine(nil, layer)
    l:SetTexture("Interface\\Buttons\\WHITE8X8")
    l:SetBlendMode("ADD")
    l:Hide()
    return l
end

local function GetSeg(i)
    local s = ink.segs[i]
    if not s then
        s = { core = NewLine("OVERLAY"), glow = NewLine("BORDER"), t = 0, alpha = -1 }
        ink.segs[i] = s
    end
    return s
end

local function HideSeg(s)
    s.core:Hide()
    s.glow:Hide()
    s.alpha = -1
end

function CursorGlow:ClearInk()
    for i = 1, #ink.segs do HideSeg(ink.segs[i]) end
    ink.head, ink.count = 0, 0
    ink.lastX = nil
end

function E.SuspendInk()
    ink.penOn = false
    CursorGlow:ClearInk()
end

local function ModifierHeld(p)
    local m = p.inkModifier
    if m == "ALT" then return IsAltKeyDown() end
    if m == "CTRL" then return IsControlKeyDown() end
    if m == "SHIFT" then return IsShiftKeyDown() end
    return false
end

local function AddSegment(p, x1, y1, x2, y2, now)
    ink.head = ink.head % INK_MAX + 1
    if ink.count < INK_MAX then ink.count = ink.count + 1 end
    local s = GetSeg(ink.head)
    s.t = now

    local r, g, b
    if p.inkRainbow then
        ink.hue = (ink.hue + E.Dist(x1, y1, x2, y2) / 900) % 1
        r, g, b = S.HSVtoRGB(ink.hue, 0.85, 1)
    else
        r, g, b = S.UnpackColor(p.inkColor, 1, 0.35, 0.35)
    end
    r, g, b = S.ResolveColor(r, g, b)

    local thick = tonumber(p.inkThickness) or 4
    s.core:SetStartPoint("BOTTOMLEFT", UIParent, x1, y1)
    s.core:SetEndPoint("BOTTOMLEFT", UIParent, x2, y2)
    s.core:SetThickness(thick)
    s.core:SetVertexColor(r + (1 - r) * 0.35, g + (1 - g) * 0.35, b + (1 - b) * 0.35, 1)
    s.core:SetAlpha(1)
    s.core:Show()
    if p.inkGlow then
        s.glow:SetStartPoint("BOTTOMLEFT", UIParent, x1, y1)
        s.glow:SetEndPoint("BOTTOMLEFT", UIParent, x2, y2)
        s.glow:SetThickness(thick * 3)
        s.glow:SetVertexColor(r, g, b, 0.4)
        s.glow:SetAlpha(1)
        s.glow:Show()
    else
        s.glow:Hide()
    end
    s.alpha = 1
end

E.AddInteractiveTicker(function(dt, now)
    local p = E.P()
    if not p then return false end
    if not p.inkEnabled or not E.Allowed() then
        if ink.count > 0 then CursorGlow:ClearInk() end
        ink.penOn = false
        return false
    end

    -- The settings preview draws with the ghost cursor so Ink Mode shows on the stage
    local previewPen = CursorGlow.previewInk
    local drawing = E.Allowed() and (previewPen or ink.penOn or ModifierHeld(p))
        and not (IsMouselooking and IsMouselooking())
    if drawing then
        local x, y
        if previewPen then x, y = E.Cursor() else x, y = E.RealCursor() end
        if ink.lastX then
            local d = E.Dist(ink.lastX, ink.lastY, x, y)
            if d >= 2 then
                AddSegment(p, ink.lastX, ink.lastY, x, y, now)
                ink.lastX, ink.lastY = x, y
            end
        else
            ink.lastX, ink.lastY = x, y
        end
    else
        ink.lastX = nil
    end

    -- Fade out old strokes. A fade time of 0 keeps them until /cgink clear.
    local fade = tonumber(p.inkFade) or 4
    local any = false
    if ink.count > 0 and fade > 0 then
        for i = 1, #ink.segs do
            local s = ink.segs[i]
            if s.alpha >= 0 then
                any = true
                if fade > 0 then
                    local left = fade - (now - s.t)
                    if left <= 0 then
                        HideSeg(s)
                    elseif left < INK_FADE_TAIL then
                        local a = left / INK_FADE_TAIL
                        s.core:SetAlpha(a)
                        s.glow:SetAlpha(a)
                        s.alpha = a
                    end
                end
            end
        end
        if not any then ink.count = 0 end
    end

    -- Stay awake while drawing, while strokes are fading, or while the pen is on
    return drawing or ink.penOn or (any and fade > 0)
end)

---------------------------------------------------------------------------
-- Snake
---------------------------------------------------------------------------

local SEG_SPACING   = 9
local START_LENGTH  = 14
local GROW_PER_FOOD = 4
local MAX_SEGMENTS  = 400
local MARGIN        = 30
local HEAD_SIZE     = 22
local BODY_SIZE     = 16
local EAT_RADIUS    = 22
local TURN_RATE     = 6.5   -- radians per second

local snake = {
    state = "idle",   -- idle, countdown, playing, over
    timer = 0,
    trail = {},       -- trail[1] is the newest point behind the head
    length = START_LENGTH,
    x = 0, y = 0, dir = 0, travel = 0,
    score = 0,
    foodX = 0, foodY = 0,
    body = {},
}

local overlay = E.frame
local headTex = E.NewTexture("OVERLAY")
local foodTex = E.NewTexture("OVERLAY")
local foodGlow = E.NewTexture("ARTWORK")

local bigText = overlay:CreateFontString(nil, "OVERLAY")
bigText:SetFont("Fonts\\FRIZQT__.TTF", 48, "THICKOUTLINE")
bigText:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
bigText:Hide()

local scoreText = overlay:CreateFontString(nil, "OVERLAY")
scoreText:SetFont("Fonts\\FRIZQT__.TTF", 22, "OUTLINE")
scoreText:SetPoint("TOP", UIParent, "TOP", 0, -90)
scoreText:Hide()

local helpText = overlay:CreateFontString(nil, "OVERLAY")
helpText:SetFont("Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
helpText:SetPoint("TOP", scoreText, "BOTTOM", 0, -6)
helpText:SetTextColor(0.8, 0.8, 0.8)
helpText:Hide()

local function BodyTex(i)
    local t = snake.body[i]
    if not t then
        t = E.NewTexture("ARTWORK")
        snake.body[i] = t
    end
    return t
end

local function HighScore()
    local g = CursorGlow.dbGlobal and CursorGlow.dbGlobal.global
    return g and g.snakeHigh or 0
end

local function SetHighScore(v)
    local g = CursorGlow.dbGlobal and CursorGlow.dbGlobal.global
    if g then g.snakeHigh = v end
end

local function UpdateScoreText()
    scoreText:SetText(string.format("Score: %d     Best: %d", snake.score, HighScore()))
end

local function HideSnake()
    headTex:Hide()
    foodTex:Hide()
    foodGlow:Hide()
    for i = 1, #snake.body do snake.body[i]:Hide() end
end

local function AreaBounds()
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    return MARGIN, MARGIN, W - MARGIN, H - MARGIN
end

local function PlaceFood()
    local x1, y1, x2, y2 = AreaBounds()
    local fx, fy
    for _ = 1, 20 do
        fx = x1 + 40 + random() * (x2 - x1 - 80)
        fy = y1 + 40 + random() * (y2 - y1 - 120)
        if E.Dist(fx, fy, snake.x, snake.y) > 120 then break end
    end
    snake.foodX, snake.foodY = fx, fy
end

local function SnakeColor(i, now)
    local p = E.P()
    if p.snakeRainbow then
        return S.ResolveColor(S.HSVtoRGB((i * 0.025 - now * 0.3) % 1, 0.85, 1))
    end
    return S.ResolveColor(S.UnpackColor(p.snakeColor, 0.3, 1, 0.4))
end

function CursorGlow:StartSnake()
    if UnitAffectingCombat("player") then
        self:Print("Snake can't start while you're in combat.")
        return
    end
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    snake.x, snake.y = W / 2, H / 2 - 60
    snake.dir = PI / 2
    snake.travel = 0
    snake.length = START_LENGTH
    snake.score = 0
    for i = #snake.trail, 1, -1 do snake.trail[i] = nil end
    for i = 1, START_LENGTH do
        snake.trail[i] = { x = snake.x, y = snake.y - i * SEG_SPACING }
    end
    PlaceFood()
    snake.state = "countdown"
    snake.timer = 3
    UpdateScoreText()
    scoreText:Show()
    helpText:SetText("Steer with your mouse. Don't hit the edges or yourself. /cgsnake to quit.")
    helpText:Show()
    bigText:SetTextColor(1, 0.85, 0.2)
    bigText:SetAlpha(1)
    bigText:Show()
    E.Wake()
end

local function EndSnake(message)
    snake.state = "over"
    snake.timer = 3
    HideSnake()
    helpText:Hide()
    bigText:SetText(message)
    bigText:SetAlpha(1)
    bigText:Show()
end

function E.SnakeRunning() return snake.state ~= "idle" end

function CursorGlow:StopSnake()
    if snake.state == "idle" then return end
    snake.state = "idle"
    HideSnake()
    bigText:Hide()
    scoreText:Hide()
    helpText:Hide()
end

local function GameOver()
    local best = HighScore()
    local msg = string.format("Game Over!  Score %d", snake.score)
    if snake.score > best then
        SetHighScore(snake.score)
        msg = msg .. "\n|cff55ff55New best!|r"
        UpdateScoreText()
    end
    bigText:SetTextColor(1, 0.35, 0.3)
    EndSnake(msg)

    local r, g, b = SnakeColor(0, GetTime())
    for _ = 1, 30 do
        local pt = E.Spawn(E.TexturePath("cg_dot"), snake.x, snake.y, 0.9, 12, r, g, b)
        if not pt then break end
        local a = random() * TWO_PI
        local spd = 80 + random() * 160
        pt.vx, pt.vy, pt.drag, pt.s1 = cos(a) * spd, sin(a) * spd, 2, 3
    end
end

local function EatFood()
    snake.score = snake.score + 1
    snake.length = min(snake.length + GROW_PER_FOOD, MAX_SEGMENTS)
    UpdateScoreText()
    local r, g, b = S.ResolveColor(1, 0.85, 0.3)
    for _ = 1, 14 do
        local pt = E.Spawn(E.TexturePath("cg_sparkle"), snake.foodX, snake.foodY, 0.6, 12, r, g, b)
        if not pt then break end
        local a = random() * TWO_PI
        pt.vx, pt.vy, pt.drag, pt.s1 = cos(a) * 150, sin(a) * 150, 3, 2
    end
    PlaceFood()
end

local function StepSnake(dt, now)
    local p = E.P()
    local cx, cy = E.RealCursor()

    -- Turn toward the cursor, limited so the snake curves instead of snapping
    local want = atan2(cy - snake.y, cx - snake.x)
    local diff = (want - snake.dir + PI) % TWO_PI - PI
    local maxTurn = TURN_RATE * dt
    if diff > maxTurn then diff = maxTurn elseif diff < -maxTurn then diff = -maxTurn end
    snake.dir = snake.dir + diff

    local speed = 210 * (tonumber(p.snakeSpeed) or 1) * min(1 + snake.score * 0.03, 2)
    local step = speed * dt
    snake.x = snake.x + cos(snake.dir) * step
    snake.y = snake.y + sin(snake.dir) * step

    -- Drop a trail point every SEG_SPACING of travel
    snake.travel = snake.travel + step
    while snake.travel >= SEG_SPACING do
        snake.travel = snake.travel - SEG_SPACING
        table.insert(snake.trail, 1, { x = snake.x, y = snake.y })
    end
    for i = #snake.trail, snake.length + 1, -1 do snake.trail[i] = nil end

    -- Walls
    local x1, y1, x2, y2 = AreaBounds()
    if snake.x < x1 or snake.x > x2 or snake.y < y1 or snake.y > y2 then
        GameOver()
        return
    end

    -- Self collision, skipping the neck
    for i = 6, #snake.trail do
        local t = snake.trail[i]
        if E.Dist(snake.x, snake.y, t.x, t.y) < BODY_SIZE * 0.55 then
            GameOver()
            return
        end
    end

    if E.Dist(snake.x, snake.y, snake.foodX, snake.foodY) < EAT_RADIUS then
        EatFood()
    end
end

local function DrawSnake(now)
    local dotPath = E.TexturePath("cg_dot")
    local n = #snake.trail
    for i = 1, n do
        local t = snake.trail[i]
        local tex = BodyTex(i)
        E.SetTex(tex, dotPath)
        local r, g, b = SnakeColor(i, now)
        local s = BODY_SIZE * (1 - 0.35 * (i / max(n, 1)))
        E.Place(tex, t.x, t.y, s * 1.6, s * 1.6, r, g, b, 1)
    end
    for i = n + 1, #snake.body do
        if snake.body[i]:IsShown() then snake.body[i]:Hide() end
    end

    E.SetTex(headTex, dotPath)
    local hr, hg, hb = SnakeColor(0, now)
    E.Place(headTex, snake.x, snake.y, HEAD_SIZE * 1.8, HEAD_SIZE * 1.8,
        hr + (1 - hr) * 0.4, hg + (1 - hg) * 0.4, hb + (1 - hb) * 0.4, 1)

    E.SetTex(foodTex, E.TexturePath("cg_sparkle"))
    E.SetTex(foodGlow, dotPath)
    foodTex:SetRotation(now * 2)
    local pulse = 1 + 0.15 * sin(now * 6)
    local fr, fg, fb = S.ResolveColor(1, 0.85, 0.3)
    E.Place(foodTex, snake.foodX, snake.foodY, 28 * pulse, 28 * pulse, fr, fg, fb, 1)
    E.Place(foodGlow, snake.foodX, snake.foodY, 60 * pulse, 60 * pulse, fr, fg, fb, 0.6)
end

E.AddInteractiveTicker(function(dt, now)
    local st = snake.state
    if st == "idle" then return false end

    if st == "countdown" then
        snake.timer = snake.timer - dt
        if snake.timer <= 0 then
            snake.state = "playing"
            bigText:SetText("GO!")
            snake.goTimer = 0.6
        else
            bigText:SetText(tostring(math.ceil(snake.timer)))
        end
        DrawSnake(now)
        return true
    end

    if st == "playing" then
        if snake.goTimer then
            snake.goTimer = snake.goTimer - dt
            if snake.goTimer <= 0 then
                snake.goTimer = nil
                bigText:Hide()
            end
        end
        StepSnake(dt, now)
        if snake.state == "playing" then DrawSnake(now) end
        return true
    end

    if st == "over" then
        snake.timer = snake.timer - dt
        if snake.timer <= 1 then bigText:SetAlpha(max(snake.timer, 0)) end
        if snake.timer <= 0 then
            CursorGlow:StopSnake()
            return false
        end
        return true
    end
    return false
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("MODIFIER_STATE_CHANGED")
ev:SetScript("OnEvent", function(_, event)
    local p = E.P()
    if not p then return end
    if event == "PLAYER_REGEN_DISABLED" then
        if snake.state == "countdown" or snake.state == "playing" then
            EndSnake("Combat! Game ended.")
            E.Wake()
        end
    elseif event == "MODIFIER_STATE_CHANGED" then
        if p.inkEnabled then E.Wake() end
    end
end)

E.OnRefresh(function()
    local p = E.P()
    if not p.inkEnabled then
        ink.penOn = false
    end
    E.Wake()
end)

E.OnInit(function(self)
    self:RegisterChatCommand("cgsnake", function()
        if snake.state == "countdown" or snake.state == "playing" then
            CursorGlow:StopSnake()
        else
            CursorGlow:StopSnake()
            CursorGlow:StartSnake()
        end
    end)
    self:RegisterChatCommand("cgink", function(input)
        local p = E.P()
        input = (input or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if input == "clear" then
            CursorGlow:ClearInk()
            return
        end
        if not p.inkEnabled then
            self:Print("Ink Mode is turned off. Turn it on under CursorGlow > Games.")
            return
        end
        ink.penOn = not ink.penOn
        ink.lastX = nil
        self:Print(ink.penOn and "Pen on. Move your mouse to draw. /cgink again to stop, /cgink clear to erase."
            or "Pen off.")
        E.Wake()
    end)
end)

---------------------------------------------------------------------------
-- Options: CursorGlow > Games
---------------------------------------------------------------------------

local Off = E.Off

local options = {
    name = "Games",
    type = "group",
    get = E.Get,
    set = E.Set,
    args = {
        inkHeader = { type = "header", name = "Ink Mode", order = 1 },
        ink = {
            type = "group", name = "Ink Mode", order = 2, inline = true,
            args = {
                inkIntro = {
                    type = "description", order = 0,
                    name = "Hold your modifier key and move the mouse to draw on your screen. Great for pointing things out while you screenshare. /cgink turns the pen on without holding a key, /cgink clear erases everything.",
                },
                inkEnabled = { type = "toggle", name = "Enable Ink Mode", order = 1 },
                inkModifier = {
                    type = "select", name = "Hold to Draw", order = 2,
                    values = { ALT = "Alt", CTRL = "Ctrl", SHIFT = "Shift" },
                    sorting = { "ALT", "CTRL", "SHIFT" },
                    desc = "Alt is the safest choice. Shift and Ctrl are used by a lot of game clicks.",
                    disabled = Off("inkEnabled"),
                },
                inkFade = {
                    type = "range", name = "Fade After (s)", order = 3, min = 0, max = 30, step = 1,
                    desc = "How long a stroke stays on screen. 0 keeps it until /cgink clear.",
                    disabled = Off("inkEnabled"),
                },
                inkThickness = {
                    type = "range", name = "Line Thickness", order = 4, min = 1, max = 12, step = 0.5,
                    disabled = Off("inkEnabled"),
                },
                inkGlow = { type = "toggle", name = "Glowing Ink", order = 5, disabled = Off("inkEnabled") },
                inkRainbow = { type = "toggle", name = "Rainbow Ink", order = 6, disabled = Off("inkEnabled") },
                inkColor = {
                    type = "color", name = "Ink Color", order = 7,
                    get = E.ColorGet, set = E.ColorSet,
                    disabled = function() local p = E.P() return not p.inkEnabled or p.inkRainbow end,
                },
                inkClear = {
                    type = "execute", name = "Clear Drawing", order = 8,
                    func = function() CursorGlow:ClearInk() end,
                },
            },
        },

        snakeHeader = { type = "header", name = "Snake", order = 3 },
        snake = {
            type = "group", name = "Snake", order = 4, inline = true,
            args = {
                snakeIntro = {
                    type = "description", order = 0,
                    name = "Something to do while you sit in queue. Type /cgsnake or click Play. Steer with your mouse, eat the gold stars, and don't hit the edges or your own tail. The game ends if you enter combat.",
                },
                snakePlay = {
                    type = "execute", name = "Play Snake", order = 1,
                    func = function()
                        CursorGlow:StopSnake()
                        CursorGlow:StartSnake()
                        -- Close the settings window so it isn't in the way
                        if SettingsPanel and SettingsPanel:IsShown() and HideUIPanel then
                            HideUIPanel(SettingsPanel)
                        end
                    end,
                },
                snakeBest = {
                    type = "description", order = 2, fontSize = "medium",
                    name = function() return "Your best score: |cffffd100" .. HighScore() .. "|r" end,
                },
                snakeSpeed = {
                    type = "range", name = "Speed", order = 3, min = 0.5, max = 2, step = 0.1,
                },
                snakeRainbow = { type = "toggle", name = "Rainbow Snake", order = 4 },
                snakeColor = {
                    type = "color", name = "Snake Color", order = 5,
                    get = E.ColorGet, set = E.ColorSet,
                    disabled = function() return E.P().snakeRainbow end,
                },
                snakeReset = {
                    type = "execute", name = "Reset Best Score", order = 6,
                    confirm = true, confirmText = "Reset your best Snake score to 0?",
                    func = function() SetHighScore(0) end,
                },
            },
        },
    },
}

E.AddOptionsPage("CursorGlow Games", "Games", 40, options)
