-- CursorGlow Custom Cursor
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- Replaces the game's glove with CursorGlow's own cursor icons.
--
-- How it works, because WoW has no API for changing the cursor art:
--   1. The game is switched to its software cursor (HardwareCursor = 0), the only
--      kind an addon can hide. The player's original setting is saved in the
--      account database until the client confirms it has been restored.
--   2. The glove is hidden with SetCursor every frame, and an icon is drawn at the
--      mouse position, lined up so the icon's tip is exactly where you click.
--   3. WoW won't let SetCursor work over the 3D world, so a click-through layer sits
--      just above the world. It passes mouse movement through so mouseover still works.
--   4. The icon is chosen without reading any English text, so it works in every
--      language: the cursor names Blizzard's own UI sets, unit checks for enemies,
--      corpses and NPCs, and the game's own profession names for gathering nodes.
--      Inside instances Midnight hides some unit info; the cursor falls back to
--      the pointer there.
--
-- Load after CursorGlow_Engine.lua in the TOC.

local CursorGlow = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local E = CursorGlow.engine
local S = CursorGlow.shared

local floor, min, max = math.floor, math.min, math.max
local UIParent, WorldFrame = UIParent, WorldFrame

local ART_DIR    = "Interface\\Addons\\CursorGlow\\Cursors\\"
local ATLAS_COLOR = ART_DIR .. "CursorsColor.png"
local ATLAS_MONO  = ART_DIR .. "CursorsMono.png"
local BLANK       = ART_DIR .. "Blank.tga"
local COLS, ROWS  = 8, 4
local POINTER_DIR = ART_DIR .. "Pointers\\"

-- Pointer art, one 256x256 PNG each in Cursors\Pointers. Used for the normal
-- pointer, and everywhere when "Change on Mouseover" is off. x, y is the tip
-- as a fraction of the image from its top left.
local POINTERS = {
    gauntlet = { file = "Gauntlet", name = "Gilded Gauntlet",      x = 0.031, y = 0.031 },
    arcane   = { file = "Arcane",   name = "Arcane Gauntlet",      x = 0.035, y = 0.035 },
    undead   = { file = "Undead",   name = "Plaguebone Claw",      x = 0.035, y = 0.031 },
    holy     = { file = "Holy",     name = "Lightforged Gauntlet", x = 0.031, y = 0.031 },
    rogue    = { file = "Rogue",    name = "Shadowstrike Grip",    x = 0.031, y = 0.031 },
    druid    = { file = "Druid",    name = "Wildwood Grip",        x = 0.035, y = 0.031 },
    -- Elemental set
    frost    = { file = "Frost",    name = "Frost Shard",          x = 0.016, y = 0.012 },
    phoenix  = { file = "Phoenix",  name = "Phoenix Quill",        x = 0.012, y = 0.012 },
    fel      = { file = "Fel",      name = "Fel Bone Spike",       x = 0.016, y = 0.012 },
    scepter  = { file = "Scepter",  name = "Arcane Scepter",       x = 0.012, y = 0.012 },
    wildwood = { file = "Wildwood", name = "Wildwood Staff",       x = 0.012, y = 0.012 },
    void     = { file = "Void",     name = "Void Rune Blade",      x = 0.012, y = 0.012 },
}
local POINTER_ORDER = { "class", "gauntlet", "arcane", "undead", "holy", "rogue", "druid",
    "frost", "phoenix", "fel", "scepter", "wildwood", "void", "classic", "none" }
local GAUNTLET_KEYS = { gauntlet = true, arcane = true, undead = true, holy = true, rogue = true, druid = true }

local rings = CursorGlow.collections
for i = 2, #rings.order do
    local name = rings.order[i]
    local key = "ring_" .. name
    POINTERS[key] = { name = name, ring = name, x = .5, y = .5,
        image = "Interface\\AddOns\\CursorGlow\\Collections\\" .. name .. ".tga" }
    table.insert(POINTER_ORDER, #POINTER_ORDER - 1, key)
end

-- "None (Effects Only)": the glove is hidden and nothing is drawn in its place,
-- so your glow and effects are your cursor. The click point is the center of
-- the glow. If the glow shape is also None, the Classic Arrow is used instead
-- so the cursor can never vanish completely.
local NO_POINTER = { none = true, name = "None (Effects Only)", x = 0.5, y = 0.5 }

-- "Match My Class" picks one of the pointers above for each class
local CLASS_POINTERS = {
    MAGE = "arcane", EVOKER = "arcane",
    DEATHKNIGHT = "undead", WARLOCK = "undead",
    PALADIN = "holy", PRIEST = "holy",
    ROGUE = "rogue", DEMONHUNTER = "rogue",
    DRUID = "druid", SHAMAN = "druid", HUNTER = "druid",
    WARRIOR = "gauntlet", MONK = "gauntlet",
}

---------------------------------------------------------------------------
-- Icons
-- index is the tile in the atlas. x, y is the click point as a fraction of the
-- tile from its top left. "dot" icons have no sharp tip, so a small dot can mark
-- the click point for them.
---------------------------------------------------------------------------

local TIP = 0.1
local ICONS = {
    point    = { index = 0,  x = 0.078, y = 0.066 },
    cast     = { index = 1,  x = 0.078, y = 0.066 },
    aim      = { index = 2,  x = 0.5,   y = 0.5 },
    attack   = { index = 3,  x = 0.172, y = 0.172 },
    skin     = { index = 4,  x = 0.180, y = 0.180 },
    mine     = { index = 5,  x = 0.254, y = 0.254 },
    herb     = { index = 6,  x = 0.070, y = 0.066 },
    fish     = { index = 7,  x = TIP,   y = TIP, dot = true },
    lock     = { index = 8,  x = 0.219, y = 0.184 },
    interact = { index = 9,  x = TIP,   y = TIP, dot = true },
    talk     = { index = 10, x = TIP,   y = TIP, dot = true },
    buy      = { index = 11, x = TIP,   y = TIP, dot = true },
    loot     = { index = 12, x = TIP,   y = TIP, dot = true },
    repair   = { index = 13, x = 0.375, y = 0.090 },
    grab     = { index = 14, x = TIP,   y = TIP, dot = true },
    text     = { index = 15, x = 0.5,   y = 0.5 },
    move     = { index = 16, x = 0.5,   y = 0.5 },
    resize   = { index = 17, x = 0.5,   y = 0.5 },
    blocked  = { index = 18, x = TIP,   y = TIP, dot = true },
    inspect  = { index = 19, x = 0.191, y = 0.176 },
    mail     = { index = 20, x = TIP,   y = TIP, dot = true },
    travel   = { index = 21, x = TIP,   y = TIP, dot = true },
    quest    = { index = 22, x = TIP,   y = TIP, dot = true },
    turnin   = { index = 23, x = TIP,   y = TIP, dot = true },
    trainer  = { index = 24, x = TIP,   y = TIP, dot = true },
}

-- Blizzard cursor names (from SetCursor and Enum.Cursormode) to our icons.
-- Names are lowercased with the path, underscores, ".blp", ".crosshair" and a
-- trailing "cursor" removed, so "ATTACK_CURSOR" and "AttackCursor" both become "attack".
local GAME_CURSORS = {
    point = "point", gauntlet = "point", normal = "point", mappin = "point", ping = "point",
    cast = "cast", gauntletcast = "cast", enchant = "cast",
    crosshair = "aim", targeting = "aim",
    buy = "buy", sell = "buy", vendor = "buy",
    attack = "attack",
    interact = "interact", cogwheel = "interact", vehicle = "interact", driver = "interact",
    directions = "interact", signpost = "interact",
    speak = "talk", gossip = "talk", innkeeper = "talk",
    inspect = "inspect",
    pickup = "grab", openhand = "grab", item = "grab", itemtarget = "grab",
    grabbinghand = "grab", holdinghand = "grab",
    taxi = "travel", flight = "travel",
    trainer = "trainer",
    mine = "mine",
    skin = "skin", skinhorde = "skin", skinalliance = "skin", engineerskin = "skin",
    gather = "herb", herbalism = "herb",
    lock = "lock", unlock = "lock", pickpocket = "lock",
    mail = "mail",
    lootall = "loot", loot = "loot",
    repair = "repair", repairnpc = "repair",
    fishing = "fish", fish = "fish",
    ibeam = "text",
    uimove = "move", move = "move",
    uiresize = "resize", resize = "resize",
    notallowed = "blocked", unable = "blocked",
    quest = "quest", campaignquest = "quest", questlegendary = "quest", questimportant = "quest",
    questmeta = "quest", questrepeatable = "quest", questrecurring = "quest",
    questturnin = "turnin", campaignquestturnin = "turnin", questlegendaryturnin = "turnin",
    questimportantturnin = "turnin", questmetaturnin = "turnin", questrecurringturnin = "turnin",
}

local THEMES = {
    natural = { name = "Natural Colors" },
    gold    = { name = "Gold",   color = { 1, 0.82, 0.35 } },
    silver  = { name = "Silver", color = { 0.88, 0.92, 1 } },
    fel     = { name = "Fel",    color = { 0.45, 1, 0.3 } },
    frost   = { name = "Frost",  color = { 0.55, 0.85, 1 } },
    blood   = { name = "Blood",  color = { 1, 0.3, 0.3 } },
    void    = { name = "Void",   color = { 0.75, 0.45, 1 } },
    class   = { name = "Class Color" },
    glow    = { name = "Match My Glow" },
    custom  = { name = "Custom Color" },
}
local THEME_ORDER = { "natural", "gold", "silver", "fel", "frost", "blood", "void", "class", "glow", "custom" }

E.AddDefaults({
    cursorEnabled = false,
    cursorSize = 56,
    cursorTheme = "natural",
    cursorPointer = "class",
    cursorContextual = true,
    cursorColor = { 1, 1, 1 },
    cursorHideMethod = "standard",
    cursorShowErrors = true,
    cursorClickDot = true,
    cursorSmartWorld = true,
})

local function P() return E.P() end

local function Readable(v)
    return E.Readable(v)
end

-- Calls fn safely and only returns a value addons are allowed to read
local function Safe(fn, ...)
    if not fn then return nil end
    local ok, v = pcall(fn, ...)
    if ok and Readable(v) then return v end
    return nil
end

local function NormalizeCursorName(name)
    if not Readable(name) or type(name) ~= "string" then return nil, false end
    local key = name:lower():gsub("\\", "/"):match("[^/]+$") or ""
    key = key:gsub("%.crosshair$", ""):gsub("%.blp$", ""):gsub("[_%s]", "")
    key = key:gsub("cursor$", "")
    local isError = false
    if key:find("error$") then
        isError = true
        key = key:gsub("error$", "")
    end
    return key, isError
end

-- Enum.Cursormode number to icon
local MODE_ICONS = {}
if Enum and Enum.Cursormode then
    for name, value in pairs(Enum.Cursormode) do
        local key = NormalizeCursorName(name)
        if key and GAME_CURSORS[key] then MODE_ICONS[value] = GAME_CURSORS[key] end
    end
end

---------------------------------------------------------------------------
-- Frames
---------------------------------------------------------------------------

local cursorFrame = CreateFrame("Frame", nil, UIParent)
cursorFrame:SetFrameStrata("TOOLTIP")
cursorFrame:SetFrameLevel(120)
cursorFrame:EnableMouse(false)
cursorFrame:Hide()

local icon = cursorFrame:CreateTexture(nil, "OVERLAY")
icon:SetAllPoints()

local clickDot = cursorFrame:CreateTexture(nil, "OVERLAY", nil, 2)
clickDot:SetSize(3, 3)
clickDot:SetColorTexture(1, 1, 1, 1)
clickDot:Hide()

-- Click-through layer over the world. While the mouse is over bare world the game
-- ignores SetCursor; with this layer under the mouse it counts as UI, so the glove
-- can be hidden. It has to sit high enough to be the frame the mouse is over, so
-- it uses FULLSCREEN_DIALOG. Clicks pass straight through to the world, and mouse
-- movement propagates so mouseover, nameplates and tooltips keep working.
local worldLayer

local function BuildWorldLayer()
    if worldLayer then return true end
    local f = CreateFrame("Frame", nil, WorldFrame)
    if not (f.SetMouseMotionEnabled and f.SetMouseClickEnabled and f.SetPropagateMouseMotion) then
        return false
    end
    f:SetAllPoints(WorldFrame)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel((WorldFrame:GetFrameLevel() or 0) + 1)
    f:SetMouseClickEnabled(false)
    f:SetMouseMotionEnabled(true)
    f:SetPropagateMouseMotion(true)
    if f.SetPropagateMouseClicks then f:SetPropagateMouseClicks(true) end
    if f.EnableMouseWheel then f:EnableMouseWheel(false) end
    f:Hide()
    worldLayer = f
    return true
end

---------------------------------------------------------------------------
-- Hardware cursor setting, with verified restoration
---------------------------------------------------------------------------

local function GlobalDB()
    return CursorGlow.dbGlobal and CursorGlow.dbGlobal.global
end

local function GetHardwareCVar()
    local read = (C_CVar and C_CVar.GetCVar) or GetCVar
    if not read then return nil end
    local ok, v = pcall(read, "HardwareCursor")
    if ok then return v end
end

local function SetHardwareCVar(v)
    local set = (C_CVar and C_CVar.SetCVar) or SetCVar
    if set then pcall(set, "HardwareCursor", v) end
end

local function CursorFlag(v)
    if v == "0" or v == "false" or v == false or v == 0 then return 0 end
    if v == "1" or v == "true" or v == true or v == 1 then return 1 end
end

local function UsingSoftwareCursor()
    return CursorFlag(GetHardwareCVar()) == 0
end

-- Keep the original value until the game confirms it, even across reloads.
local function RestoreHardwareCursor()
    local g = GlobalDB()
    if not g or g.cursorSavedHardware == nil then return true end
    local wanted = CursorFlag(g.cursorSavedHardware)
    if not wanted then return false end
    if CursorFlag(GetHardwareCVar()) ~= wanted then
        SetHardwareCVar(tostring(wanted))
        if CursorFlag(GetHardwareCVar()) ~= wanted then return false end
    end
    g.cursorSavedHardware = nil
    return true
end

local function UseSoftwareCursor()
    if UsingSoftwareCursor() then return true end
    local g = GlobalDB()
    local current = GetHardwareCVar()
    if CursorFlag(current) ~= 1 or not g then return false end
    if g and g.cursorSavedHardware == nil then g.cursorSavedHardware = current end
    SetHardwareCVar("0")
    return UsingSoftwareCursor()
end

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------

local active = false        -- feature is running
local hiding = false        -- we are inside our own SetCursor call
local glovehidden = false
local uiCursor, uiCursorError = nil, false  -- last cursor Blizzard's UI asked for
local lastFocus
local dirty = true
local evalAcc = 0
local current = { name = "point", err = false }
local professionNames = {}

local function TopFocus()
    if GetMouseFoci then
        local foci = GetMouseFoci()
        if type(foci) == "table" then
            for _, f in ipairs(foci) do
                if f ~= worldLayer then return f end
            end
        end
        return nil
    end
    if GetMouseFocus then
        local f = GetMouseFocus()
        if f ~= worldLayer then return f end
    end
    return nil
end

local function IsWorld(focus)
    return focus == nil or focus == WorldFrame or focus == worldLayer
end

---------------------------------------------------------------------------
-- Picking the icon
---------------------------------------------------------------------------

-- Gathering skills by spell and skill line, so the names come from the game in
-- the player's language
local PROFESSIONS = {
    { icon = "mine", spells = { 2575 }, skillLines = { 186 }, corpse = { "UNIT_SKINNABLE_ROCK" } },
    { icon = "herb", spells = { 2366 }, skillLines = { 182 }, corpse = { "UNIT_SKINNABLE_HERB" } },
    { icon = "skin", spells = { 8613 }, skillLines = { 393 },
      corpse = { "UNIT_SKINNABLE_LEATHER", "UNIT_SKINNABLE_BOLTS" }, fallback = { "skinnable" } },
    { icon = "fish", spells = { 7620 }, skillLines = { 356 } },
    { icon = "lock", spells = { 1804 }, skillLines = { 633 } },
}

local function LoadProfessionNames()
    wipe(professionNames)
    for _, prof in ipairs(PROFESSIONS) do
        local names = {}
        for _, id in ipairs(prof.spells) do
            local n = (C_Spell and C_Spell.GetSpellName and Safe(C_Spell.GetSpellName, id))
                or (GetSpellInfo and Safe(GetSpellInfo, id))
            if type(n) == "string" and n ~= "" then names[#names + 1] = n:lower() end
        end
        if C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName then
            for _, id in ipairs(prof.skillLines) do
                local n = Safe(C_TradeSkillUI.GetTradeSkillDisplayName, id)
                if type(n) == "string" and n ~= "" then names[#names + 1] = n:lower() end
            end
        end
        -- The corpse tooltip lines the game uses ("Skinnable", "Requires Herbalism"
        -- and so on), in the player's language
        for _, key in ipairs(prof.corpse or {}) do
            local text = _G[key]
            if type(text) == "string" and text ~= "" then
                names[#names + 1] = text:lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            end
        end
        for _, text in ipairs(prof.fallback or {}) do names[#names + 1] = text end
        professionNames[#professionNames + 1] = { icon = prof.icon, names = names }
    end
end

-- Lowercased text of every tooltip line, or "" when none can be read
local function TooltipText(data)
    if not Readable(data) or type(data) ~= "table" then return "" end
    local lines = data.lines
    if not Readable(lines) or type(lines) ~= "table" then return "" end
    local parts = {}
    for _, l in ipairs(lines) do
        if Readable(l) and type(l) == "table" then
            local left = l.leftText
            if Readable(left) and type(left) == "string" then parts[#parts + 1] = left:lower() end
        end
    end
    return table.concat(parts, "\n")
end

local function ProfessionIn(text)
    if text == "" then return nil end
    for _, prof in ipairs(professionNames) do
        for _, n in ipairs(prof.names) do
            if text:find(n, 1, true) then return prof.icon end
        end
    end
    return nil
end

local worldTooltipText = ""

local function UnitIcon()
    if not Safe(UnitExists, "mouseover") then return nil end
    local dead = Safe(UnitIsDeadOrGhost, "mouseover")
    if dead then
        local guid = Safe(UnitGUID, "mouseover")
        if guid and CanLootUnit then
            local ok, hasLoot, canLoot = pcall(CanLootUnit, guid)
            if ok and Readable(hasLoot) and Readable(canLoot) and hasLoot and canLoot then return "loot" end
        end
        -- Skinnable, or a corpse for herbalists, miners or engineers
        local text = worldTooltipText
        if text == "" and C_TooltipInfo and C_TooltipInfo.GetUnit then
            text = TooltipText(Safe(C_TooltipInfo.GetUnit, "mouseover"))
        end
        local prof = ProfessionIn(text)
        if prof == "skin" or prof == "herb" or prof == "mine" then return prof end
        return "point"
    end
    if Safe(UnitCanAttack, "player", "mouseover") then return "attack" end
    if Safe(UnitIsPlayer, "mouseover") then return "point" end
    -- Pets, guardians and companions: the game shows a plain pointer on these
    if Safe(UnitPlayerControlled, "mouseover") then return "point" end
    local reaction = Safe(UnitReaction, "mouseover", "player")
    -- Hostile even when the attack check can't be read (Midnight hides some of it in combat)
    if type(reaction) == "number" and reaction <= 3 then return "attack" end
    if Safe(UnitIsFriend, "player", "mouseover") or (type(reaction) == "number" and reaction >= 4) then
        return "talk"
    end
    return "point"
end

-- What the world tooltip is showing right now, read fresh each time so an old
-- tooltip can never stick to the wrong thing
local function ReadWorldTooltip()
    if C_TooltipInfo and C_TooltipInfo.GetWorldCursor then
        local data = Safe(C_TooltipInfo.GetWorldCursor)
        local kind = type(data) == "table" and Readable(data.type) and data.type or nil
        return TooltipText(data), kind
    end
    return worldTooltipText, nil
end

-- Gathering nodes and fishing pools show their name first and the profession
-- line a moment later. A new object gets a short moment to settle before the
-- cogwheel shows, and an object that has shown a profession keeps that icon.
local SETTLE = 0.25
local knownObjects, knownCount = {}, 0
local objectName, objectSince = nil, 0

local function ObjectIcon(text)
    local name = text:match("^[^\n]*") or text
    local prof = ProfessionIn(text)
    if prof then
        if not knownObjects[name] then
            knownCount = knownCount + 1
            if knownCount > 300 then wipe(knownObjects) knownCount = 1 end
        end
        knownObjects[name] = prof
        objectName = name
        return prof
    end
    if knownObjects[name] then return knownObjects[name] end
    local now = GetTime()
    if name ~= objectName then objectName, objectSince = name, now end
    if now - objectSince < SETTLE then return "point" end
    return "interact"
end

local function WorldIcon()
    local text, kind = ReadWorldTooltip()
    worldTooltipText = text
    local unitIcon = UnitIcon()
    if unitIcon then return unitIcon end
    -- A unit or corpse whose mouseover we lost for a moment: never the cogwheel
    local TOOLTIP_TYPES = Enum and Enum.TooltipDataType
    if TOOLTIP_TYPES and kind ~= nil then
        if kind == TOOLTIP_TYPES.Unit then return "point" end
        if kind == TOOLTIP_TYPES.Corpse then
            local prof = ProfessionIn(text)
            if prof == "skin" or prof == "herb" or prof == "mine" then return prof end
            return "point"
        end
    end
    local p = P()
    if p.cursorSmartWorld and text ~= "" then
        return ObjectIcon(text)
    end
    objectName = nil
    return "point"
end

local function UiIcon(focus)
    if uiCursor then return uiCursor, uiCursorError end
    local f = focus
    for _ = 1, 4 do
        if not f or f == UIParent then break end
        if f.IsObjectType and f:IsObjectType("EditBox") then return "text", false end
        f = f.GetParent and f:GetParent()
    end
    return "point", false
end

local function PickIcon()
    if Safe(SpellIsTargeting) then return "aim", false end
    local held = GetCursorInfo and Safe(GetCursorInfo)
    if held then
        if held == "spell" then return "cast", false end
        return "grab", false
    end
    local focus = TopFocus()
    if focus ~= lastFocus then
        lastFocus = focus
        -- Blizzard's UI sets its cursor on enter and resets it on leave; a new
        -- frame under the mouse means any old one no longer applies
        uiCursor, uiCursorError = nil, false
    end
    if IsWorld(focus) then
        if uiCursor then return uiCursor, uiCursorError end
        return WorldIcon(), false
    end
    return UiIcon(focus)
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function ThemeColor(p)
    local theme = THEMES[p.cursorTheme] or THEMES.natural
    if p.cursorTheme == "natural" then return nil end
    if theme.color then return theme.color[1], theme.color[2], theme.color[3] end
    if p.cursorTheme == "class" then
        local _, classFile = UnitClass("player")
        local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
        if c then return c.r, c.g, c.b end
        return 1, 1, 1
    end
    if p.cursorTheme == "glow" then return S.UnpackColor(p.color, 1, 1, 1) end
    return S.UnpackColor(p.cursorColor, 1, 1, 1)
end

local paintedName, paintedTheme, paintedErr, paintedPointer

-- The premium pointer in use for this icon, or nil to use the mouseover icon set
local function PointerFor(p, name)
    local key = p.cursorPointer
    if key == "classic" then return nil end
    if key == "none" then
        -- Effects Only still needs a visible pointer while the glow is hidden.
        if p.texture == "none" or p.opacity == 0 or not S.texture:IsVisible()
            or S.texture:GetAlpha() == 0 or S.frame:GetAlpha() == 0 then return nil end
        if name == "point" or not p.cursorContextual then return NO_POINTER end
        return nil
    end
    if key == "class" then
        local _, classFile = UnitClass("player")
        key = classFile and CLASS_POINTERS[classFile] or "gauntlet"
    end
    local ptr = POINTERS[key] or POINTERS.gauntlet
    if name == "point" or not p.cursorContextual then return ptr end
    return nil
end

-- Where the click lands for the icon being shown
local function Hotspot(p, name)
    return PointerFor(p, name) or ICONS[name] or ICONS.point
end

local function Paint(name, err)
    local p = P()
    local info = ICONS[name] or ICONS.point
    local theme = p.cursorTheme or "natural"
    local ptr = PointerFor(p, name)
    if name == paintedName and theme == paintedTheme and err == paintedErr and ptr == paintedPointer then return end
    paintedName, paintedTheme, paintedErr, paintedPointer = name, theme, err, ptr

    if ptr and (ptr.none or ptr.ring) then
        icon:SetAlpha(0)
        return
    end

    if ptr then
        icon:SetTexture(POINTER_DIR .. ptr.file .. ".png")
        icon:SetTexCoord(0, 1, 0, 1)
        icon:SetVertexColor(1, 1, 1)
        icon:SetDesaturated(err and true or false)
        icon:SetAlpha(err and 0.55 or 1)
        return
    end

    local col, row = info.index % COLS, floor(info.index / COLS)
    -- Half a texel inset keeps neighbouring tiles from bleeding in
    local u = 1 / (COLS * 128)
    local v = 1 / (ROWS * 128)
    icon:SetTexture(theme == "natural" and ATLAS_COLOR or ATLAS_MONO)
    icon:SetTexCoord(col / COLS + u * 0.5, (col + 1) / COLS - u * 0.5,
        row / ROWS + v * 0.5, (row + 1) / ROWS - v * 0.5)

    local r, g, b = ThemeColor(p)
    if r then
        icon:SetVertexColor(S.ResolveColor(r, g, b))
    else
        icon:SetVertexColor(1, 1, 1)
    end
    -- Can't do it right now (out of range, missing tool): dim and desaturate
    icon:SetDesaturated(err and true or false)
    icon:SetAlpha(err and 0.55 or 1)
end

local function HideGlove()
    if hiding then return end
    local p = P()
    hiding = true
    local ok
    local method = p.cursorHideMethod
    if method == "mode" and SetCursorByMode and Enum and Enum.Cursormode and Enum.Cursormode.NoCursor then
        ok = pcall(SetCursorByMode, Enum.Cursormode.NoCursor)
    elseif method == "texture" then
        ok = pcall(SetCursor, BLANK)
    else
        ok = pcall(SetCursor, "NO_CURSOR")
    end
    hiding = false
    glovehidden = ok and true or false
    CursorGlow._cursorLastHide = ok and "ok" or "failed"
end

local function ShowGlove()
    if not glovehidden then return end
    hiding = true
    if ResetCursor then pcall(ResetCursor) else pcall(SetCursor, nil) end
    hiding = false
    glovehidden = false
end

function CursorGlow:RingPointerActive()
    local p = active and P()
    local ptr = p and POINTERS[p.cursorPointer]
    return ptr and ptr.ring or nil
end

local function Suspend()
    rings.pointer.Hide()
    cursorFrame:Hide()
    ShowGlove()
    if worldLayer then worldLayer:Hide() end
end

local function OnUpdate(_, dt)
    local p = P()
    if not active or not p then return end
    if not UIParent:IsShown() then
        Suspend()
        return
    end
    if IsMouselooking and IsMouselooking() then
        rings.pointer.Hide()
        -- The game hides the cursor while turning the camera anyway
        cursorFrame:Hide()
        return
    end
    if worldLayer and not worldLayer:IsShown() then worldLayer:Show() end

    evalAcc = evalAcc + dt
    if dirty or evalAcc >= 0.05 then
        evalAcc, dirty = 0, false
        local name, err = PickIcon()
        if err and not p.cursorShowErrors then err = false end
        current.name, current.err = name, err
        Paint(name, err)
    end

    local x, y = E.RealCursor()
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    if x < 0 or y < 0 or x > W or y > H then
        Suspend()
        return
    end

    local size = p.cursorSize or 36
    local info = Hotspot(p, current.name)
    cursorFrame:ClearAllPoints()
    cursorFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x - size * info.x, y + size * info.y)
    if info.ring then
        rings.Hide()
        S.texture:Hide()
        rings.pointer.Draw(cursorFrame,p,x,y,dt,GetTime(),false,
            UnitAffectingCombat("player"),0,info.ring)
    else
        rings.pointer.Hide()
    end
    if info.dot and p.cursorClickDot then
        clickDot:ClearAllPoints()
        clickDot:SetPoint("CENTER", cursorFrame, "TOPLEFT", size * info.x, -size * info.y)
        if not clickDot:IsShown() then clickDot:Show() end
    elseif clickDot:IsShown() then
        clickDot:Hide()
    end
    if not cursorFrame:IsShown() then cursorFrame:Show() end
    HideGlove()
end

local driver = CreateFrame("Frame", nil, UIParent)

---------------------------------------------------------------------------
-- Turning it on and off
---------------------------------------------------------------------------

local function Stop()
    active = false
    driver:SetScript("OnUpdate", nil)
    Suspend()
    return RestoreHardwareCursor()
end

local function Start()
    if active then return true end
    if not (SetCursor and BuildWorldLayer()) then
        CursorGlow:Print(CursorGlow.Translate("Cursor not supported"))
        return false
    end
    if not UseSoftwareCursor() then
        RestoreHardwareCursor()
        CursorGlow:Print(CursorGlow.Translate("Software cursor unavailable"))
        return false
    end
    if #professionNames == 0 then LoadProfessionNames() end
    active = true
    dirty = true
    paintedName = nil
    driver:SetScript("OnUpdate", OnUpdate)
    return true
end

local loggingOut = false
local function Configure()
    if loggingOut then return end
    local p = P()
    if not p then return end
    cursorFrame:SetSize(p.cursorSize or 36, p.cursorSize or 36)
    paintedName, dirty = nil, true
    local want = p.cursorEnabled and p.operationMode ~= "disabled" and E.Allowed()
    if want then
        if not Start() then p.cursorEnabled = false end
    else
        Stop()
    end
end

CursorGlow.OnEffectsVisibility = Configure

function CursorGlow:FixCursor()
    if self.EndPreviewTrial then self.EndPreviewTrial() end
    local p = P()
    if p then p.cursorEnabled = false end
    local restored = Stop()
    if ResetCursor then pcall(ResetCursor) elseif SetCursor then pcall(SetCursor, nil) end
    E.NotifyAll()
    if restored then
        self:Print(self.Translate("Custom Cursor") .. "  " .. self.Translate("Off"))
    else
        self:Print(self.Translate("After combat, run /cgcursor fix"))
    end
end

---------------------------------------------------------------------------
-- Hooks and events
---------------------------------------------------------------------------

local function Observe(iconName, isError)
    if hiding then return end
    uiCursor, uiCursorError = iconName, isError and true or false
    lastFocus = TopFocus()
    dirty = true
    -- Blizzard just put its own cursor back; hide it again immediately
    if active and cursorFrame:IsShown() then HideGlove() end
end

if hooksecurefunc then
    if SetCursor then
        hooksecurefunc("SetCursor", function(name)
            if hiding then return end
            if name == nil then
                Observe(nil, false)
                return
            end
            local key, isError = NormalizeCursorName(name)
            Observe(key and GAME_CURSORS[key] or "point", isError)
        end)
    end
    if SetCursorByMode then
        hooksecurefunc("SetCursorByMode", function(mode)
            if hiding then return end
            Observe(Readable(mode) and MODE_ICONS[mode] or "point", false)
        end)
    end
    if ResetCursor then
        hooksecurefunc("ResetCursor", function()
            if hiding then return end
            Observe(nil, false)
        end)
    end
end

local ev = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "PLAYER_REGEN_ENABLED", "UPDATE_MOUSEOVER_UNIT",
    "CURSOR_CHANGED", "WORLD_CURSOR_TOOLTIP_UPDATE", "CURSOR_UPDATE", "SPELLS_CHANGED",
    "GLOBAL_MOUSE_DOWN", "GLOBAL_MOUSE_UP" }) do
    -- Some of these don't exist in every client; registering an unknown event errors
    pcall(ev.RegisterEvent, ev, event)
end
ev:SetScript("OnEvent", function(_, event)
    if not P() then return end
    if event == "PLAYER_LOGOUT" then
        loggingOut = true
        Stop()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if not active then RestoreHardwareCursor() end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        LoadProfessionNames()
        Configure()
        return
    end
    if event == "SPELLS_CHANGED" then
        LoadProfessionNames()
        return
    end
    if event == "WORLD_CURSOR_TOOLTIP_UPDATE" or event == "UPDATE_MOUSEOVER_UNIT" then
        local data = C_TooltipInfo and C_TooltipInfo.GetWorldCursor and Safe(C_TooltipInfo.GetWorldCursor)
        worldTooltipText = TooltipText(data)
    end
    dirty = true
    -- Clicks and cursor changes are when the game tends to bring the glove back
    if active and not hiding and UIParent:IsShown() then HideGlove() end
end)

if UIParent.HookScript then
    UIParent:HookScript("OnHide", Suspend)
end

E.OnRefresh(function()
    Configure()
end)

E.OnInit(function(self)
    -- A crash last session could have left the software cursor on with the
    -- feature off; put the player's own setting back
    local p = P()
    if not p.cursorEnabled then RestoreHardwareCursor() end

    self:RegisterChatCommand("cgcursor", function(input)
        input = ((input or ""):lower():gsub("^%s+", ""):gsub("%s+$", ""))
        if input == "fix" then
            self:FixCursor()
        elseif input == "status" then
            local foci = GetMouseFoci and GetMouseFoci()
            local first = type(foci) == "table" and foci[1] or (GetMouseFocus and GetMouseFocus())
            local where
            if first == nil then where = "nothing"
            elseif first == worldLayer then where = "CursorGlow world layer (good)"
            elseif first == WorldFrame then where = "WorldFrame (layer not on top)"
            else where = (first.GetName and first:GetName()) or "an unnamed UI frame" end
            self:Print(string.format("Custom Cursor: %s | HardwareCursor=%s | hide method=%s, last hide %s | icon=%s | mouse over: %s",
                active and "running" or "off", tostring(GetHardwareCVar()), tostring(P().cursorHideMethod),
                tostring(CursorGlow._cursorLastHide or "not tried"), tostring(current.name), where))
        elseif input == "on" or input == "off" then
            P().cursorEnabled = (input == "on")
            self:ApplySettings()
            E.NotifyAll()
            self:Print(self.Translate("Custom Cursor") .. "  " .. self.Translate(P().cursorEnabled and "On" or "Off"))
        else
            self:Print("/cgcursor on, /cgcursor off, /cgcursor status, or /cgcursor fix to put the game's normal cursor back.")
        end
    end)
end)

---------------------------------------------------------------------------
-- Options: CursorGlow > Custom Cursor
---------------------------------------------------------------------------

local Off = E.Off

local function ThemeValues()
    local v = {}
    for k, t in pairs(THEMES) do v[k] = t.name end
    return v
end

local function PointerValues()
    local v = { classic = "Classic Arrow", class = "Match My Class", none = NO_POINTER.name }
    for k, ptr in pairs(POINTERS) do
        v[k] = ptr.ring and ("Ring: " .. ptr.name) or GAUNTLET_KEYS[k] and ptr.name or ("Elemental: " .. ptr.name)
    end
    return v
end

local function PointerPreviewArgs(group)
    local args = {}
    for i, key in ipairs(POINTER_ORDER) do
        local ptr = POINTERS[key]
        local category = ptr and (ptr.ring and "rings" or GAUNTLET_KEYS[key] and "gloves" or "elemental")
        if category == group then
            args["pp" .. i] = {
                type = "description", order = i, width = 0.3,
                name = function() return P().cursorPointer == key and "|cffffd100" .. ptr.name .. "|r" or ptr.name end,
                pointerKey = key,
                image = ptr.image or POINTER_DIR .. ptr.file .. ".png", imageWidth = 64, imageHeight = 64,
            }
        end
    end
    return args
end

local PREVIEW = { "point", "attack", "loot", "talk", "mine", "herb", "skin", "fish", "buy", "repair", "interact", "cast" }

local function PreviewArgs()
    local args = {}
    for i, name in ipairs(PREVIEW) do
        local info = ICONS[name]
        local col, row = info.index % COLS, floor(info.index / COLS)
        args["p" .. i] = {
            type = "description", order = i, name = "", width = 0.3,
            image = ATLAS_COLOR, imageWidth = 40, imageHeight = 40,
            imageCoords = { col / COLS, (col + 1) / COLS, row / ROWS, (row + 1) / ROWS },
        }
    end
    return args
end

local options = {
    name = "Custom Cursor",
    type = "group",
    get = E.Get,
    set = E.Set,
    args = {
        intro = {
            type = "description", order = 0, fontSize = "medium",
            name = "Replace the game's glove with CursorGlow's own cursor icons. The icon changes for enemies, loot, NPCs, gathering nodes, vendors and more, in every game language.",
        },
        cursorEnabled = {
            type = "toggle", name = "Enable Custom Cursor", order = 1, width = "full",
            desc = "Switches the game to its software cursor so the glove can be hidden. Your original cursor setting is saved and restored when you turn this off.",
        },
        pointers = {
            type = "group", name = "Gauntlets", order = 1.1, inline = true,
            args = PointerPreviewArgs("gloves"),
        },
        elementalPointers = {
            type = "group", name = "Elemental", order = 1.15, inline = true,
            args = PointerPreviewArgs("elemental"),
        },
        ringPointers = {
            type = "group", name = "Rings", order = 1.17, inline = true,
            args = PointerPreviewArgs("rings"),
        },
        cursorPointer = {
            type = "select", name = "Pointer Style", order = 1.2, width = "full",
            desc = "Your everyday cursor. Match My Class picks the Arcane Gauntlet for Mages and Evokers, Plaguebone Claw for Death Knights and Warlocks, Lightforged for Paladins and Priests, Shadowstrike for Rogues and Demon Hunters, Wildwood for Druids, Shamans and Hunters, and the Gilded Gauntlet for Warriors and Monks.",
            values = PointerValues, sorting = POINTER_ORDER,
            disabled = Off("cursorEnabled"),
        },
        cursorContextual = {
            type = "toggle", name = "Change on Mouseover", order = 1.3, width = 1.5,
            desc = "Swap to an icon for what you're pointing at: a sword on enemies, a bag on loot, a pickaxe on ore, a speech bubble on NPCs and more. Turn this off to keep your pointer everywhere.",
            disabled = Off("cursorEnabled"),
        },
        preview = {
            type = "group", name = "Mouseover Icons", order = 2, inline = true,
            args = PreviewArgs(),
        },
        cursorTheme = {
            type = "select", name = "Mouseover Icon Theme", order = 3,
            desc = "Colors for the mouseover icons. Your pointer keeps its own colors.",
            values = ThemeValues, sorting = THEME_ORDER,
            disabled = function() local p = P() return not p.cursorEnabled or not p.cursorContextual end,
        },
        cursorColor = {
            type = "color", name = "Custom Color", order = 4,
            get = E.ColorGet, set = E.ColorSet,
            disabled = function() local p = P() return not p.cursorEnabled or p.cursorTheme ~= "custom" end,
        },
        cursorSize = {
            type = "range", name = "Size", order = 5, min = 20, max = 96, step = 1,
            disabled = Off("cursorEnabled"),
        },
        cursorClickDot = {
            type = "toggle", name = "Show Click Point", order = 6,
            desc = "Icons without a sharp tip, like the loot bag or speech bubble, get a tiny dot exactly where your click lands.",
            disabled = Off("cursorEnabled"),
        },
        cursorShowErrors = {
            type = "toggle", name = "Dim When Unavailable", order = 7,
            desc = "Grays the icon out when the game says you can't do that right now, like an out of range vendor.",
            disabled = Off("cursorEnabled"),
        },
        cursorSmartWorld = {
            type = "toggle", name = "Detect World Objects", order = 8,
            desc = "Shows pickaxe, herb, skinning, fishing and lockpick icons on gathering nodes, and a gear on other objects you can use.",
            disabled = Off("cursorEnabled"),
        },
        cursorHideMethod = {
            type = "select", name = "Hide Method", order = 9,
            desc = "How the glove is hidden. Leave this on Standard unless the glove still shows up next to your custom cursor.",
            values = { standard = "Standard", texture = "Transparent Texture", mode = "Cursor Mode" },
            sorting = { "standard", "texture", "mode" },
            disabled = Off("cursorEnabled"),
        },
        notesHeader = { type = "header", name = "Good to Know", order = 20 },
        notes = {
            type = "description", order = 21,
            name = "WoW doesn't let addons change the real cursor, so CursorGlow hides it and draws its own. At high frame rates it feels the same. At low frame rates, like 30 FPS in a big raid, it can trail your mouse slightly. Turn it off for those fights if that bothers you.\n\nInside dungeons and raids, Midnight hides some unit info from addons, so you'll see the plain pointer more often there.\n\nIf your cursor ever looks wrong, type |cffffd100/cgcursor fix|r to turn this off and put the game's normal cursor back.",
        },
        fix = {
            type = "execute", name = "Restore Normal Cursor", order = 22,
            func = function() CursorGlow:FixCursor() end,
        },
    },
}

E.AddOptionsPage("CursorGlow Cursor", "Custom Cursor", 5, options)

-- For testing
CursorGlow._cursorDebug = function()
    return { active = active, icon = current.name, err = current.err, hidden = glovehidden,
        pointer = paintedPointer and true or false,
        unitIcon = UnitIcon, worldIcon = WorldIcon, loadNames = LoadProfessionNames,
        setWorldText = function(t) worldTooltipText = t or "" end }
end
