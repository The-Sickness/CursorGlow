-- CursorGlow Spellbook (settings)
-- Made by Sharpedge_Gaming
-- v8.8 Midnight/Forever
--
-- CursorGlow's settings, laid out as a spellbook. Chapter tabs run down the
-- side. The left page lists the chapter's effects as spell icons over a
-- scrying pool, where a ghost cursor shows your glow live. The right page
-- shows the effect you picked: what it does in plain words, its on switch,
-- a Try It button and every option, each with a description under it.
--
-- The pages read the addon's existing option tables (the main file, Wacky
-- Effects, Custom Cursor, Celebrations, Themes and Games) and draw them with
-- this kit, so every setting and rule carries over exactly.
--
-- Load order: last in the .toc, after every other CursorGlow file.

local CG = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")

local T8 = CG.Translate
local function S() return CG.shared end
local function P() return CG.db.profile end
local function G() return CG.dbGlobal.global end

------------------------------------------------------------
-- Plain English descriptions
-- Shown under every setting, saying what you'll actually see. Keyed by the
-- setting's name, so they replace the shorter tooltips from the option tables.
------------------------------------------------------------
local DESC = {
    -- Your Glow
    color = "The color of your glow. Click the swatch to pick any color.",
    useClassColor = "Sets the glow to your class color in one click.",
    opacity = "How see-through the glow is. Lower it if the glow covers up too much.",
    minSize = "How small the glow gets when your mouse is still or moving slowly.",
    maxSize = "How big the glow can grow when you move the mouse fast.",
    staticSizeEnabled = "Keeps the glow at its biggest size all the time instead of growing and shrinking with your speed.",

    -- Pulse
    pulseMinSize = "The smallest the glow gets while it breathes.",
    pulseMaxSize = "The biggest the glow gets while it breathes.",
    pulseSpeed = "How fast it breathes in and out. Higher is faster.",

    -- Spin and Bounce
    rotationSpeed = "How fast the glow spins. Works best with textures that aren't perfectly round.",
    bounceAmplitude = "How high the glow hops above your cursor.",
    bounceSpeed = "How many hops it makes each second.",

    -- Elastic
    elasticStiffness = "How tightly the glow chases your cursor. Low feels floaty, high feels snappy.",
    elasticBounciness = "How much the glow overshoots and wobbles before it settles. At 0 it glides in with no wobble.",
    elasticTailFollowsGlow = "On: the tail follows the wobbly glow. Off: the tail follows your real cursor.",

    -- Color Cycle
    colorCycleMode = "Rainbow runs through every color. Breathe fades back and forth between your glow color and a second color.",
    colorCycleSecondColor = "The color Breathe fades to and from.",
    colorCycleSpeed = "How fast the colors change.",
    colorCycleTail = "The tail changes color along with the glow. Tail styles that have their own colors, like Rainbow, Fire and Electric, keep theirs.",

    -- Tail
    tailEffectStyle = "How the tail looks: a classic smooth trail, loose particles, or a styled effect like Fire or Electric.",
    tailLength = "How long the tail is. Longer tails stretch further behind your cursor.",
    numTails = "How many tails follow your cursor side by side.",
    tailSpacing = "How far apart the tails are when you have more than one.",
    tailTaper = "The tail gets thinner toward its end. Looks sleeker and is a little easier on your computer.",
    tailParticleSpeed = "How quickly each particle fades away. For particle style tails.",
    tailParticleScatter = "How far particles spread out from the path. 0 keeps them in a tidy line.",
    tailParticleWobble = "How much particles wiggle as they fade.",

    -- Click Burst
    explosionTexture = "The shape of the pieces that fly out when you click.",
    explosionColor = "The color of the burst pieces.",
    explosionSize = "How far the pieces fly from your click.",
    explosionTextureSize = "How big each piece is.",

    -- Ripples
    rippleButtons = "Which clicks make a ripple: left, right or both.",
    rippleTexture = "The shape of the ring.",
    rippleLeftColor = "Ring color for left clicks.",
    rippleRightColor = "Ring color for right clicks.",
    rippleStartSize = "How big the ring is when it first appears.",
    rippleEndSize = "How big the ring grows before it fades out.",
    rippleDuration = "How long each ring takes to grow and fade. Higher is slower.",

    -- Idle Sparkles
    stationarySparkleTexture = "The shape of each sparkle.",
    stationarySparkleColor = "The color of the sparkles.",
    stationarySparkleInterval = "Time between sparkles. Lower means a steadier stream.",
    stationarySparklesPerTick = "How many sparkles come out each time.",
    stationarySparkleLifetime = "How long each sparkle lasts before it fades.",
    stationarySparkleSizeMin = "The smallest a sparkle can be.",
    stationarySparkleSizeMax = "The biggest a sparkle can be.",
    stationarySparkleOffset = "How far from the center of your cursor sparkles can appear.",
    stationarySparklePoolCount = "The most sparkles that can be on screen at once. Lower it if you notice slowdowns.",
    stationarySparkleDimMain = "Fades your main glow down while the sparkles play, so they stand out.",
    stationarySparkleMainAlpha = "How dim the main glow gets while sparkling. Lower is dimmer.",

    -- Wisp
    wispTexture = "What the wisp looks like.",
    wispMatchMain = "The wisp uses your glow color, including Color Cycle.",
    wispColor = "The wisp's own color, used when Match Main Glow Color is off.",
    wispSize = "How big the wisp is.",
    wispLag = "Low makes a lazy wisp that drifts along behind you. High keeps it right on your heels.",
    wispOrbitRadius = "How far from your cursor the wisp circles when you stop.",
    wispOrbitSpeed = "How fast the wisp circles when you stop.",
    wispTrail = "The wisp leaves a faint line of sparkles behind it.",

    -- Satellites
    satCount = "How many orbs circle your cursor.",
    satTexture = "What each orb looks like.",
    satMatchMain = "The orbs use your glow color.",
    satColor = "The orbs' own color, used when Match Main Glow Color is off.",
    satSize = "How big each orb is.",
    satRadius = "How far from your cursor the orbs circle.",
    satSpeed = "How fast the orbs circle while your mouse is still.",
    satBoost = "How much faster they whip around when you move the mouse quickly.",
    satTilt = "Tilts the orbit so the orbs look like they swing in front of and behind your cursor.",

    -- Echo Ghosts
    ghostCount = "How many faded copies follow you.",
    ghostDelay = "How far behind each copy trails. Higher spreads them out more.",
    ghostOpacity = "How see-through the copies are.",
    ghostRainbow = "Each copy gets its own shifting color.",

    -- Mirror
    mirrorMode = "Where the copies appear: flipped left to right, top to bottom, or in all four corners.",
    mirrorOpacity = "How see-through the mirrored copies are.",

    -- Lightning
    boltThreshold = "How fast you have to flick the mouse before lightning appears. Lower makes it easier to set off.",
    boltMatchMain = "The lightning uses your glow color.",
    boltColor = "The lightning's own color, used when Match Main Glow Color is off.",
    boltThickness = "How thick the bolt is.",
    boltBranches = "Small forks crackle off the main bolt.",

    -- Comet
    cometTexture = "What each falling spark looks like.",
    cometMatchMain = "The sparks use your glow color.",
    cometColor = "The sparks' own color, used when Match Main Glow Color is off.",
    cometRate = "How many sparks fly off each second while you move.",
    cometSize = "How big each spark is.",
    cometGravity = "How fast the sparks fall. Higher drops them quicker.",
    cometBounce = "How much the sparks bounce when they hit the edge of your screen.",
    cometLifetime = "How long each spark lasts.",

    -- Black Hole
    holeDelay = "How long your mouse has to sit still before the black hole starts.",
    holeDuration = "How long the pull lasts before it collapses.",
    holeRadius = "How far away the particles start before they get sucked in.",
    holeTexture = "What each particle looks like.",
    holeMatchMain = "The particles use your glow color.",
    holeColor = "The particles' own color, used when Match Main Glow Color is off.",
    holeSize = "How big each particle is.",
    holePop = "Finishes the collapse with a small burst.",

    -- Doodles
    doodleDelay = "How long your mouse has to sit still before the glow starts drawing.",
    doodleShape = "What it draws. Cycle goes through every shape in turn.",
    doodleSize = "How big the drawings are.",
    doodleDrawTime = "How long it takes to draw each shape.",
    doodleTexture = "What the ink dots look like.",
    doodleRainbow = "Draws in rainbow colors instead of one color.",
    doodleColor = "The ink color, used when Rainbow Ink is off.",
    doodleDotSize = "How thick the drawn line is.",

    -- Fireworks
    fwAchievements = "Fireworks go off when you earn an achievement.",
    fwLevelUp = "Fireworks go off when you level up.",
    fwRockets = "How many rockets launch each time.",
    fwScale = "How big the bursts are.",
    fwRainbow = "Each rocket picks its own color. Turn it off to use one color for all of them.",
    fwColor = "The color of every rocket, used when Random Colors is off.",
    fwTest = "Launches fireworks from your cursor right now.",

    -- Loot
    lootMinQuality = "The lowest item quality that sets off the sparkle. Epic means only epic and better.",
    lootUseQualityColor = "The sparkles match the item: blue for rare, purple for epic, orange for legendary.",
    lootColor = "The sparkle color, used when Use Item Quality Color is off.",
    lootScale = "How big the sparkle shower is.",
    lootTest = "Plays the loot sparkle right now.",

    -- Ready Check
    rcIgnoreOwn = "No pulse when you started the ready check yourself.",
    rcColor = "The color of the rings.",
    rcSize = "How big each ring grows.",
    rcInterval = "How often a new ring goes out. Lower pulses faster.",
    rcTest = "Plays the pulse for 5 seconds.",

    -- Dance
    danceParticles = "Music notes and hearts float off your glow while you dance.",
    danceMaxTime = "The party stops when you start moving, or after this many seconds, whichever comes first.",
    danceTest = "Starts the party now, or stops it if it's already going.",

    -- Drunk
    drunkStrength = "How much the glow wobbles and lags when you're drunk. Higher is sloppier.",
    drunkTest = "Have one more: tipsy, then drunk, then smashed, then sober again.",

    -- Holiday
    holidayMode = "Automatic turns each holiday's theme on during its usual dates. Pick a holiday to keep that theme all year, or Off for none.",
    holidayAmbient = "Snowflakes, hearts, bats, leaves and more drift off your glow.",
    holidayColor = "Your glow cycles through the holiday's colors.",
    holidayTexture = "Your glow takes on the holiday's shape.",
    holidayDensity = "How many seasonal particles drift off your glow.",
    holidayNoCombat = "Stops the seasonal particles while you're in combat, so they never get in the way.",

    -- Class
    classUseSpec = "Uses your spec's look instead of just your class. Frost Mages get ice shards, Fire gets flames, Shadow Priests go void purple. Changes when you switch specs.",
    classColor = "Your glow turns your class or spec color.",
    classTexture = "Your glow takes on your class or spec shape.",
    classAmbient = "Class particles drift off your glow: runes for Death Knights, leaves for Druids, fel flames for Warlocks, and more.",
    classDensity = "How many class particles drift off your glow.",
    classNoCombat = "Stops the class particles while you're in combat.",

    -- Mouseover Tint
    mouseoverStrength = "How much of the tint color mixes into your glow. 100% turns it fully that color.",
    mouseoverHostileOn = "Tint the glow when you point at something you can attack.",
    mouseoverHostile = "The color for enemies.",
    mouseoverNeutralOn = "Tint the glow when you point at a neutral creature.",
    mouseoverNeutral = "The color for neutral creatures.",
    mouseoverFriendlyOn = "Tint the glow when you point at a friendly player or NPC.",
    mouseoverFriendly = "The color for friendlies.",

    -- Custom Cursor
    cursorPointer = "Enable Custom Pointer, then click a glove, elemental pointer or ring. Rings click at the center. Turn Mouseover Icons off to keep the same pointer everywhere.",
    cursorSize = "How big the custom pointer is. The Fel Bone Spike and Wildwood Staff have a lot of detail and look best at 48 or bigger. The default is 56.",
    cursorColor = "Tints the pointer, used when the pointer style is set to a color option.",
    cursorHideMethod = "How the game's glove gets hidden. Leave this on Standard unless you still see the glove next to your custom pointer.",
    fix = "Turns the custom pointer off and gives you the game's normal cursor back. Use it if your cursor ever looks wrong.",
    cursorContextual = "The pointer changes to match what you point at: a sword on enemies, a bag on loot, a speech bubble on NPCs.",
    cursorTheme = "The colors of the mouseover icons. Your pointer keeps its own colors.",
    cursorSmartWorld = "Shows a pickaxe on ore, a herb icon on herbs, a fishing pole on fishing spots and so on.",
    cursorClickDot = "Icons without a sharp tip, like the loot bag, get a tiny dot showing exactly where your click lands.",
    cursorShowErrors = "Grays the icon out when you can't do that right now, like a vendor that's too far away.",

    -- Shake to Find
    shakeSensitivity = "How hard you have to shake. High finds it with a small wiggle. Low needs a big shake, so it never goes off by accident.",
    shakeBoostSize = "How big the glow gets when you shake.",
    shakeDuration = "How long the glow stays big before shrinking back.",
    shakeCooldown = "How long before another shake can go off. Stops it from firing during fast flicks in combat.",
    shakeWhenHidden = "Shake to Find still works when your glow is set to only show in combat.",

    -- Outline
    outlineMatchMain = "The outline uses your glow color, including Color Cycle.",
    outlineColor = "The outline's own color, used when Match Main Glow Color is off.",
    outlineClassColor = "Sets the outline to your class color in one click.",
    outlineIntensity = "How bright the outline is.",
    outlineSpread = "How far the outline glow spreads out around the pointer.",
    outlinePulse = "The outline gently breathes.",
    outlinePulseSpeed = "How fast the outline breathes.",
    outlineShowWhileMoving = "Keeps the outline on while you move. The game draws the real cursor faster than addons can, so the outline can trail a little behind.",
    outlineFadeIn = "How long the outline takes to come back after your cursor stops.",
    outlineCursorSize = "Set this to the same Cursor Size you use in the game's settings so the outline lines up. Auto reads it for you.",
    outlineOffsetX = "Nudges the outline left or right if it doesn't sit exactly on your pointer.",
    outlineOffsetY = "Nudges the outline up or down if it doesn't sit exactly on your pointer.",

    -- Idle and camera
    idleThreshold = "How long your mouse sits still before the ZZZ shows up.",
    hideWhileMouselooking = "Hides the glow while you hold a mouse button to turn the camera, since the game hides your cursor then too.",
    mouselookFadeTime = "How long the glow takes to fade when you start turning the camera. 0 hides it instantly.",

    -- Ink Mode
    inkModifier = "The key you hold while moving the mouse to draw. Alt is safest, since Shift and Ctrl are used by a lot of game clicks.",
    inkThickness = "How thick your drawn lines are.",
    inkFade = "How long a line stays on screen. 0 keeps it until you clear it.",
    inkRainbow = "Draws in shifting rainbow colors.",
    inkColor = "The ink color, used when Rainbow Ink is off.",
    inkGlow = "Gives the lines a soft glow.",
    inkClear = "Wipes everything you've drawn.",

    -- Snake
    snakeSpeed = "How fast the snake moves. Higher is harder.",
    snakeRainbow = "The snake's body shifts through rainbow colors.",
    snakeColor = "The snake's color, used when Rainbow Snake is off.",
    snakePlay = "Starts a game. The snake follows your mouse, so steer it to the food.",
    snakeReset = "Sets your best score back to 0.",

    -- Setup
    operationMode = "Show the glow normally, in combat only, even when still, or never.",
    showMinimapIcon = "Shows the CursorGlow button around your minimap. Click it to open this book.",
    globalProfileEnabled = "Every character uses the same settings. Turn it off to give each character its own look.",

    -- Accessibility
    colorblindMode = "Swaps your colors for ones that are easy to see with your type of color vision. High Contrast turns everything white or yellow.",
    colorblindHighContrastThreshold = "For High Contrast: colors darker than this turn white, brighter ones turn yellow.",

    -- Performance
    lowCPUMode = "Updates glow and outline less often, shortens the tail and reduces particles. Custom pointer movement stays at full speed.",
    lowCPUUpdateInterval = "Time between glow updates. Click and ambient effects use at most 50 ms between updates so short effects remain visible.",
    lowCPUTailLength = "How long the tail is in Low CPU Mode.",
    autoDisableLowFPS = "If your frame rate stays low, CursorGlow steps back on its own, then comes back when things speed up.",
    lowFPSThreshold = "The frame rate that counts as low.",
    lowFPSFallback = "What happens when the frame rate is low: switch to Low CPU Mode, or turn the glow off.",
    wackyMaxParticles = "The most particles Comet, Black Hole, Doodles and the Wisp trail can have on screen together. Lower it if you notice slowdowns.",
}

------------------------------------------------------------
-- The book
-- Chapters hold spells. Each spell is one effect: an icon on the left page,
-- and on the right page what it does, its on switch, a Try It button and
-- every option that belongs to it.
--   opts = list of { table, path } to draw, in order. table is "main",
--   "wacky" or an extra options page id. A path ending in a group draws the
--   whole group, a path ending in one option draws that one option.
------------------------------------------------------------
local I = "Interface\\Icons\\"
local AutoSwitchOn -- set up in the Auto Switch section near the end
local CURSOR_TBL, CELEB_TBL, THEME_TBL, GAME_TBL = "CursorGlow Cursor", "CursorGlow Celebrations", "CursorGlow Themes", "CursorGlow Games"

local function PresetGroupSpell(key, name, icon)
    return { key = "p_" .. key, group = key, name = name, icon = I .. icon, custom = "presetGroup",
        statusText = function()
            local n = 0
            for _, pr in ipairs(CG.presets and CG.presets.list or {}) do
                if pr.group == key then n = n + 1 end
            end
            return T8("Looks") .. "  " .. n
        end,
        about = function()
            for _, g in ipairs(CG.presets and CG.presets.groups or {}) do
                if g.key == key then return g.about end
            end
            return ""
        end }
end

local CHAPTERS = {
    { key = "presets", title = "Presets", icon = I .. "INV_Misc_Book_11",
      blurb = "Ready made looks. Preview any of them, then keep the one you like.",
      spells = {
        { key = "welcome", name = "Quick Setup", icon = I .. "INV_Misc_Book_09", custom = "welcome",
          about = "Choose a look, try it, then decide when it appears." },
        PresetGroupSpell("clean", "Clean & Subtle", "Ability_Hunter_SniperShot"),
        PresetGroupSpell("elemental", "Elemental", "Spell_Fire_Fireball02"),
        PresetGroupSpell("class", "Class Looks", "Ability_Warrior_BattleShout"),
        PresetGroupSpell("fun", "Fun & Wacky", "Spell_Nature_WispSplode"),
        PresetGroupSpell("access", "Easy to See", "INV_Misc_Spyglass_02"),
        { key = "p_mine", name = "My Looks", icon = I .. "INV_Misc_Note_01", custom = "myLooks",
          statusText = function()
              local n = #(G().myLooks or {})
              return T8("Saved") .. "  " .. n
          end,
          about = "Save your current look under a name and come back to it any time. Your saved looks work on every character and in every profile." },
      } },
    { key = "glow", title = "The Glow", icon = I .. "Spell_Holy_HolyBolt",
      blurb = "The light that sits on your cursor, and the ways it can move.",
      spells = {
        { key = "collections", name = "Collections", icon = I .. "INV_Misc_Gem_Amethyst_02", custom = "collections", statusText = function() return P().collection end,
          about = "Ten animated rings. Use the preview to tune the layers before taking one into combat." },
        { key = "glow", name = "Your Glow", icon = I .. "Spell_Holy_HolyBolt", custom = "glow",
          about = "The glow that follows your cursor. Pick its shape, color and size here. It grows when you move fast and shrinks when you slow down." },
        { key = "pulse", name = "Pulse", icon = I .. "Spell_Holy_PowerInfusion", enable = { "main", { "pulseSettings", "pulseEnabled" } }, try = "pulse",
          opts = { { "main", { "pulseSettings" } } },
          about = "When your mouse stops, the glow slowly breathes bigger and smaller, so your cursor is easy to spot while you're standing around." },
        { key = "spin", name = "Spin", icon = I .. "Ability_Whirlwind", enable = { "main", { "appearance", "rotationEnabled" } }, try = "spin",
          opts = { { "main", { "appearance", "rotationSpeed" } } },
          about = "The glow turns slowly in place. Looks best with stars, swirls and other shapes that aren't perfectly round." },
        { key = "bounce", name = "Bounce", icon = I .. "Ability_Warrior_Charge", enable = { "main", { "appearance", "bounceEnabled" } }, try = "bounce",
          opts = { { "main", { "appearance", "bounceAmplitude" } }, { "main", { "appearance", "bounceSpeed" } } },
          about = "The glow hops up and down above your cursor." },
        { key = "elastic", name = "Elastic", icon = I .. "Spell_Nature_StrangleVines", enable = { "main", { "elastic", "elasticEnabled" } }, try = "elastic",
          opts = { { "main", { "elastic" } } },
          about = "The glow chases your cursor on a spring instead of sitting right on it. Stop suddenly and it overshoots and wobbles into place." },
        { key = "cycle", name = "Color Cycle", icon = I .. "INV_Misc_Gem_Variety_01", enable = { "main", { "colorCycle", "colorCycleEnabled" } }, try = "cycle",
          opts = { { "main", { "colorCycle" } } },
          about = "Your glow keeps changing color, either through the whole rainbow or fading between two colors you pick." },
      } },
    { key = "trails", title = "Trails & Clicks", icon = I .. "Ability_Rogue_Sprint",
      blurb = "What your cursor leaves behind, and what happens when you click.",
      spells = {
        { key = "tail", name = "Tail", icon = I .. "Ability_Rogue_Sprint", enable = { "main", { "tailSettings", "enableTail" } }, try = "tail",
          opts = { { "main", { "tailSettings" } } },
          about = "A trail that streams out behind your cursor as you move it, like a comet. It disappears when you stop." },
        { key = "burst", name = "Click Burst", icon = I .. "Spell_Fire_SelfDestruct", enable = { "main", { "explosion", "enableExplosion" } }, try = "burst",
          opts = { { "main", { "explosion" } } },
          about = "Every left click throws out a little burst of pieces from your cursor." },
        { key = "ripples", name = "Ripples", icon = I .. "Spell_Frost_FrostNova", enable = { "main", { "ripples", "rippleEnabled" } }, try = "ripple",
          opts = { { "main", { "ripples" } } },
          about = "A ring spreads out from wherever you click, like dropping a stone in water. Left and right clicks can have different colors." },
        { key = "sparkles", name = "Idle Sparkles", icon = I .. "Spell_Holy_HolyNova", enable = { "main", { "stationarySparkles", "stationarySparkleEnabled" } }, try = "sparkle",
          opts = { { "main", { "stationarySparkles" } } },
          about = "While your mouse sits still, little sparkles drift off your cursor." },
      } },
    { key = "wacky", title = "Wacky Magic", icon = I .. "Spell_Nature_WispSplode",
      blurb = "Just for fun. Each one rides on top of your glow.",
      spells = {
        { key = "wisp", name = "Wisp Pet", icon = I .. "Spell_Nature_WispSplode", enable = { "wacky", { "wisp", "wispEnabled" } }, try = "wisp",
          opts = { { "wacky", { "wisp" } } },
          about = "A little glowing sprite that follows your cursor around. When you stop, it circles you until you move again." },
        { key = "satellites", name = "Satellites", icon = I .. "Spell_Nature_LightningShield", enable = { "wacky", { "satellites", "satEnabled" } }, try = "sat",
          opts = { { "wacky", { "satellites" } } },
          about = "Small orbs circle your cursor. Flick the mouse and they whip around faster." },
        { key = "ghosts", name = "Echo Ghosts", icon = I .. "Spell_Magic_LesserInvisibilty", enable = { "wacky", { "ghosts", "ghostEnabled" } }, try = "ghost",
          opts = { { "wacky", { "ghosts" } } },
          about = "Faded copies of your glow follow your exact path a split second behind, like afterimages." },
        { key = "mirror", name = "Mirror Mode", icon = I .. "Spell_Magic_MageArmor", enable = { "wacky", { "mirror", "mirrorEnabled" } }, try = "mirror",
          opts = { { "wacky", { "mirror" } } },
          about = "Copies of your glow show up mirrored across the middle of your screen and move when you move." },
        { key = "bolt", name = "Lightning Flick", icon = I .. "Spell_Nature_Lightning", enable = { "wacky", { "bolt", "boltEnabled" } }, try = "bolt",
          opts = { { "wacky", { "bolt" } } },
          about = "Flick your mouse fast and your trail cracks into a bolt of lightning." },
        { key = "comet", name = "Comet", icon = I .. "Spell_Fire_Fireball02", enable = { "wacky", { "comet", "cometEnabled" } }, try = "comet",
          opts = { { "wacky", { "comet" } } },
          about = "Sparks fly off your cursor as you move, fall down your screen and bounce off the edges." },
        { key = "hole", name = "Black Hole", icon = I .. "Spell_Shadow_SummonVoidWalker", enable = { "wacky", { "hole", "holeEnabled" } }, try = "hole",
          opts = { { "wacky", { "hole" } } },
          about = "Leave your mouse still for a moment and particles spiral into your cursor, then collapse with a pop." },
        { key = "doodle", name = "Idle Doodles", icon = I .. "Trade_Engraving", enable = { "wacky", { "doodle", "doodleEnabled" } }, try = "doodle",
          opts = { { "wacky", { "doodle" } } },
          about = "Walk away from the mouse and your glow gets bored and starts drawing hearts, stars and other shapes until you come back." },
      } },
    { key = "celebrations", title = "Celebrations", icon = I .. "INV_Misc_MissileSmall_Red",
      blurb = "Effects that go off on their own when things happen in game.",
      spells = {
        { key = "fw", name = "Fireworks", icon = I .. "INV_Misc_MissileSmall_Red", enable = { CELEB_TBL, { "fw", "fwEnabled" } }, try = "fw",
          opts = { { CELEB_TBL, { "fw" } } },
          about = "Rockets launch from your cursor and burst in the air when you earn an achievement or level up." },
        { key = "loot", name = "Epic Loot", icon = I .. "INV_Misc_Coin_02", enable = { CELEB_TBL, { "loot", "lootEnabled" } }, try = "loot",
          opts = { { CELEB_TBL, { "loot" } } },
          about = "A shower of sparkles rains down from your cursor when you loot something good." },
        { key = "rc", name = "Ready Check", icon = I .. "Spell_ChargePositive", enable = { CELEB_TBL, { "rc", "rcEnabled" } }, try = "rc",
          opts = { { CELEB_TBL, { "rc" } } },
          about = "During a ready check, rings pulse out from your cursor until you answer it, so you never miss one." },
        { key = "dance", name = "Dance Party", icon = I .. "INV_Misc_Drum_01", enable = { CELEB_TBL, { "dance", "danceEnabled" } }, try = "dance",
          opts = { { CELEB_TBL, { "dance" } } },
          about = "Type /dance and your glow goes disco with rainbow colors and flying music notes until you move. /cgdisco starts it too." },
        { key = "drunk", name = "Drunk Cursor", icon = I .. "INV_Drink_05", enable = { CELEB_TBL, { "drunk", "drunkEnabled" } }, try = "drunk",
          opts = { { CELEB_TBL, { "drunk" } } },
          about = "When the game says you feel tipsy, your glow starts to wobble and lag behind. The drunker you get, the worse it gets." },
      } },
    { key = "themes", title = "Themes", icon = I .. "INV_Holiday_Christmas_Present_01",
      blurb = "Dress up your glow for holidays, your class and your targets.",
      spells = {
        { key = "holiday", name = "Holiday Themes", icon = I .. "INV_Holiday_Christmas_Present_01", try = "holiday",
          active = function() return P().holidayMode ~= "off" end,
          opts = { { THEME_TBL, { "holiday" } } },
          about = "Your glow dresses up for Winter Veil, Hallow's End, Brewfest and the other holidays, with seasonal colors and particles." },
        { key = "class", name = "Class Theme", icon = I .. "Ability_Warrior_BattleShout", enable = { THEME_TBL, { "class", "classEnabled" } }, try = "class",
          opts = { { THEME_TBL, { "class" } } },
          about = "Themes your glow after your class and spec, with matching colors, shapes and particles. A holiday theme takes over while it's running." },
        { key = "tint", name = "Mouseover Tint", icon = I .. "Ability_Hunter_SniperShot", enable = { THEME_TBL, { "mouseover", "mouseoverEnabled" } }, try = "tint",
          opts = { { THEME_TBL, { "mouseover" } } },
          about = "Your glow changes color when you point at someone: red for enemies, yellow for neutral, green for friendly." },
      } },
    { key = "cursor", title = "Custom Cursor", icon = I .. "INV_Gauntlets_04",
      blurb = "Swap the game's plain glove for a hand painted pointer.",
      spells = {
        { key = "pointer", name = "Custom Pointer", icon = I .. "INV_Gauntlets_04", enable = { CURSOR_TBL, { "cursorEnabled" } }, try = "cursor",
          opts = { { CURSOR_TBL, { "cursorPointer" } }, { CURSOR_TBL, { "pointers" } }, { CURSOR_TBL, { "elementalPointers" } }, { CURSOR_TBL, { "ringPointers" } }, { CURSOR_TBL, { "cursorSize" } },
                   { CURSOR_TBL, { "cursorColor" } }, { CURSOR_TBL, { "cursorHideMethod" } }, { CURSOR_TBL, { "fix" } }, { CURSOR_TBL, { "notes" } } },
          about = "Replace the glove with a custom pointer. Ring pointers use Size here and effects from The Glow > Collections. Your saved glow returns when you switch back." },
        { key = "icons", name = "Mouseover Icons", icon = I .. "INV_Misc_Bag_08", enable = { CURSOR_TBL, { "cursorContextual" } },
          opts = { { CURSOR_TBL, { "cursorTheme" } }, { CURSOR_TBL, { "preview" } }, { CURSOR_TBL, { "cursorSmartWorld" } },
                   { CURSOR_TBL, { "cursorClickDot" } }, { CURSOR_TBL, { "cursorShowErrors" } } },
          about = "Your pointer changes to show what you're pointing at: a sword on enemies, a bag on loot, a pickaxe on ore. Needs Custom Pointer turned on." },
      } },
    { key = "find", title = "Finding Your Cursor", icon = I .. "INV_Misc_Spyglass_03",
      blurb = "Help for when you lose your cursor in a busy fight.",
      spells = {
        { key = "shake", name = "Shake to Find", icon = I .. "INV_Misc_Spyglass_03", enable = { "main", { "shake", "shakeEnabled" } }, try = "shake",
          opts = { { "main", { "shake" } } },
          about = "Lost your cursor? Shake the mouse quickly side to side and your glow swells up so you can spot it." },
        { key = "outline", name = "Pointer Outline", icon = I .. "Spell_Holy_PowerWordShield", enable = { "main", { "outline", "outlineEnabled" } }, try = "outline",
          opts = { { "main", { "outline" } } },
          about = "A soft glow traces the shape of the game's glove pointer, so the pointer itself stands out and not just the glow around it." },
        { key = "zzz", name = "Sleepy ZZZ", icon = I .. "Spell_Nature_Sleep", enable = { "main", { "general", "idleIndicatorEnabled" } }, try = "zzz",
          opts = { { "main", { "general", "idleThreshold" } } },
          about = "A floating ZZZ appears over your cursor after the mouse sits still for a while. Handy for spotting it when you come back." },
        { key = "camera", name = "Camera Turning", icon = I .. "Ability_Hunter_EagleEye", enable = { "main", { "general", "hideWhileMouselooking" } },
          opts = { { "main", { "general", "mouselookFadeTime" } } },
          about = "Hides your glow while you hold a mouse button to turn the camera, since the game hides your cursor then too." },
      } },
    { key = "games", title = "Games", icon = I .. "INV_Misc_Toy_10",
      blurb = "Something to do while you sit in a queue.",
      spells = {
        { key = "ink", name = "Ink Mode", icon = I .. "INV_Scroll_03", enable = { GAME_TBL, { "ink", "inkEnabled" } }, try = "ink",
          opts = { { GAME_TBL, { "ink" } } },
          about = "Hold a key and move the mouse to draw on your screen. Great for pointing things out to your group on stream. Type /cgink to toggle the pen." },
        { key = "snake", name = "Snake", icon = I .. "INV_Misc_Toy_10",
          opts = { { GAME_TBL, { "snake" } } },
          about = "The classic snake game, played with your mouse. Steer to the food and don't hit your own tail." },
      } },
    { key = "setup", title = "Setup & Profiles", icon = I .. "INV_Misc_Book_09",
      blurb = "When the glow shows, sharing your look, profiles and speed.",
      spells = {
        { key = "setup", name = "When It Shows", icon = I .. "Spell_Holy_MindVision", custom = "setup",
          about = "Choose when CursorGlow is on, and set up the minimap button and this book." },
        { key = "autoswitch", name = "Auto Switch", icon = I .. "INV_Misc_Map_01", custom = "autoSwitch",
          active = function() return AutoSwitchOn() end,
          about = "Change your look on its own when you zone in and out. Flashy in town, clean in raids, whatever you like, without ever opening this book." },
        { key = "share", name = "Share Your Look", icon = I .. "INV_Letter_15", custom = "share",
          about = "Turn your whole look into a line of text you can post on CurseForge, Discord or Reddit. Anyone with CursorGlow can paste it in to get your exact setup." },
        { key = "profiles", name = "Profiles", icon = I .. "INV_Misc_Book_09", custom = "profiles",
          about = "Keep different setups and switch between them, or share one setup across all your characters." },
        { key = "access", name = "Accessibility", icon = I .. "INV_Misc_Spyglass_02", enable = { "main", { "accessibility", "colorblindEnabled" } },
          opts = { { "main", { "accessibility" } } },
          about = "Swaps your colors for ones that stay easy to see with color blindness, and keeps every effect easy to tell apart." },
        { key = "speed", name = "Performance", custom = "diagnostics", icon = I .. "INV_Misc_PocketWatch_01",
          opts = { { "main", { "performance" } }, { "wacky", { "wackyMaxParticles" } } },
          about = "Settings that make CursorGlow lighter on older computers. Most people never need to touch these." },
      } },
}


local TITLE_FONT = "Fonts\\MORPHEUS.TTF"
local BODY_FONT = "Fonts\\FRIZQT__.TTF"
if STANDARD_TEXT_FONT and GetLocale() ~= "enUS" and GetLocale() ~= "enGB" then
    TITLE_FONT, BODY_FONT = STANDARD_TEXT_FONT, STANDARD_TEXT_FONT
end

------------------------------------------------------------
-- Theme
-- Leather covers, parchment pages and dark ink. Toggles, sliders and the
-- selected spell use a deep crimson, like a rubricated letter.
------------------------------------------------------------
local T = {
    bg       = { 0.91, 0.84, 0.68, 1 },     -- parchment
    sidebar  = { 0.96, 0.92, 0.80, 1 },     -- light parchment for boxes and inputs
    card     = { 0.86, 0.78, 0.60, 1 },
    cardHi   = { 0.82, 0.73, 0.54, 1 },
    border   = { 0.55, 0.42, 0.26, 1 },
    accent   = { 0.62, 0.15, 0.08, 1 },     -- crimson ink
    text     = { 0.20, 0.13, 0.07, 1 },     -- dark ink
    muted    = { 0.40, 0.31, 0.19, 1 },
    off      = { 0.66, 0.58, 0.44, 1 },
    stage    = { 0.035, 0.03, 0.035, 1 },   -- the scrying pool
    leather  = { 0.22, 0.13, 0.07, 1 },
    leatherD = { 0.13, 0.075, 0.04, 1 },
    gold     = { 0.85, 0.68, 0.32, 1 },
    on       = { 0.13, 0.42, 0.12, 1 },     -- "On" in green ink
}
local DEFAULT_ACCENT = { 0.62, 0.15, 0.08 }

local BOOK_W, BOOK_H = 1040, 680
local COVER, TOPBAND = 16, 46
local PAGE_W = (BOOK_W - COVER * 2) / 2
local PAGE_H = BOOK_H - TOPBAND - COVER
local INSET = 26
local CONTENT_W = PAGE_W - INSET * 2 - 12

local accentTextures, accentTexts = {}, {}
local accentKey = ""

local function Accent(tex, mul, alpha)
    accentTextures[#accentTextures + 1] = { tex, mul or 1, alpha or 1 }
    local m = mul or 1
    tex:SetColorTexture(T.accent[1] * m, T.accent[2] * m, T.accent[3] * m, alpha or 1)
    return tex
end

local function AccentText(fs)
    accentTexts[#accentTexts + 1] = fs
    fs:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    return fs
end

local function AccentHex()
    return ("%02x%02x%02x"):format(T.accent[1] * 255, T.accent[2] * 255, T.accent[3] * 255)
end

local titleFS, whatsNewTitleFS
local function TitleText(prefix)
    return (prefix and (T8("Show What's New") .. "   ") or "") .. "Cursor|cffe8c060Glow|r"
end

-- The book keeps its own ink colors. This just keeps the titles current.
local function UpdateAccent()
    if titleFS then titleFS:SetText(TitleText()) end
    if whatsNewTitleFS then whatsNewTitleFS:SetText(TitleText("What's New in ")) end
end

------------------------------------------------------------
-- Basics
------------------------------------------------------------
local function Fill(frame, c, layer)
    local t = frame:CreateTexture(nil, layer or "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    return t
end

local function Border(frame, c, accent)
    local edges = {}
    for i = 1, 4 do
        local e = frame:CreateTexture(nil, "BORDER")
        if accent then Accent(e) else e:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
        edges[i] = e
    end
    edges[1]:SetPoint("TOPLEFT"); edges[1]:SetPoint("TOPRIGHT"); edges[1]:SetHeight(1)
    edges[2]:SetPoint("BOTTOMLEFT"); edges[2]:SetPoint("BOTTOMRIGHT"); edges[2]:SetHeight(1)
    edges[3]:SetPoint("TOPLEFT"); edges[3]:SetPoint("BOTTOMLEFT"); edges[3]:SetWidth(1)
    edges[4]:SetPoint("TOPRIGHT"); edges[4]:SetPoint("BOTTOMRIGHT"); edges[4]:SetWidth(1)
    frame.edges = edges
    return edges
end

local function SetBorderColor(frame, c)
    if not frame.edges then return end
    for _, e in ipairs(frame.edges) do e:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
end

local function Text(parent, size, color, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    fs:SetFont(BODY_FONT, size or 12, "")
    local c = color or T.text
    fs:SetTextColor(c[1], c[2], c[3], c[4] or 1)
    fs:SetJustifyH("LEFT")
    return fs
end

local function Resolve(v, ...)
    if type(v) == "function" then return T8(v(...)) end
    return T8(v)
end

local function Tooltip(frame, title, body)
    if not title and not body then return end
    frame:HookScript("OnEnter", function(self)
        local t, b = Resolve(title), Resolve(body)
        if not t and not b then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if t then GameTooltip:AddLine(t, 1, 1, 1) end
        if b then GameTooltip:AddLine(b, 0.85, 0.85, 0.85, true) end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Refresh()
    if CG.RefreshSettings then CG:RefreshSettings() end
end

------------------------------------------------------------
-- Color picker (works with the new and the old Blizzard picker)
------------------------------------------------------------
local function OpenColorPicker(r, g, b, onChange)
    local function apply()
        local nr, ng, nb = ColorPickerFrame:GetColorRGB()
        onChange(nr, ng, nb)
    end
    local function cancel() onChange(r, g, b) end
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, hasOpacity = false,
            swatchFunc = apply, cancelFunc = cancel,
        })
    else
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame.func = apply
        ColorPickerFrame.cancelFunc = cancel
        ColorPickerFrame.previousValues = { r, g, b }
        ColorPickerFrame:SetColorRGB(r, g, b)
        ShowUIPanel(ColorPickerFrame)
    end
end

------------------------------------------------------------
-- Confirm popup
------------------------------------------------------------
StaticPopupDialogs["CURSORGLOW_CONFIRM"] = {
    text = "%s",
    button1 = YES or "Yes",
    button2 = NO or "No",
    OnAccept = function(self, data) if data and data.fn then data.fn() end end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function Confirm(text, fn)
    local dialog = StaticPopup_Show("CURSORGLOW_CONFIRM", text)
    if dialog then dialog.data = { fn = fn } end
end

------------------------------------------------------------
-- Dropdown menu (one shared list for every dropdown). Texture lists show
-- a small preview of each texture next to its name.
------------------------------------------------------------
local Menu = {}
do
    local ROWS, ROW_H = 14, 20
    local catcher, frame, rows
    local items, offset, onPick, showTextures, current = {}, 0, nil, false, nil

    local function Render()
        for i = 1, ROWS do
            local row = rows[i]
            local item = items[i + offset]
            if item then
                row.text:SetText(item.label)
                local sel = item.key == current
                local c = sel and T.accent or T.text
                row.text:SetTextColor(c[1], c[2], c[3])
                local path = showTextures and S().textureOptions[item.key]
                if path then
                    row.icon:SetTexture(path)
                    row.icon:Show()
                    row.iconBg:Show()
                    row.text:SetPoint("LEFT", 28, 0)
                else
                    row.icon:Hide()
                    row.iconBg:Hide()
                    row.text:SetPoint("LEFT", 6, 0)
                end
                row.key = item.key
                row:Show()
            else
                row:Hide()
            end
        end
    end

    local function Build()
        catcher = CreateFrame("Button", nil, UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN_DIALOG")
        catcher:SetScript("OnClick", function() Menu.Close() end)
        catcher:Hide()

        frame = CreateFrame("Frame", nil, catcher)
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        frame:SetFrameLevel(catcher:GetFrameLevel() + 5)
        Fill(frame, T.card)
        Border(frame, T.border)
        frame:EnableMouseWheel(true)
        frame:SetScript("OnMouseWheel", function(_, delta)
            offset = math.max(0, math.min(math.max(0, #items - ROWS), offset - delta * 3))
            Render()
        end)
        rows = {}
        for i = 1, ROWS do
            local row = CreateFrame("Button", nil, frame)
            row:SetHeight(ROW_H)
            row:SetPoint("TOPLEFT", 4, -4 - (i - 1) * ROW_H)
            row:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * ROW_H)
            local hi = row:CreateTexture(nil, "HIGHLIGHT")
            hi:SetAllPoints()
            hi:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 0.15)
            row.iconBg = row:CreateTexture(nil, "BORDER")
            row.iconBg:SetSize(18, 18)
            row.iconBg:SetPoint("LEFT", 5, 0)
            row.iconBg:SetColorTexture(T.stage[1], T.stage[2], T.stage[3], 1)
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(16, 16)
            row.icon:SetPoint("LEFT", 6, 0)
            row.icon:SetBlendMode("ADD")
            row.text = Text(row, 12)
            row.text:SetPoint("LEFT", 6, 0)
            row.text:SetPoint("RIGHT", -6, 0)
            row:SetScript("OnClick", function(self)
                local pick = onPick
                local key = self.key
                Menu.Close()
                if pick then pick(key) end
            end)
            rows[i] = row
        end
    end

    function Menu.Open(owner, list, selected, pickFn, textures)
        if not frame then Build() end
        items, onPick, showTextures, current = list, pickFn, textures, selected
        offset = 0
        for i, item in ipairs(items) do
            if item.key == selected then offset = math.max(0, math.min(#items - ROWS, i - 4)) end
        end
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2)
        frame:SetWidth(math.max(170, owner:GetWidth()))
        frame:SetHeight(math.min(ROWS, #items) * ROW_H + 8)
        catcher:Show()
        Render()
    end

    function Menu.Close()
        if catcher then catcher:Hide() end
    end
end

------------------------------------------------------------
-- Widgets
-- Every widget has :Refresh() that re-reads its setting, so pages stay
-- correct after a preset, an import or a profile change.
------------------------------------------------------------
local function ApplyDisabled(w)
    local off = w.spec and w.spec.disabled and w.spec.disabled() or false
    w.isDisabled = off and true or false
    w:SetAlpha(off and 0.4 or 1)
end

local function MakeToggle(parent, spec, width)
    local w = CreateFrame("Button", nil, parent)
    w.spec = spec
    w:SetSize(width, 26)
    local track = CreateFrame("Frame", nil, w)
    track:SetSize(34, 16)
    track:SetPoint("LEFT", 0, 0)
    w.trackBg = Fill(track, T.off, "ARTWORK")
    local knob = track:CreateTexture(nil, "OVERLAY")
    knob:SetSize(12, 12)
    knob:SetColorTexture(T.sidebar[1], T.sidebar[2], T.sidebar[3], 1)
    w.knob = knob
    w.label = Text(w, 12)
    w.label:SetPoint("LEFT", track, "RIGHT", 8, 0)
    w.label:SetPoint("RIGHT", w, "RIGHT", 0, 0)
    w.label:SetText(Resolve(spec.label))
    w:SetScript("OnClick", function(self)
        if self.isDisabled then return end
        spec.set(not spec.get())
        Refresh()
    end)
    function w:Refresh()
        local on = spec.get() and true or false
        local c = on and T.accent or T.off
        self.trackBg:SetColorTexture(c[1], c[2], c[3], 1)
        self.knob:ClearAllPoints()
        self.knob:SetPoint("CENTER", track, on and "RIGHT" or "LEFT", on and -8 or 8, 0)
        ApplyDisabled(self)
    end
    Tooltip(w, spec.label, spec.tip)
    return w
end

local function FormatValue(spec, v)
    if spec.fmt then return spec.fmt(v) end
    if spec.percent then return ("%d%%"):format(math.floor(v * 100 + 0.5)) end
    local step = spec.step or 1
    if step >= 1 then return tostring(math.floor(v + 0.5)) end
    if step >= 0.1 then return ("%.1f"):format(v) end
    return ("%.2f"):format(v)
end

local function MakeSlider(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    w:SetSize(width, 44)
    w.label = Text(w, 12)
    w.label:SetPoint("TOPLEFT", 0, 0)
    w.label:SetPoint("RIGHT", w, "RIGHT", -60, 0)
    w.label:SetText(Resolve(spec.label))

    local box = CreateFrame("EditBox", nil, w)
    box:SetSize(54, 18)
    box:SetPoint("TOPRIGHT", 0, 2)
    box:SetAutoFocus(false)
    box:SetFont(BODY_FONT, 11, "")
    box:SetJustifyH("CENTER")
    box:SetTextColor(T.text[1], T.text[2], T.text[3])
    Fill(box, T.sidebar)
    Border(box, T.border)
    w.box = box

    local slider = CreateFrame("Slider", nil, w)
    slider:SetOrientation("HORIZONTAL")
    slider:SetHeight(14)
    slider:SetPoint("BOTTOMLEFT", 0, 4)
    slider:SetPoint("BOTTOMRIGHT", 0, 4)
    slider:SetMinMaxValues(spec.min, spec.max)
    slider:SetValueStep(spec.step or 1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(4)
    track:SetColorTexture(T.off[1], T.off[2], T.off[3], 1)
    local fill = slider:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("LEFT"); fill:SetHeight(4)
    Accent(fill)
    w.fill = fill
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(10, 14)
    thumb:SetColorTexture(T.text[1], T.text[2], T.text[3], 1)
    slider:SetThumbTexture(thumb)
    w.slider = slider

    local updating = false
    local function UpdateFill(v)
        local pct = (v - spec.min) / math.max(0.0001, spec.max - spec.min)
        w.fill:SetWidth(math.max(1, width * math.max(0, math.min(1, pct))))
    end
    slider:SetScript("OnValueChanged", function(_, v)
        if updating or w.isDisabled then return end
        local step = spec.step or 1
        v = math.floor(v / step + 0.5) * step
        spec.set(v)
        box:SetText(FormatValue(spec, v))
        UpdateFill(v)
    end)
    slider:SetScript("OnMouseUp", function() Refresh() end)
    box:SetScript("OnEnterPressed", function(self)
        local txt = (self:GetText() or ""):gsub("%%", "")
        local v = tonumber(txt)
        if v and not w.isDisabled then
            if spec.percent then v = v / 100 end
            v = math.max(spec.min, math.min(spec.max, v))
            spec.set(v)
        end
        self:ClearFocus()
        Refresh()
    end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); w:Refresh() end)

    function w:Refresh()
        if box:HasFocus() then return end
        local v = tonumber(spec.get()) or spec.min
        updating = true
        slider:SetValue(v)
        updating = false
        box:SetText(FormatValue(spec, v))
        UpdateFill(v)
        ApplyDisabled(self)
        slider:EnableMouse(not self.isDisabled)
    end
    Tooltip(w, spec.label, spec.tip)
    return w
end

local function ListFrom(spec)
    local values = Resolve(spec.values) or {}
    local order = Resolve(spec.order)
    local list = {}
    if order then
        for _, key in ipairs(order) do
            if values[key] ~= nil then list[#list + 1] = { key = key, label = values[key] } end
        end
    else
        for key, label in pairs(values) do list[#list + 1] = { key = key, label = label } end
        table.sort(list, function(a, b) return tostring(a.label) < tostring(b.label) end)
    end
    if spec.dbKey then for _, item in ipairs(list) do item.label = T8(item.label) end end
    return list, values
end

local function MakeDropdown(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    w:SetSize(width, 44)
    w.label = Text(w, 12)
    w.label:SetPoint("TOPLEFT", 0, 0)
    w.label:SetText(Resolve(spec.label))
    local button = CreateFrame("Button", nil, w)
    button:SetHeight(22)
    button:SetPoint("BOTTOMLEFT", 0, 0)
    button:SetPoint("BOTTOMRIGHT", 0, 0)
    w.bg = Fill(button, T.sidebar)
    Border(button, T.border)
    w.iconBg = button:CreateTexture(nil, "BORDER")
    w.iconBg:SetSize(18, 18)
    w.iconBg:SetPoint("LEFT", 4, 0)
    w.iconBg:SetColorTexture(T.stage[1], T.stage[2], T.stage[3], 1)
    w.iconBg:Hide()
    w.icon = button:CreateTexture(nil, "ARTWORK")
    w.icon:SetSize(16, 16)
    w.icon:SetPoint("LEFT", 5, 0)
    w.icon:SetBlendMode("ADD")
    w.icon:Hide()
    w.value = Text(button, 12)
    w.value:SetPoint("LEFT", 8, 0)
    w.value:SetPoint("RIGHT", -20, 0)
    local arrow = AccentText(Text(button, 12))
    arrow:SetPoint("RIGHT", -7, 0)
    arrow:SetText("v")
    button:SetScript("OnEnter", function() SetBorderColor(button, T.accent) end)
    button:SetScript("OnLeave", function() SetBorderColor(button, T.border) end)
    button:SetScript("OnClick", function(self)
        if w.isDisabled then return end
        local list = ListFrom(spec)
        Menu.Open(self, list, spec.get(), function(key)
            spec.set(key)
            Refresh()
        end, spec.textures)
    end)
    function w:Refresh()
        local _, values = ListFrom(spec)
        local cur = spec.get()
        local label = values[cur] or tostring(cur or "")
        self.value:SetText(spec.dbKey and T8(label) or label)
        local path = spec.textures and S().textureOptions[cur]
        if path then
            self.icon:SetTexture(path)
            self.icon:Show()
            self.iconBg:Show()
            self.value:SetPoint("LEFT", 26, 0)
        else
            self.icon:Hide()
            self.iconBg:Hide()
            self.value:SetPoint("LEFT", 8, 0)
        end
        ApplyDisabled(self)
    end
    Tooltip(button, spec.label, spec.tip)
    return w
end

-- spec.getRGB returns r, g, b. spec.setRGB(r, g, b) stores it.
local function MakeColor(parent, spec, width)
    local w = CreateFrame("Button", nil, parent)
    w.spec = spec
    w:SetSize(width, 24)
    local swatch = CreateFrame("Frame", nil, w)
    swatch:SetSize(20, 20)
    swatch:SetPoint("LEFT", 0, 0)
    w.swatch = Fill(swatch, { 1, 1, 1, 1 }, "ARTWORK")
    Border(swatch, T.border)
    w.label = Text(w, 12)
    w.label:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    w.label:SetPoint("RIGHT", w, "RIGHT", 0, 0)
    w.label:SetText(Resolve(spec.label))
    w:SetScript("OnClick", function(self)
        if self.isDisabled then return end
        local r, g, b = spec.getRGB()
        OpenColorPicker(r or 1, g or 1, b or 1, function(nr, ng, nb)
            spec.setRGB(nr, ng, nb)
            self:Refresh()
            UpdateAccent()
        end)
    end)
    function w:Refresh()
        local r, g, b = spec.getRGB()
        self.swatch:SetColorTexture(r or 1, g or 1, b or 1, 1)
        ApplyDisabled(self)
    end
    Tooltip(w, spec.label, spec.tip)
    return w
end

local function MakeButton(parent, spec, width)
    local w = CreateFrame("Button", nil, parent)
    w.spec = spec
    w:SetSize(width, 26)
    if spec.primary then
        w.bg = Accent(w:CreateTexture(nil, "BACKGROUND"), 0.55)
        w.bg:SetAllPoints()
        Border(w, nil, true)
    else
        w.bg = Fill(w, T.card)
        Border(w, T.border)
    end
    w.label = Text(w, 12, spec.primary and T.sidebar or T.text)
    w.label:SetPoint("CENTER")
    w.label:SetJustifyH("CENTER")
    w:SetScript("OnEnter", function(self) SetBorderColor(self, spec.primary and T.gold or T.accent) end)
    w:SetScript("OnLeave", function(self) SetBorderColor(self, spec.primary and T.accent or T.border) end)
    w:SetScript("OnClick", function(self)
        if self.isDisabled then return end
        if spec.confirm then
            Confirm(Resolve(spec.confirm), function() spec.click(); Refresh() end)
        else
            spec.click()
            Refresh()
        end
    end)
    function w:Refresh()
        self.label:SetText(Resolve(spec.label))
        ApplyDisabled(self)
    end
    Tooltip(w, spec.label, spec.tip)
    return w
end

local function MakeInput(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    w:SetSize(width, 42)
    w.label = Text(w, 12)
    w.label:SetPoint("TOPLEFT", 0, 0)
    w.label:SetText(Resolve(spec.label))
    local box = CreateFrame("EditBox", nil, w)
    box:SetHeight(20)
    box:SetPoint("BOTTOMLEFT", 0, 0)
    box:SetPoint("BOTTOMRIGHT", 0, 0)
    box:SetAutoFocus(false)
    box:SetFont(BODY_FONT, 12, "")
    box:SetTextColor(T.text[1], T.text[2], T.text[3])
    box:SetTextInsets(6, 6, 0, 0)
    Fill(box, T.sidebar)
    Border(box, T.border)
    local function commit(self)
        if not w.isDisabled then spec.set(self:GetText() or "") end
        self:ClearFocus()
        Refresh()
    end
    box:SetScript("OnEnterPressed", commit)
    box:SetScript("OnEditFocusLost", function(self)
        if not w.isDisabled then spec.set(self:GetText() or "") end
    end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); w:Refresh() end)
    w.box = box
    function w:Refresh()
        if box:HasFocus() then return end
        box:SetText(spec.get() or "")
        ApplyDisabled(self)
        box:EnableMouse(not self.isDisabled)
    end
    Tooltip(w, spec.label, spec.tip)
    return w
end

-- A tall text box for share strings. spec.get fills it, spec.readOnly
-- selects everything on click so it is easy to copy.
local function MakeTextArea(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    local h = spec.height or 90
    w:SetSize(width, h + 18)
    w.label = Text(w, 12)
    w.label:SetPoint("TOPLEFT", 0, 0)
    w.label:SetText(Resolve(spec.label))
    local holder = CreateFrame("Frame", nil, w)
    holder:SetPoint("TOPLEFT", 0, -18)
    holder:SetPoint("BOTTOMRIGHT", 0, 0)
    Fill(holder, T.sidebar)
    Border(holder, T.border)
    local scroll = CreateFrame("ScrollFrame", nil, holder)
    scroll:SetPoint("TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    local box = CreateFrame("EditBox", nil, scroll)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetFont(BODY_FONT, 11, "")
    box:SetTextColor(T.text[1], T.text[2], T.text[3])
    box:SetWidth(width - 14)
    scroll:SetScrollChild(box)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, box:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 30)))
    end)
    holder:EnableMouse(true)
    holder:SetScript("OnMouseDown", function() box:SetFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    if spec.readOnly then
        box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        box:SetScript("OnTextChanged", function(self, user)
            if user then self:SetText(w.fixed or ""); self:HighlightText() end
        end)
    end
    w.box = box
    function w:SetValue(text)
        self.fixed = text or ""
        box:SetText(self.fixed)
    end
    function w:GetValue() return box:GetText() or "" end
    function w:Refresh() end
    return w
end

local function MakeDesc(parent, text, width, size)
    local w = CreateFrame("Frame", nil, parent)
    w:SetWidth(width)
    w.text = Text(w, size or 11, T.muted)
    w.text:SetPoint("TOPLEFT")
    w.text:SetWidth(width)
    w.text:SetJustifyV("TOP")
    w.text:SetWordWrap(true)
    w.text:SetText(Resolve(text) or "")
    w:SetHeight(math.max(14, w.text:GetStringHeight() + 4))
    function w:Refresh()
        if type(text) == "function" then
            self.text:SetText(text() or "")
            self:SetHeight(math.max(14, self.text:GetStringHeight() + 4))
        end
    end
    return w
end

-- A small picture with an optional caption, laid out in rows (Custom Cursor previews)
local function MakeImage(parent, spec)
    local iw, ih = spec.imageWidth or 40, spec.imageHeight or 40
    local w = CreateFrame(spec.pointerKey and "Button" or "Frame", nil, parent)
    w.spec = spec
    local cellWidth = spec.pointerKey and 81 or math.max(iw,64)
    w:SetSize(cellWidth, ih + 18)
    local tex = w:CreateTexture(nil, "ARTWORK")
    tex:SetSize(iw, ih)
    tex:SetPoint("TOP", 0, 0)
    tex:SetTexture(spec.image)
    if spec.coords then tex:SetTexCoord(unpack(spec.coords)) end
    w.caption = Text(w, 10, T.muted)
    w.caption:SetPoint("TOP", tex, "BOTTOM", 0, -2)
    w.caption:SetWidth(cellWidth)
    w.caption:SetJustifyH("CENTER")
    if spec.pointerKey then
        w.selection = w:CreateTexture(nil,"BACKGROUND")
        w.selection:SetAllPoints()
        w.selection:SetColorTexture(.1,.3,.34,.9)
        w:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
        w:SetScript("OnClick",function()
            P().cursorPointer = spec.pointerKey
            CG:ApplySettings()
            CG:RefreshSettings()
        end)
    end
    function w:Refresh()
        if spec.pointerKey then self.selection:SetShown(P().cursorPointer==spec.pointerKey) end
        self.caption:SetText(Resolve(spec.label) or "")
    end
    w:Refresh()
    -- Two word names wrap onto a second line, so make room for it
    w:SetHeight(ih + 6 + math.max(spec.pointerKey and 26 or 12, w.caption:GetStringHeight()))
    return w
end

local function MakeHeader(parent, text, width)
    local w = CreateFrame("Frame", nil, parent)
    w:SetSize(width, 30)
    local fs = w:CreateFontString(nil, "OVERLAY")
    fs:SetFont(TITLE_FONT, 16, "")
    fs:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    fs:SetPoint("LEFT", 0, -2)
    fs:SetText(text)
    local line = w:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("LEFT", fs, "RIGHT", 10, 0)
    line:SetPoint("RIGHT", w, "RIGHT", 0, -2)
    line:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.8)
    local dot = w:CreateTexture(nil, "ARTWORK")
    dot:SetSize(5, 5)
    dot:SetPoint("RIGHT", w, "RIGHT", 0, -2)
    dot:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
    function w:Refresh() end
    return w
end

-- A grid of clickable cards. spec.items = { {key, label, sub, tip, color}, ... }
local function MakeCards(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    local cols = spec.cols or 3
    local gap = 8
    local cw = math.floor((width - gap * (cols - 1)) / cols)
    local ch = spec.cardHeight or 48
    w.cards = {}
    for i, item in ipairs(spec.items) do
        local c = CreateFrame("Button", nil, w)
        c:SetSize(cw, ch)
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        c:SetPoint("TOPLEFT", col * (cw + gap), -row * (ch + gap))
        c.bg = Fill(c, T.card)
        Border(c, T.border)
        if item.swatch then
            local sw = c:CreateTexture(nil, "ARTWORK")
            sw:SetSize(5, ch - 12)
            sw:SetPoint("LEFT", 6, 0)
            sw:SetColorTexture(item.swatch[1], item.swatch[2], item.swatch[3], 1)
        end
        c.text = c:CreateFontString(nil, "OVERLAY")
        c.text:SetFont(TITLE_FONT, 14, "")
        c.text:SetTextColor(T.text[1], T.text[2], T.text[3])
        c.text:SetPoint("CENTER", 0, item.sub and 7 or 0)
        c.text:SetText(T8(item.label))
        if item.color then c.text:SetTextColor(item.color[1], item.color[2], item.color[3]) end
        if item.sub then
            c.sub = Text(c, 10, T.muted)
            c.sub:SetPoint("BOTTOM", 0, 6)
            c.sub:SetJustifyH("CENTER")
            c.sub:SetText(item.sub)
        end
        c.key = item.key
        c:SetScript("OnEnter", function(self)
            self.bg:SetColorTexture(T.cardHi[1], T.cardHi[2], T.cardHi[3], 1)
            if item.tip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(item.label, 1, 1, 1)
                GameTooltip:AddLine(Resolve(item.tip), 0.85, 0.85, 0.85, true)
                GameTooltip:Show()
            end
        end)
        c:SetScript("OnLeave", function(self)
            self.bg:SetColorTexture(T.card[1], T.card[2], T.card[3], 1)
            GameTooltip:Hide()
        end)
        c:SetScript("OnClick", function(self)
            if w.isDisabled then return end
            spec.pick(self.key)
            Refresh()
        end)
        w.cards[i] = c
    end
    local rows = math.ceil(#spec.items / cols)
    w:SetSize(width, rows * ch + math.max(0, rows - 1) * gap)
    function w:Refresh()
        local sel = spec.selected and spec.selected()
        for _, c in ipairs(self.cards) do
            SetBorderColor(c, (c.key == sel) and T.accent or T.border)
        end
        ApplyDisabled(self)
    end
    return w
end

-- Every glow texture as a clickable tile, tinted with the player's glow color
local function MakeTextureGrid(parent, spec, width)
    local w = CreateFrame("Frame", nil, parent)
    w.spec = spec
    w.isTextureGrid = true
    local size, gap = 46, 6
    local cols = math.max(1, math.floor((width + gap) / (size + gap)))
    local keys = { "none" }
    for _, k in ipairs(S().orderedKeys) do keys[#keys + 1] = k end
    w.tiles = {}
    for i, key in ipairs(keys) do
        local t = CreateFrame("Button", nil, w)
        t:SetSize(size, size)
        local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
        t:SetPoint("TOPLEFT", col * (size + gap), -row * (size + gap))
        t.bg = Fill(t, T.stage)
        Border(t, T.border)
        t.key = key
        if key == "none" then
            local fs = Text(t, 10, T.muted)
            fs:SetPoint("CENTER")
            fs:SetJustifyH("CENTER")
            fs:SetText(T8("None"))
        else
            t.img = t:CreateTexture(nil, "ARTWORK")
            t.img:SetPoint("TOPLEFT", 4, -4)
            t.img:SetPoint("BOTTOMRIGHT", -4, 4)
            t.img:SetTexture(S().textureOptions[key])
            t.img:SetBlendMode("ADD")
        end
        local name = key == "none" and "None" or (S().textureValues[key] or key)
        t:SetScript("OnEnter", function(self)
            self.bg:SetColorTexture(T.cardHi[1], T.cardHi[2], T.cardHi[3], 1)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(name, 1, 1, 1)
            if key == "none" then
                GameTooltip:AddLine("Turns off the glow and tail. Handy if you only want the outline, a custom cursor or other effects.", 0.85, 0.85, 0.85, true)
            end
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", function(self)
            self.bg:SetColorTexture(T.stage[1], T.stage[2], T.stage[3], 1)
            GameTooltip:Hide()
        end)
        t:SetScript("OnClick", function(self)
            spec.set(self.key)
            Refresh()
        end)
        w.tiles[i] = t
    end
    local rows = math.ceil(#keys / cols)
    w:SetSize(width, rows * size + (rows - 1) * gap)
    function w:Refresh()
        local cur = spec.get()
        local r, g, b = S().ResolveColor(S().UnpackColor(P().color, 1, 1, 1))
        for _, t in ipairs(self.tiles) do
            SetBorderColor(t, t.key == cur and T.accent or T.border)
            if t.img then t.img:SetVertexColor(r, g, b, 1) end
        end
    end
    return w
end

------------------------------------------------------------
-- Page builder
-- Lays widgets out top to bottom, two to a row for half width ones and in
-- wrapping rows for pictures. It also records what it builds so the search
-- box can find any setting.
------------------------------------------------------------
local Builder = {}
Builder.__index = Builder

local function NewBuilder(child, width, page)
    return setmetatable({ child = child, width = width, y = 0, x = 0, rowH = 0, widgets = {},
        page = page, entries = {}, header = page and page.name or "" }, Builder)
end

function Builder:NewRow()
    if self.x > 0 then
        self.y = self.y + self.rowH + 8
        self.x, self.rowH = 0, 0
    end
end

function Builder:Place(w, mode)
    local width = self.width
    if mode == "half" then
        local hw = math.floor((width - 16) / 2)
        if self.x > 0 and self.x + hw > width + 1 then self:NewRow() end
        w:SetPoint("TOPLEFT", self.child, "TOPLEFT", self.x, -self.y)
        self.x = self.x + hw + 16
        self.rowH = math.max(self.rowH, w:GetHeight())
        if self.x >= width then self:NewRow() end
    elseif mode == "inline" then
        local iw = w:GetWidth()
        if self.x > 0 and self.x + iw > width then self:NewRow() end
        w:SetPoint("TOPLEFT", self.child, "TOPLEFT", self.x, -self.y)
        self.x = self.x + iw + 8
        self.rowH = math.max(self.rowH, w:GetHeight())
    else
        self:NewRow()
        w:SetPoint("TOPLEFT", self.child, "TOPLEFT", 0, -self.y)
        self.y = self.y + w:GetHeight() + 8
    end
    self.widgets[#self.widgets + 1] = w
    self.lastWasHeader = false
    return w
end

local function HalfWidth(b) return math.floor((b.width - 16) / 2) end

function Builder:Record(kind, spec)
    self.entries[#self.entries + 1] = { kind = kind, spec = spec, header = self.header, page = self.page }
end

function Builder:Header(text)
    text = T8(text)
    if self.lastWasHeader and self.lastHeaderText == text then return end
    self:NewRow()
    if self.y > 0 then self.y = self.y + 6 end
    self.header = text
    local w = self:Place(MakeHeader(self.child, text, self.width))
    self.lastWasHeader, self.lastHeaderText = true, text
    return w
end
function Builder:Desc(text, size) return self:Place(MakeDesc(self.child, text, self.width, size)) end

local MAKERS = { Toggle = MakeToggle, Slider = MakeSlider, Dropdown = MakeDropdown, Color = MakeColor,
    Button = MakeButton, Input = MakeInput }

-- Wraps a widget with its plain description underneath. The description
-- fades with the widget when the setting is unavailable.
local function WithDesc(parent, w, spec, width)
    local text = Resolve(spec.desc)
    if not text or text == "" then return w end
    local box = CreateFrame("Frame", nil, parent)
    box.spec = spec
    w:SetParent(box)
    w:ClearAllPoints()
    w:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0)
    local fs = Text(box, 11, T.muted)
    fs:SetPoint("TOPLEFT", w, "BOTTOMLEFT", 0, -2)
    fs:SetWidth(width)
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(true)
    fs:SetText(text)
    box.inner, box.descText = w, fs
    box:SetSize(width, w:GetHeight() + 2 + math.max(12, fs:GetStringHeight()) + 6)
    function box:Refresh()
        if self.inner.Refresh then self.inner:Refresh() end
        self.descText:SetAlpha(self.inner.isDisabled and 0.5 or 1)
    end
    return box
end

for kind, maker in pairs(MAKERS) do
    Builder[kind] = function(self, spec)
        if spec.hidden and spec.hidden() then return end
        if self.page and (self.page.key == "welcome" or self.page.key == "share"
            or self.page.key == "profiles") then
            -- These controls need their neighbouring input fields. Search opens
            -- the real page rather than constructing a second disconnected form.
            local page = self.page.key
            self:Record("Button", { label = spec.label, desc = spec.desc,
                click = function() CG:OpenSettingsPage(page) end })
        else
            self:Record(kind, spec)
        end
        local half = spec.half
        local width = half and HalfWidth(self) or self.width
        local w = WithDesc(self.child, maker(self.child, spec, width), spec, width)
        return self:Place(w, half and "half" or nil)
    end
end

function Builder:Cards(spec) return self:Place(MakeCards(self.child, spec, self.width)) end
function Builder:TextureGrid(spec) return self:Place(MakeTextureGrid(self.child, spec, self.width)) end
function Builder:TextArea(spec) return self:Place(MakeTextArea(self.child, spec, self.width)) end
function Builder:Image(spec) return self:Place(MakeImage(self.child, spec), "inline") end
function Builder:Finish()
    self:NewRow()
    return self.y + 10
end

------------------------------------------------------------
-- Reading the existing option tables
-- Turns Ace option nodes into the specs above. get, set, disabled and
-- hidden are inherited from parent groups the same way AceConfig does it.
------------------------------------------------------------
local INHERIT = { "get", "set", "func", "disabled", "hidden" }

local function SortedArgs(args)
    local list = {}
    for key, node in pairs(args or {}) do
        if type(node) == "table" then list[#list + 1] = { key = key, node = node } end
    end
    table.sort(list, function(a, b)
        local oa, ob = a.node.order or 100, b.node.order or 100
        if oa ~= ob then return oa < ob end
        return tostring(a.key) < tostring(b.key)
    end)
    return list
end

local function MakeInfo(root, path, node)
    local info = { options = root, option = node, type = node.type, arg = node.arg,
        uiType = "dialog", uiName = "CursorGlow", appName = "CursorGlow" }
    for i, k in ipairs(path) do info[i] = k end
    return info
end

local function Inherit(parent, node)
    local h = {}
    for _, k in ipairs(INHERIT) do
        h[k] = node[k]
        if h[k] == nil then h[k] = parent[k] end
    end
    return h
end

local function NodeIsHidden(h, info)
    local hid = h.hidden
    if type(hid) == "function" then return hid(info) end
    return hid and true or false
end

-- Lowercase texture dropdowns get previews when they list the glow textures
local function IsTextureList(values)
    return values == S().textureValues
end

function Builder:AceOption(root, node, path, h, opts)
    local info = MakeInfo(root, path, node)
    if NodeIsHidden(h, info) then return end
    local t = node.type
    local function call(fn, ...) if type(fn) == "function" then return fn(info, ...) end end
    local label = function() return Resolve(node.name, info) end
    -- The plain description shows under the setting, so there's no tooltip
    local key = path[#path]
    local about = (not (opts and opts.nodesc)) and (DESC[key] or Resolve(node.desc, info)) or nil
    if about and GetLocale() ~= "enUS" and GetLocale() ~= "enGB" and type(node.desc) == "string" then
        -- Prefer an existing localized Ace option hint over an English book description.
        if CG.HasHint(node.desc) then about = node.desc end
    end
    if type(about) ~= "string" then about = nil end
    local tip = nil
    local disabled = function()
        local d = h.disabled
        if type(d) == "function" then return d(info) and true or false end
        return d and true or false
    end
    local full = node.width == "full" or (opts and opts.full)
    local half = not full

    if t == "toggle" then
        return self:Toggle({ label = label, tip = tip, desc = about, half = half, disabled = disabled, dbKey = key,
            get = function() return call(h.get) end,
            set = function(v) call(h.set, v) end })
    elseif t == "range" then
        return self:Slider({ label = label, tip = tip, desc = about, half = half, disabled = disabled, dbKey = key,
            min = node.softMin or node.min or 0, max = node.softMax or node.max or 1,
            step = node.step or node.bigStep or 0.01, percent = node.isPercent,
            get = function() return call(h.get) end,
            set = function(v) call(h.set, v) end })
    elseif t == "select" then
        local raw = node.values
        return self:Dropdown({ label = label, tip = tip, desc = about, half = half, disabled = disabled, dbKey = key,
            values = function() return Resolve(raw, info) end,
            order = node.sorting and function() return Resolve(node.sorting, info) end
                or (IsTextureList(raw) and function()
                    local o = {}
                    for _, k in ipairs(S().orderedKeys) do o[#o + 1] = k end
                    return o
                end) or nil,
            textures = IsTextureList(raw),
            get = function() return call(h.get) end,
            set = function(v) call(h.set, v) end })
    elseif t == "color" then
        return self:Color({ label = label, tip = tip, desc = about, half = half, disabled = disabled, dbKey = key,
            getRGB = function() return call(h.get) end,
            setRGB = function(r, g, b) call(h.set, r, g, b, 1) end })
    elseif t == "execute" then
        local confirm = node.confirm and (node.confirmText or "Are you sure?") or nil
        return self:Button({ label = label, tip = tip, desc = about, half = half, disabled = disabled, confirm = confirm,
            click = function() call(node.func or h.func) end })
    elseif t == "input" then
        return self:Input({ label = label, tip = tip, desc = about, half = false, disabled = disabled,
            get = function() return call(h.get) end,
            set = function(v) call(h.set, v) end })
    elseif t == "description" then
        if node.image then
            return self:Image({ image = Resolve(node.image, info), coords = Resolve(node.imageCoords, info),
                imageWidth = node.imageWidth, imageHeight = node.imageHeight, label = label, pointerKey = node.pointerKey })
        end
        local size = node.fontSize == "medium" and 12 or (node.fontSize == "large" and 14 or 11)
        local text = function() return Resolve(node.name, info) end
        if (text() or ""):match("^%s*$") then return end
        return self:Desc(text, size)
    elseif t == "header" then
        return self:Header(Resolve(node.name, info) or "")
    end
end

function Builder:AceArgs(root, group, path, h, opts)
    for _, item in ipairs(SortedArgs(group.args)) do
        local key, node = item.key, item.node
        if not (opts and opts.skip and opts.skip[key]) then
            local cpath = {}
            for i, k in ipairs(path) do cpath[i] = k end
            cpath[#cpath + 1] = key
            local ch = Inherit(h, node)
            if opts and opts.skipKey == key then
                -- the spell's own on switch sits at the top of the page
            elseif node.type == "group" then
                local info = MakeInfo(root, cpath, node)
                if not NodeIsHidden(ch, info) then
                    self:Header(Resolve(node.name, info) or "")
                    self:AceArgs(root, node, cpath, ch, opts)
                end
            else
                self:AceOption(root, node, cpath, ch, opts and opts.nodeOpts and opts.nodeOpts[key])
            end
        end
    end
end

-- Walks to a node, keeping inherited handlers. Returns node, path, handlers.
local function Locate(root, path)
    local node, h = root, Inherit({}, root)
    local walked = {}
    for _, k in ipairs(path) do
        node = node.args and node.args[k]
        if not node then return nil end
        walked[#walked + 1] = k
        h = Inherit(h, node)
    end
    return node, walked, h
end

-- Draws a whole table or one group of it. opts.skip hides keys,
-- opts.noHeader leaves out the group's own header.
function Builder:Ace(root, path, opts)
    if not root then return end
    local node, walked, h = Locate(root, path or {})
    if not node then return end
    if node.type == "group" and node ~= root and not (opts and opts.noHeader) then
        self:Header(Resolve(node.name, MakeInfo(root, walked, node)) or "")
    end
    self:AceArgs(root, node, walked, h, opts)
end

-- Draws one option by path, for pages that pick settings from several places
function Builder:AceNode(root, path, opts)
    if not root then return end
    local node, walked, h = Locate(root, path)
    if not node then return end
    return self:AceOption(root, node, walked, h, opts)
end

local function ExtraTable(id)
    for _, page in ipairs(CG.extraOptionPages or {}) do
        if page.id == id then return page.options end
    end
end

local function MainTable() return S().options end

local function TableFor(id)
    if id == "main" then return MainTable() end
    if id == "wacky" then return CG.wackyOptionsTable end
    return ExtraTable(id)
end

local function Copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = Copy(x) end
    return t
end

------------------------------------------------------------
-- Window state
------------------------------------------------------------
local win
local spellByKey, chapterOf, chapterIndex = {}, {}, {}
local spellPages = {}
local slotButtons, tabButtons = {}, {}
local allEntries = {}
local currentChapter, currentSpell
local presetUndo, lastPreset
local EFFECT_BY_ID = {}
local StartTrial, EndTrial, StopTour, TrialRunning, SetPreviewActive

for ci, ch in ipairs(CHAPTERS) do
    ch.title, ch.blurb = T8(ch.title), T8(ch.blurb)
    chapterIndex[ch.key] = ci
    for _, sp in ipairs(ch.spells) do
        sp.name = T8(sp.name)
        spellByKey[sp.key] = sp
        chapterOf[sp.key] = ch
    end
end

-- Old page names from 8.6 betas and What's New links still land somewhere sensible
local OLD_PAGES = { home = "p_clean", presets = "p_clean", trails = "tail", effects = "wisp", cursor = "pointer",
    celebrations = "fw", themes = "holiday", games = "ink", find = "shake", access = "access",
    profiles = "profiles" }

-- Reads a spell's on switch straight from its option, or its own active() check
local function SpellActive(sp)
    if sp.active then
        local ok, v = pcall(sp.active)
        return ok and v and true or false
    end
    if not sp.enable then return nil end
    local root = TableFor(sp.enable[1])
    if not root then return nil end
    local node = root
    local h = { get = root.get }
    for _, k in ipairs(sp.enable[2]) do
        node = node.args and node.args[k]
        if not node then return nil end
        if node.get then h.get = node.get end
    end
    if type(h.get) ~= "function" then return nil end
    local info = { options = root, option = node, type = node.type }
    for i, k in ipairs(sp.enable[2]) do info[i] = k end
    local ok, v = pcall(h.get, info)
    return ok and v and true or false
end


------------------------------------------------------------
-- Looks: the part of your settings a preset changes
------------------------------------------------------------
local function LookFromValues(values)
    local look = {}
    for k, v in pairs(S().defaults.profile) do
        if CG.presets.isPresetKey(k) then look[k] = Copy(v) end
    end
    for k, v in pairs(values or {}) do look[k] = Copy(v) end
    return look
end

local function SnapshotLook()
    local p, look = P(), {}
    for k in pairs(S().defaults.profile) do
        if CG.presets.isPresetKey(k) then look[k] = Copy(p[k]) end
    end
    return look
end

local function NotifyModules()
    local E = CG.engine
    if E and E.NotifyAll then pcall(E.NotifyAll) end
end

------------------------------------------------------------
-- Auto Switch
-- Picks a profile for each kind of place: the open world, dungeons, raids,
-- PvP and delves. Zoning in switches to it, zoning out goes back to the
-- profile you were using. Choosing a preset or a saved look makes a profile
-- for it with your other settings copied over, so the
-- look changes and nothing else does.
------------------------------------------------------------
local SITUATIONS = {
    { key = "world", name = "Open World", desc = "Cities, questing, gathering and everywhere outside an instance." },
    { key = "party", name = "Dungeons", desc = "Normal, heroic, Mythic and Mythic+ dungeons, follower dungeons included." },
    { key = "raid", name = "Raids", desc = "Every raid, Raid Finder included." },
    { key = "pvp", name = "Battlegrounds & Arenas", desc = "Battlegrounds, arenas and other instanced PvP." },
    { key = "scenario", name = "Delves & Scenarios", desc = "Delves, scenarios and other small instances." },
}
local SITUATION_NAME = {}
for _, sit in ipairs(SITUATIONS) do SITUATION_NAME[sit.key] = T8(sit.name) end

local autoSwitching = false

local function AS()
    local c = CG.dbChar.char
    if type(c.autoSwitch) ~= "table" then c.autoSwitch = {} end
    return c.autoSwitch
end

AutoSwitchOn = function() return AS().enabled and true or false end

local function CurrentSituation()
    local inInstance, kind = false, nil
    if IsInInstance then inInstance, kind = IsInInstance() end
    if not inInstance then return "world" end
    if kind == "arena" or kind == "pvp" then return "pvp" end
    if kind == "party" or kind == "raid" or kind == "scenario" then return kind end
    return "world"
end

local function ProfileExists(name)
    for _, n in ipairs(CG.db:GetProfiles()) do
        if n == name then return true end
    end
    return false
end

local function SwitchQuietly(name)
    autoSwitching = true
    local ok = pcall(CG.db.SetProfile, CG.db, name)
    autoSwitching = false
    return ok
end

local function AutoSwitchEvaluate()
    if not CG.db then return end
    local a = AS()
    if not a.enabled then return end
    -- Older releases shared generated profiles by display name. Copy once per
    -- character and retain the old account-wide profile as a migration source.
    if not a.isolatedLooks then
        local migrated = {}
        for _, entry in ipairs(SITUATIONS) do
            local old = a[entry.key]
            if old and old:match("^Look: ") and CG.db.profiles[old] then
                if not migrated[old] then
                    local name = CG:NewLookName(old:sub(7))
                    CG.db.profiles[name] = Copy(CG.db.profiles[old])
                    migrated[old] = name
                end
                a[entry.key] = migrated[old]
            end
        end
        a.isolatedLooks = true
    end
    local sit = CurrentSituation()
    local target = a[sit]
    local cur = CG.db:GetCurrentProfile()
    if target and ProfileExists(target) then
        if cur ~= target then
            if not a.home then a.home = cur end
            if not SwitchQuietly(target) then return end
            if a.announce ~= false then
                CG:Print(SITUATION_NAME[sit] .. "  ->  " .. target)
            end
        end
    elseif a.home then
        local home = a.home
        a.home = nil
        if ProfileExists(home) and cur ~= home then
            SwitchQuietly(home)
            if a.announce ~= false then
                CG:Print(T8("Current profile") .. "  " .. home)
            end
        end
    end
end
CG.AutoSwitchEvaluate = AutoSwitchEvaluate

-- Turning Auto Switch off, or changing profile yourself, puts you back in charge
local function AutoSwitchGoHome()
    local a = AS()
    local home = a.home
    a.home = nil
    if home and ProfileExists(home) and CG.db:GetCurrentProfile() ~= home then
        SwitchQuietly(home)
    end
end

-- Allocate a short unique account-wide name, even for identical display
-- names, long localized labels and two characters with the same first name.
function CG:NewLookName(label)
    local g, name = G()
    repeat
        g.lookSequence = (tonumber(g.lookSequence) or 0) + 1
        name = "Look #" .. g.lookSequence .. ": " .. label
        if (strlenutf8 or string.len)(name) > 50 then name = "Look #" .. g.lookSequence end
    until not ProfileExists(name)
    return name
end

local function MakeLookProfile(id, label, look)
    local a = AS()
    a.generated = a.generated or {}
    local name = a.generated[id]
    local source = a.home or CG.db:GetCurrentProfile()
    -- Never replace a live profile or a manually selected home profile.
    if name and name == CG.db:GetCurrentProfile() and name ~= source then
        local p = CG.db.profile
        for k, v in pairs(look) do p[k] = Copy(v) end
        CG:ApplySettings()
        return name
    end
    if not name or name == source or not ProfileExists(name) then
        name = CG:NewLookName(label)
    end
    local p = Copy(CG.db.profiles[source] or CG.db.profile)
    for k, v in pairs(look) do p[k] = Copy(v) end
    CG.db.profiles[name] = p
    a.generated[id] = name
    return name
end

local function AutoSwitchValues()
    local values, order = { ["-"] = T8("Don't change") }, { "-" }
    local profiles = {}
    for _, n in ipairs(CG.db:GetProfiles()) do profiles[#profiles + 1] = n end
    table.sort(profiles)
    for _, n in ipairs(profiles) do
        values[n] = T8("Profiles") .. " / " .. n
        order[#order + 1] = n
    end
    for _, look in ipairs(G().myLooks or {}) do
        local k = "look:" .. look.id
        values[k] = T8("My Looks") .. " / " .. look.name
        order[#order + 1] = k
    end
    for _, pr in ipairs(CG.presets and CG.presets.list or {}) do
        local k = "preset:" .. pr.id
        values[k] = T8("Preset") .. " / " .. T8(pr.name)
        order[#order + 1] = k
    end
    return values, order
end

local function AutoSwitchSet(sit, v)
    local a = AS()
    if v == "-" or v == nil then
        a[sit] = nil
    elseif v:find("^preset:") then
        local id = v:sub(8)
        local look, pr = CG.presets.look(id)
        if look then
            a[sit] = MakeLookProfile(v, pr.name, look)
        end
    elseif v:find("^look:") then
        local id = v:sub(6)
        for _, look in ipairs(G().myLooks or {}) do
            if look.id == id then
                a[sit] = MakeLookProfile(v, look.name, LookFromValues(look.values))
            end
        end
    else
        a[sit] = v
    end
    AutoSwitchEvaluate()
end

local autoFrame = CreateFrame("Frame")
autoFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
autoFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
autoFrame:SetScript("OnEvent", function()
    if not CG.db then return end
    if not autoFrame.hooked then
        autoFrame.hooked = true
        CG.db.RegisterCallback(autoFrame, "OnProfileChanged", function()
            if not autoSwitching then AS().home = nil end
        end)
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(1, AutoSwitchEvaluate)
    else
        AutoSwitchEvaluate()
    end
end)


------------------------------------------------------------
-- Special pages: the ones that aren't just an effect's options
------------------------------------------------------------
local CUSTOM = {}

CUSTOM.collections = CG.collections.Page
CUSTOM.glow = function(b)
    local main = MainTable()
    b:Header("Legacy shapes")
    b:Button({label="Open Collections", click=function() CG:OpenSettingsPage("collections") end})
    b:Desc("Click a shape to use it. Each one is shown in your current glow color. None turns the glow off, for when you only want the outline, a custom pointer or other effects.")
    b:TextureGrid({
        dbKey = "texture",
        get = function() return P().texture end,
        set = function(v)
            P().collection = "Legacy"
            P().texture = v
            S().ApplyMainTexture()
        end })
    b:Header("Color and Size")
    b:AceNode(main, { "appearance", "color" })
    b:AceNode(main, { "appearance", "useClassColor" })
    b:AceNode(main, { "appearance", "opacity" }, { full = true })
    b:AceNode(main, { "appearance", "minSize" })
    b:AceNode(main, { "appearance", "maxSize" })
    b:AceNode(main, { "appearance", "staticSizeEnabled" }, { full = true })
end

CUSTOM.setup = function(b)
    local main = MainTable()
    b:Header("When CursorGlow Shows")
    b:AceNode(main, { "general", "operationMode" }, { full = true })
    b:AceNode(main, { "general", "showMinimapIcon" }, { full = true })
    b:Header("This Book")
    b:Slider({ label = "Book Size", min = 0.6, max = 1.3, step = 0.05, percent = true,
        desc = "Makes this book bigger or smaller on your screen. Handy on small screens or high resolutions.",
        get = function() return G().settingsScale or 1 end,
        set = function(v)
            G().settingsScale = v
            if CG.settingsWindow then CG.settingsWindow:SetScale(v) end
        end })
    b:Toggle({ label = "Show What's New After Updates",
        desc = "On your first login after an update, a page lists what's new. It shows once per update. Type /cgnew to see it again any time.",
        get = function() return G().showWhatsNew ~= false end,
        set = function(v) G().showWhatsNew = v end })
    b:Button({ label = "Show What's New", half = true, desc = "Opens the list of what's new in this version.",
        click = function() CG:ShowWhatsNew() end })
end

-- One row per preset: its color, name, a line about it, and Preview / Use It
local PresetPreview, PresetUse, PresetPreviewing, DeleteMyLook

local function MakePresetRow(parent, pr, width)
    local row = CreateFrame("Frame", nil, parent)
    row.spec = { label = pr.name }
    row.sel = Fill(row, T.card)
    row.sel:SetAlpha(0)
    Border(row, T.border)
    local swatch = row:CreateTexture(nil, "ARTWORK")
    swatch:SetPoint("TOPLEFT", 1, -1)
    swatch:SetPoint("BOTTOMLEFT", 1, 1)
    swatch:SetWidth(6)
    local c = pr.swatch or pr.values.color or { 1, 1, 1 }
    swatch:SetColorTexture(c[1], c[2], c[3], 1)
    local name = row:CreateFontString(nil, "OVERLAY")
    name:SetFont(TITLE_FONT, 16, "")
    name:SetTextColor(T.text[1], T.text[2], T.text[3])
    name:SetPoint("TOPLEFT", 16, -8)
    name:SetWidth(width - (pr.mine and 300 or 266))
    name:SetJustifyH("LEFT")
    name:SetWordWrap(true)
    name:SetText(pr.mine and pr.name or T8(pr.name))
    local using = Text(row, 11, T.on)
    using:SetPoint("LEFT", name, "RIGHT", 8, 0)
    using:SetText(T8("In use"))
    local btnW = pr.mine and 70 or 86
    local textW = width - 16 - btnW * (pr.mine and 3 or 2) - 30
    local about = Text(row, 11, T.muted)
    about:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -4)
    about:SetWidth(textW)
    about:SetJustifyV("TOP")
    about:SetWordWrap(true)
    about:SetText(pr.mine and pr.desc or T8(pr.desc))
    row:SetSize(width, math.max(58, 8 + math.max(18, name:GetStringHeight()) + 4 + about:GetStringHeight() + 10))
    local use = MakeButton(row, { label = "Use It", primary = true,
        click = function() PresetUse(pr) end }, btnW)
    use:SetPoint("RIGHT", -8, 0)
    use:Refresh()
    if pr.mine then
        local del = MakeButton(row, { label = "Delete",
            confirm = T8("Delete saved look?") .. "  " .. pr.name,
            click = function() DeleteMyLook(pr) end }, btnW)
        del:SetPoint("RIGHT", use, "LEFT", -6, 0)
        del:Refresh()
        use = del
    end
    local prev = MakeButton(row, {
        label = function() return PresetPreviewing(pr) and "Stop" or "Preview" end,
        tip = "Shows this look in the scrying pool for 10 seconds without changing your settings.",
        click = function() PresetPreview(pr) end }, btnW)
    prev:SetPoint("RIGHT", use, "LEFT", -6, 0)
    function row:Refresh()
        local inUse = lastPreset == pr.name
        using:SetShown(inUse)
        local previewing = PresetPreviewing(pr)
        self.sel:SetAlpha((inUse or previewing) and 1 or 0)
        SetBorderColor(self, previewing and T.accent or T.border)
        prev:Refresh()
    end
    row:Refresh()
    return row
end

CUSTOM.welcome = function(b)
    local choices, order, selected = {}, { "minimal", "raid", "hivis", "calm" }, "raid"
    for _, pr in ipairs(CG.presets.list) do choices[pr.id] = pr end
    local values = {}
    for _, id in ipairs(order) do values[id] = T8(choices[id].name) end
    b:Header("1. Choose a look")
    b:Dropdown({ label = "Preset", values = values, order = order,
        get = function() return selected end,
        set = function(v) EndTrial(); selected = v end })
    b:Button({ label = "Preview", primary = true,
        click = function() PresetPreview(choices[selected]) end })
    b:Header("2. Choose visibility")
    local modes = { "enabledAlways", "enabledAlwaysOnCursor", "enabledInCombat", "disabled" }
    local mode
    CG.ResetSetup = function() mode = nil end
    b:Dropdown({ label = "Operation Mode", order = modes, dbKey = "operationMode",
        values = MainTable().args.general.args.operationMode.values,
        get = function() return mode or P().operationMode end,
        set = function(v) mode = v end })
    b:Header("3. Save to this profile")
    b:Desc(function() return T8("Current profile") .. "  " .. CG.db:GetCurrentProfile() end)
    b:Button({ label = "Apply", primary = true, half = true,
        click = function()
            StopTour()
            EndTrial()
            if mode then P().operationMode = mode end
            mode = nil
            PresetUse(choices[selected])
            CG:OpenSettingsPage("glow")
        end })
    b:Button({ label = "Skip", half = true,
        click = function() StopTour(); EndTrial(); mode = nil; win:Hide() end })
    b:Button({ label = "All presets", click = function()
        EndTrial()
        CG:OpenSettingsPage("p_clean")
    end })
end

CUSTOM.presetGroup = function(b, sp)
    b:Desc(function()
        return lastPreset and ("|cff7a1a0aIn use:|r " .. lastPreset .. ". Undo puts back your own look from before you started using presets.")
            or "Preview a look to see it in the scrying pool, then click Use It to keep it. A preset changes your glow, tail and Wacky Magic. It never touches Celebrations, Themes, Games, Shake to Find, accessibility or speed settings."
    end, 12)
    b:Button({ label = "Undo Presets", half = true,
        disabled = function() return presetUndo == nil end,
        desc = "Goes back to your own look from before the first preset you used.",
        click = function()
            if not presetUndo then return end
            EndTrial()
            local p = P()
            for k, v in pairs(presetUndo) do p[k] = Copy(v) end
            presetUndo, lastPreset = nil, nil
            CG:ApplySettings()
        end })
    b:NewRow()
    for _, pr in ipairs(CG.presets and CG.presets.list or {}) do
        if pr.group == sp.group then
            b:Record("Button", { label = "Use the " .. pr.name .. " preset", desc = pr.desc,
                click = function() PresetUse(pr) end })
            b:Place(MakePresetRow(b.child, pr, b.width))
        end
    end
end

local RebuildSpellPage

local function SaveMyLook(name)
    local list = G().myLooks or {}
    G().myLooks = list
    name = strtrim(name or "")
    if name == "" then name = "My Look " .. (#list + 1) end
    local function save(existing)
        local entry = existing or { id = ("m%d%03d"):format(time and time() or 0, math.random(0, 999)), mine = true }
        entry.name = name
        entry.values = SnapshotLook()
        entry.swatch = Copy(P().color)
        entry.desc = T8("Saved") .. "  " .. (date and date("%Y-%m-%d") or "")
        if not existing then list[#list + 1] = entry end
        lastPreset = name
        CG:Print(T8("Saved") .. "  " .. name)
        RebuildSpellPage("p_mine")
    end
    for _, look in ipairs(list) do
        if look.name == name then
            Confirm(T8("Replace saved look?") .. "  " .. name, function() save(look) end)
            return
        end
    end
    save()
end

DeleteMyLook = function(pr)
    local list = G().myLooks or {}
    for i, look in ipairs(list) do
        if look.id == pr.id then table.remove(list, i) break end
    end
    if lastPreset == pr.name then lastPreset = nil end
    RebuildSpellPage("p_mine")
end

CUSTOM.myLooks = function(b, sp)
    b:Desc("Set up a look you like on the other pages, then give it a name here and save it. A saved look holds your glow, tail and Wacky Magic, the same parts a preset changes.", 12)
    local nameW = b:Input({ label = "Name", half = true,
        desc = "Leave it blank and it gets a name like My Look 1.",
        get = function() return "" end, set = function() end })
    b:Button({ label = "Save My Look", half = true, primary = true,
        desc = "Saves your look exactly as it is right now.",
        click = function()
            local box = nameW and ((rawget(nameW, "inner") or nameW).box)
            SaveMyLook(box and box:GetText() or "")
        end })
    b:NewRow()
    local list = G().myLooks or {}
    if #list == 0 then
        b:Desc("|cff7a1a0aNothing saved yet.|r Your saved looks show up here with Preview, Use It and Delete.", 12)
    else
        b:Header("My Looks")
        for _, look in ipairs(list) do
            look.mine = true
            b:Record("Button", { label = "Use my " .. look.name .. " look", desc = look.desc,
                click = function() PresetUse(look) end })
            b:Place(MakePresetRow(b.child, look, b.width))
        end
    end
end

CUSTOM.autoSwitch = function(b)
    local function off() return not AutoSwitchOn() end
    b:Toggle({ label = "Turn On Auto Switch", full = true,
        desc = "Switch looks on your own as you go in and out of instances. Set up each place below.",
        get = function() return AutoSwitchOn() end,
        set = function(v)
            AS().enabled = v and true or false
            if v then AutoSwitchEvaluate() else AutoSwitchGoHome() end
        end })
    b:Toggle({ label = "Tell Me When It Switches", full = true, disabled = off,
        desc = "Prints a short line in chat each time your look changes.",
        get = function() return AS().announce ~= false end,
        set = function(v) AS().announce = v and true or false end })
    b:Desc(function()
        local sit = CurrentSituation()
        return ("|cff7a1a0aRight now:|r %s, using the %s profile."):format(SITUATION_NAME[sit], CG.db:GetCurrentProfile())
    end, 12)
    b:Header("Which Look Where")
    b:Desc("Pick a preset or one of your saved looks, and CursorGlow makes a separate numbered profile for this character with your other settings copied over. Or pick a profile you've set up yourself. Don't Change keeps whatever you were using.", 11)
    for _, sit in ipairs(SITUATIONS) do
        b:Dropdown({ label = sit.name, full = true, disabled = off, desc = sit.desc,
            values = function() return (AutoSwitchValues()) end,
            order = function() local _, order = AutoSwitchValues() return order end,
            get = function() return AS()[sit.key] or "-" end,
            set = function(v) AutoSwitchSet(sit.key, v) end })
    end
end

CUSTOM.diagnostics = function(b)
    b:Header("Session Diagnostics")
    b:Toggle({ label = "Count updates", full = true,
        desc = "Track update rates for this session. Use /cgperf to print a report or /cgperf reset to restart counting.",
        get = function() return CG.perf ~= nil end,
        set = function(on) CG.engine.Diagnostics(on and "on" or "off") end })
    b:Button({ label = "Print Report", half = true,
        click = function() CG.engine.Diagnostics("") end })
    b:Button({ label = "Reset Counters", half = true,
        click = function() CG.engine.Diagnostics("reset") end })
end

local function FormatChange(v)
    if type(v) == "boolean" then return T8(v and "On" or "Off") end
    if type(v) == "table" then
        local parts = {}
        for i, x in ipairs(v) do parts[i] = ("%.6g"):format(x) end
        return table.concat(parts, ", ")
    end
    if type(v) == "number" then return ("%.6g"):format(v) end
    return tostring(v)
end

function CG:ReviewLook(text)
    local values, skipped = self:InspectLook(text)
    if not values then return nil, self:ImportMessage() end
    local changes, visual, labels = {}, {}, {}
    for _, e in ipairs(allEntries) do
        if e.spec.dbKey then labels[e.spec.dbKey] = Resolve(e.spec.label) end
    end
    for k, v in pairs(values) do
        local before, after = FormatChange(P()[k]), FormatChange(v)
        if before ~= after then
            local label = labels[k] or ""
            changes[#changes + 1] = (label ~= "" and label .. " [" .. k .. "]" or k) .. "  " .. before .. " -> " .. after
        end
        -- Try the decorative settings only. No hardware, events or game modes.
        if self.presets.isPresetKey(k) then visual[k] = v end
    end
    table.sort(changes)
    local summary = T8("Current profile") .. "  " .. self.db:GetCurrentProfile()
        .. "\n" .. T8("Changes") .. "  " .. #changes .. "     " .. T8("Skipped") .. "  " .. skipped
    return { profile = P(), text = text, visual = visual, count = #changes,
        report = summary .. "\n" .. table.concat(changes, "\n") }
end

CUSTOM.share = function(b)
    local input, output, report, review
    local function ready()
        return review and review.profile == P() and review.text == input:GetValue() and review.count > 0
    end
    local function invalidate()
        if TrialRunning and TrialRunning("import") then EndTrial() end
        review = nil
        if report then report:SetValue("") end
    end
    CG.ClearReview = invalidate
    b:Header("Import")
    input = b:TextArea({ label = "Paste a share string", height = 56 })
    input.box:SetScript("OnTextChanged", function()
        if review then invalidate(); Refresh() end
    end)
    b:Button({ label = "Review changes", primary = true, half = true, click = function()
        StopTour()
        EndTrial()
        local err
        review, err = CG:ReviewLook(input:GetValue())
        report:SetValue(review and review.report or err)
    end })
    b:Button({ label = function() return TrialRunning("import") and "Stop" or "Preview" end,
        half = true, disabled = function() return not ready() or not next(review.visual) end,
        click = function()
            if not ready() then return end
            StopTour()
            if TrialRunning("import") then EndTrial(); return end
            CG:PreviewImport(review.visual)
        end })
    report = b:TextArea({ label = "Changes", height = 112, readOnly = true })
    b:Desc("Preview shows the glow and trails for 10 seconds. Apply includes all listed changes.", 11)
    b:Button({ label = "Apply", half = true, primary = true, disabled = function() return not ready() end,
        click = function()
            if not ready() then return end
            local checked = review
            Confirm(T8("Apply changes?") .. "  " .. CG.db:GetCurrentProfile(), function()
                if checked ~= review or not ready() then return end
                EndTrial()
                local current = CG:ReviewLook(checked.text)
                if not current or current.report ~= checked.report then
                    invalidate()
                    report:SetValue(T8("Review changes"))
                elseif CG:ImportLook(checked.text) then
                    invalidate()
                    input:SetValue("")
                    CG:Print(CG:ImportMessage())
                else
                    report:SetValue(CG:ImportMessage())
                end
                Refresh()
            end)
        end })
    b:Button({ label = "Undo Import", half = true,
        disabled = function() return not CG:CanUndoImport() end,
        click = function()
            local profile = P()
            Confirm(T8("Undo the last import?") .. "  " .. CG.db:GetCurrentProfile() .. "\n" .. T8("Undo restores the imported fields, including later edits."), function()
                if P() == profile and CG:UndoImport() then
                    invalidate()
                    CG:Print(T8("Saved settings restored."))
                    Refresh()
                end
            end)
        end })
    b:Desc("Undo keeps five imports per profile until reload or logout.", 11)
    b:Header("Export")
    b:Button({ label = "Create share string", click = function()
        StopTour()
        EndTrial()
        output:SetValue(CG:ExportLook())
        output.box:SetFocus()
    end })
    output = b:TextArea({ label = "Ctrl+C", height = 64, readOnly = true })
end

function CG:MakeProfile(name, duplicate)
    name = strtrim(name or "")
    if name == "" or (strlenutf8 or string.len)(name) > 50 or name:find("[|%c]")
        or name == "Global" or name:match("^preset:") or name:match("^look:") or name == "-" then
        return false, T8("Invalid profile name")
    end
    if G().profileEnabled then return false, T8("Disable Global Profile first") end
    if ProfileExists(name) then return false, T8("Profile already exists") end
    StopTour()
    EndTrial()
    if duplicate then self.db.profiles[name] = Copy(P()) end
    self:SwitchProfile(false, name)
    return true
end

CUSTOM.profiles = function(b)
    local db = CG.db
    local main = MainTable()
    local function ProfileValues()
        local v = {}
        for _, name in ipairs(db:GetProfiles()) do v[name] = name end
        return v
    end
    local function OtherProfiles()
        local v, cur = {}, db:GetCurrentProfile()
        for _, name in ipairs(db:GetProfiles()) do
            if name ~= cur then v[name] = name end
        end
        return v
    end
    b:Desc(function() return T8("Current profile") .. "  " .. db:GetCurrentProfile() end, 13)
    b:AceNode(main, { "general", "globalProfileEnabled" }, { full = true })
    local function globalOn() return G().profileEnabled end
    b:Desc("Turn off Global Profile to select a personal profile.", 11)
    b:Dropdown({ label = "Switch Profile", values = ProfileValues, disabled = globalOn,
        get = function() return db:GetCurrentProfile() end,
        set = function(v) if not globalOn() then CG:SwitchProfile(false, v) end end })
    b:Header("New profile")
    local newName = ""
    local field = b:Input({ label = "New Profile Name", disabled = globalOn,
        get = function() return newName end,
        set = function(v) newName = strtrim(v or "") end })
    local function create(duplicate)
        local box = field.box
        local ok, msg = CG:MakeProfile(box:GetText(), duplicate)
        if ok then newName = ""; box:SetText(""); box:ClearFocus() else CG:Print(msg) end
    end
    b:Button({ label = "Create and Switch", half = true, disabled = globalOn, click = function() create(false) end })
    b:Button({ label = "Duplicate current", half = true, disabled = globalOn, click = function() create(true) end })
    b:Header("Copy, Delete or Reset")
    b:Dropdown({ label = "Copy Settings From", half = true, values = OtherProfiles,
        desc = "Copies every setting from another profile into this one.",
        get = function() return nil end,
        set = function(v)
            local target = P()
            Confirm(T8("Copy settings?") .. "  " .. v .. " -> " .. db:GetCurrentProfile(), function()
                if target ~= P() or not ProfileExists(v) then return end
                EndTrial()
                db:CopyProfile(v)
                Refresh()
            end)
        end })
    b:Dropdown({ label = "Delete a Profile", half = true, values = OtherProfiles,
        desc = "Removes a profile you don't use any more. This can't be undone.",
        get = function() return nil end,
        set = function(v)
            Confirm(T8("Permanently delete this profile?") .. "  " .. v, function()
                if not ProfileExists(v) or v == db:GetCurrentProfile() then return end
                db:DeleteProfile(v)
                local a = AS()
                for _, sit in ipairs(SITUATIONS) do
                    if a[sit.key] == v then a[sit.key] = nil end
                end
                if a.home == v then a.home = nil end
                for id, name in pairs(a.generated or {}) do
                    if name == v then a.generated[id] = nil end
                end
                Refresh()
            end)
        end })
    b:Button({ label = "Reset This Profile", click = function()
        local target = P()
        Confirm(T8("Reset this profile?") .. "  " .. db:GetCurrentProfile(), function()
            if P() == target then EndTrial(); db:ResetProfile(); Refresh() end
        end)
    end })
end

------------------------------------------------------------
-- Book drawing helpers
------------------------------------------------------------
-- Soft shadow along one edge of a page. Uses a real gradient where the game
-- supports it, and a few see-through strips where it doesn't.
local function EdgeShade(frame, side, widths, alphas)
    if CreateColor and #widths > 1 then
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetColorTexture(1, 1, 1, 1)
        local wdt = widths[1]
        local strong = 0
        for _, a in ipairs(alphas) do strong = strong + a end
        local dark, clear = CreateColor(0.25, 0.15, 0.05, math.min(0.45, strong)), CreateColor(0.25, 0.15, 0.05, 0)
        local ok
        if side == "LEFT" or side == "RIGHT" then
            t:SetPoint("TOP" .. side)
            t:SetPoint("BOTTOM" .. side)
            t:SetWidth(wdt)
            if side == "RIGHT" then
                ok = pcall(t.SetGradient, t, "HORIZONTAL", clear, dark)
            else
                ok = pcall(t.SetGradient, t, "HORIZONTAL", dark, clear)
            end
        else
            t:SetPoint(side .. "LEFT")
            t:SetPoint(side .. "RIGHT")
            t:SetHeight(wdt)
            ok = pcall(t.SetGradient, t, "VERTICAL", side == "BOTTOM" and dark or clear, side == "BOTTOM" and clear or dark)
        end
        if ok then return end
        t:Hide()
    end
    for i, wdt in ipairs(widths) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetColorTexture(0.25, 0.15, 0.05, alphas[i])
        if side == "LEFT" or side == "RIGHT" then
            t:SetPoint("TOP" .. side)
            t:SetPoint("BOTTOM" .. side)
            t:SetWidth(wdt)
        else
            t:SetPoint(side .. "LEFT")
            t:SetPoint(side .. "RIGHT")
            t:SetHeight(wdt)
        end
    end
end

local function GoldFrame(frame, inset)
    local f = CreateFrame("Frame", nil, frame)
    f:SetPoint("TOPLEFT", inset, -inset)
    f:SetPoint("BOTTOMRIGHT", -inset, inset)
    Border(f, T.gold)
    return f
end

-- Falls back to the question mark if an icon isn't in this version of the game
local iconOK = {}
local function SafeIcon(path)
    if iconOK[path] == nil then
        local ok = true
        if GetFileIDFromPath then
            local okCall, id = pcall(GetFileIDFromPath, path)
            ok = not okCall or id ~= nil
        end
        iconOK[path] = ok
    end
    return iconOK[path] and path or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function SpellIcon(parent, size)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(size, size)
    Fill(f, T.leatherD)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("TOPLEFT", 2, -2)
    f.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    Border(f, T.gold)
    function f:SetSpell(path, active)
        if self.lastPath == path and self.lastActive == active then return end
        self.lastPath, self.lastActive = path, active
        self.icon:SetTexture(SafeIcon(path))
        if self.icon.SetDesaturated then self.icon:SetDesaturated(active == false) end
        self.icon:SetAlpha(active == false and 0.75 or 1)
        SetBorderColor(self, active == false and T.border or T.gold)
    end
    return f
end

local function StatusText(sp)
    if sp.statusText then return T8(sp.statusText()), T.muted end
    local on = SpellActive(sp)
    if on == nil then return "", T.muted end
    if on then return T8("Active"), T.on end
    return T8("Not active"), T.muted
end

------------------------------------------------------------
-- Scroll area used by spell pages and search results
------------------------------------------------------------
local function MakeScroll(parent)
    local holder = CreateFrame("Frame", nil, parent)
    local scroll = CreateFrame("ScrollFrame", nil, holder)
    scroll:SetPoint("TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", -10, 0)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetWidth(CONTENT_W)
    child:SetHeight(1)
    scroll:SetScrollChild(child)
    holder.scroll, holder.child, holder.height = scroll, child, 1
    local track = holder:CreateTexture(nil, "ARTWORK")
    track:SetWidth(3)
    track:SetPoint("TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", 0, 0)
    track:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.25)
    local bar = holder:CreateTexture(nil, "OVERLAY")
    bar:SetWidth(3)
    bar:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 0.8)
    function holder:UpdateBar()
        local viewH = scroll:GetHeight()
        local maxScroll = math.max(0, self.height - viewH)
        if maxScroll <= 0 then bar:Hide() track:Hide() return end
        bar:Show() track:Show()
        local barH = math.max(24, viewH * viewH / self.height)
        local pos = scroll:GetVerticalScroll() / maxScroll
        bar:ClearAllPoints()
        bar:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, -(viewH - barH) * pos)
        bar:SetHeight(barH)
    end
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, holder.height - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 50)))
        holder:UpdateBar()
    end)
    scroll:SetScript("OnSizeChanged", function() holder:UpdateBar() end)
    return holder
end

------------------------------------------------------------
-- The right page for one spell
------------------------------------------------------------

local function BuildSpellPage(sp)
    local pg = CreateFrame("Frame", nil, win.rightPage)
    pg:SetPoint("TOPLEFT", INSET, -20)
    pg:SetPoint("BOTTOMRIGHT", -INSET + 10, 28)
    pg.spell = sp

    local icon = SpellIcon(pg, 54)
    icon:SetPoint("TOPLEFT", 0, 0)
    pg.icon = icon

    local name = pg:CreateFontString(nil, "OVERLAY")
    name:SetFont(TITLE_FONT, 26, "")
    name:SetTextColor(T.text[1], T.text[2], T.text[3])
    name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, -2)
    name:SetText(sp.name)

    local status = Text(pg, 12, T.muted)
    status:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 1, -4)
    pg.status = status

    local about = Text(pg, 13, T.text)
    about:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -12)
    about:SetWidth(CONTENT_W + 6)
    about:SetJustifyV("TOP")
    about:SetWordWrap(true)
    about:SetText(Resolve(sp.about) or "")
    local y = 54 + 12 + math.max(14, about:GetStringHeight()) + 12

    -- The on switch and Try It sit in one row under the description
    local headerB = NewBuilder(pg, 260, sp)
    local hasRow = false
    if sp.enable then
        local root = TableFor(sp.enable[1])
        local tw = headerB:AceNode(root, sp.enable[2], { nodesc = true, full = true })
        if tw then
            tw:ClearAllPoints()
            tw:SetPoint("TOPLEFT", pg, "TOPLEFT", 0, -y)
            pg.enableWidget = tw
            hasRow = true
        end
    end
    if sp.try then
        local btn = MakeButton(pg, {
            label = function()
                return (TrialRunning and TrialRunning(sp.try)) and "Stop" or "Try It"
            end,
            primary = true,
            tip = "Shows this effect in the scrying pool for a few seconds, even if it's off. Your settings are put back after.",
            click = function()
                StopTour()
                if TrialRunning(sp.try) then
                    EndTrial()
                elseif EFFECT_BY_ID[sp.try] then
                    StartTrial(EFFECT_BY_ID[sp.try])
                end
            end,
        }, 110)
        btn:SetPoint("TOPRIGHT", pg, "TOPRIGHT", -12, -y)
        btn:Refresh()
        pg.tryButton = btn
        hasRow = true
    end
    if hasRow then y = y + 34 end

    local rule = pg:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", 0, -y)
    rule:SetPoint("TOPRIGHT", -12, -y)
    rule:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.9)
    local gem = pg:CreateTexture(nil, "OVERLAY")
    gem:SetSize(7, 7)
    gem:SetPoint("CENTER", rule, "CENTER", 0, 0)
    gem:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
    y = y + 12

    local body = MakeScroll(pg)
    body:SetPoint("TOPLEFT", 0, -y)
    body:SetPoint("BOTTOMRIGHT", 0, 0)
    pg.body = body

    local b = NewBuilder(body.child, CONTENT_W, sp)
    if sp.custom and CUSTOM[sp.custom] then CUSTOM[sp.custom](b, sp) end
    local skipKey = sp.enable and sp.enable[2][#sp.enable[2]]
    for _, o in ipairs(sp.opts or {}) do
        local root = TableFor(o[1])
        if root then
            local node = root
            for _, k in ipairs(o[2]) do node = node and node.args and node.args[k] end
            if node and node.type == "group" then
                b:Ace(root, o[2], { noHeader = (#sp.opts == 1), skipKey = skipKey })
            elseif node then
                b:AceNode(root, o[2])
            end
        end
    end
    local hasOptions = #b.widgets > 0
    -- Reset just this page
    local resetKeys, seen = {}, {}
    local defaults = S().defaults.profile
    local function collect(list)
        for _, e in ipairs(list) do
            local k = e.spec.dbKey
            if k and defaults[k] ~= nil and not seen[k] then
                seen[k] = true
                resetKeys[#resetKeys + 1] = k
            end
        end
    end
    collect(headerB.entries)
    collect(b.entries)
    -- the shape grid isn't a searchable entry, but Reset still covers it
    for _, w in ipairs(b.widgets) do
        if w.isTextureGrid and not seen.texture then
            seen.texture = true
            resetKeys[#resetKeys + 1] = "texture"
        end
    end
    if not hasOptions then
        b:Desc("Nothing else to set for this one. Use the switch above to turn it on or off.", 12)
    end
    if #resetKeys > 0 then
        b:Header("Reset")
        b:Button({ label = T8("Reset") .. " " .. sp.name, half = true,
            confirm = T8("Reset these settings?") .. "  " .. sp.name,
            desc = "Puts every setting on this page back to its default. Nothing on any other page changes.",
            click = function()
                EndTrial()
                local p = P()
                for _, k in ipairs(resetKeys) do p[k] = Copy(defaults[k]) end
                CG:ApplySettings()
                NotifyModules()
                CG:Print(sp.name .. " is back to its defaults.")
            end })
    end
    body.height = b:Finish()
    body.child:SetHeight(body.height)

    for _, e in ipairs(headerB.entries) do e.spell = sp; allEntries[#allEntries + 1] = e end
    for _, e in ipairs(b.entries) do e.spell = sp; allEntries[#allEntries + 1] = e end
    pg.widgets = b.widgets

    function pg:RefreshAll()
        local text, color = StatusText(sp)
        self.status:SetText(text ~= "" and text or chapterOf[sp.key].title)
        self.status:SetTextColor(color[1], color[2], color[3])
        self.icon:SetSpell(sp.icon, SpellActive(sp))
        if self.enableWidget and self.enableWidget.Refresh then self.enableWidget:Refresh() end
        if self.tryButton then self.tryButton:Refresh() end
        for _, w in ipairs(self.widgets) do
            if w.Refresh then w:Refresh() end
        end
        self.body:UpdateBar()
    end
    pg:Hide()
    spellPages[sp.key] = pg
    return pg
end

------------------------------------------------------------
-- Search
-- Finds settings by name or description in the whole book. Results are live
-- settings grouped by spell, and each spell name opens its page.
------------------------------------------------------------
local searchPage, searchWidgets, searchHeads = nil, {}, {}
local ShowSpell

local function EntryText(e)
    local label = Resolve(e.spec.label) or ""
    local desc = Resolve(e.spec.desc) or ""
    local sp = e.spell
    local text = label .. " " .. desc .. " " .. (e.header or "") .. " " .. (sp and sp.name or "")
    return (strlower or string.lower)(text)
end

local function SearchHead(sp)
    local h = searchHeads[sp.key]
    if h then return h end
    h = CreateFrame("Button", nil, searchPage.body.child)
    h:SetSize(CONTENT_W, 28)
    local ic = SpellIcon(h, 22)
    ic:SetPoint("LEFT", 0, 0)
    ic:SetSpell(sp.icon, true)
    local fs = h:CreateFontString(nil, "OVERLAY")
    fs:SetFont(TITLE_FONT, 16, "")
    fs:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    fs:SetPoint("LEFT", ic, "RIGHT", 8, 0)
    fs:SetText(sp.name)
    local go = Text(h, 11, T.muted)
    go:SetPoint("RIGHT", 0, 0)
    go:SetText(T8("Open page >"))
    h:SetScript("OnClick", function()
        win.search:SetText("")
        ShowSpell(sp.key)
    end)
    h:SetScript("OnEnter", function() go:SetTextColor(T.accent[1], T.accent[2], T.accent[3]) end)
    h:SetScript("OnLeave", function() go:SetTextColor(T.muted[1], T.muted[2], T.muted[3]) end)
    searchHeads[sp.key] = h
    return h
end

local function RunSearch(query)
    query = (strlower or string.lower)(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #query < 2 then
        if searchPage:IsShown() then ShowSpell(currentSpell or "glow") end
        return
    end
    for _, w in pairs(searchWidgets) do w:Hide() end
    for _, w in pairs(searchHeads) do w:Hide() end
    local child = searchPage.body.child
    local y, shown, count = 0, {}, 0
    local function place(w)
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
        w:Show()
        y = y + w:GetHeight() + 8
        shown[#shown + 1] = w
    end
    for _, ch in ipairs(CHAPTERS) do
        for _, sp in ipairs(ch.spells) do
            local first = true
            for _, e in ipairs(allEntries) do
                if e.spell == sp and EntryText(e):find(query, 1, true) then
                    if first then
                        if y > 0 then y = y + 6 end
                        place(SearchHead(sp))
                        first = false
                    end
                    local w = searchWidgets[e]
                    if not w then
                        w = WithDesc(child, MAKERS[e.kind](child, e.spec, CONTENT_W), e.spec, CONTENT_W)
                        searchWidgets[e] = w
                    end
                    place(w)
                    count = count + 1
                end
            end
        end
    end
    if not searchPage.empty then searchPage.empty = MakeDesc(child, "", CONTENT_W, 13) end
    searchPage.empty:Hide()
    if count == 0 then
        searchPage.empty.text:SetText(T8("No matches") .. "  " .. query)
        place(searchPage.empty)
    end
    searchPage.body.height = y + 10
    child:SetHeight(searchPage.body.height)
    searchPage.title:SetText(T8("Search results") .. "  " .. count)
    function searchPage:RefreshAll()
        for _, w in ipairs(shown) do
            if w.Refresh then w:Refresh() end
        end
        self.body:UpdateBar()
    end
    for _, pg in pairs(spellPages) do pg:Hide() end
    searchPage:Show()
    searchPage.body.scroll:SetVerticalScroll(0)
    searchPage:RefreshAll()
end

local function BuildSearchPage()
    local pg = CreateFrame("Frame", nil, win.rightPage)
    pg:SetPoint("TOPLEFT", INSET, -20)
    pg:SetPoint("BOTTOMRIGHT", -INSET + 10, 16)
    pg.title = pg:CreateFontString(nil, "OVERLAY")
    pg.title:SetFont(TITLE_FONT, 24, "")
    pg.title:SetTextColor(T.text[1], T.text[2], T.text[3])
    pg.title:SetPoint("TOPLEFT", 0, 0)
    local sub = Text(pg, 12, T.muted)
    sub:SetPoint("TOPLEFT", pg.title, "BOTTOMLEFT", 0, -4)
    sub:SetText(T8("Change any setting right here, or open its page."))
    pg.body = MakeScroll(pg)
    pg.body:SetPoint("TOPLEFT", 0, -60)
    pg.body:SetPoint("BOTTOMRIGHT", 0, 0)
    pg.RefreshAll = function(self) self.body:UpdateBar() end
    pg:Hide()
    searchPage = pg
end

------------------------------------------------------------
-- Left page: chapter, spell slots, scrying pool
------------------------------------------------------------
local SLOT_COLS, SLOT_H, SLOT_GAP = 2, 46, 8
local MAX_SLOTS = 8

local function RefreshSlots()
    local ch = currentChapter and CHAPTERS[chapterIndex[currentChapter]]
    if not ch then return end
    for i, slot in ipairs(slotButtons) do
        local sp = ch.spells[i]
        if sp then
            local changed = slot.spell ~= sp
            slot.spell = sp
            local active = SpellActive(sp)
            slot.iconFrame:SetSpell(sp.icon, active)
            if changed then slot.name:SetText(sp.name) end
            local text, color = StatusText(sp)
            slot.status:SetText(text)
            slot.status:SetTextColor(color[1], color[2], color[3])
            if changed or slot.hasStatus ~= (text ~= "") then
                slot.hasStatus = text ~= ""
                slot.name:ClearAllPoints()
                if text == "" then
                    slot.name:SetPoint("LEFT", slot.iconFrame, "RIGHT", 9, 0)
                else
                    slot.name:SetPoint("TOPLEFT", slot.iconFrame, "TOPRIGHT", 9, -5)
                end
                slot.name:SetPoint("RIGHT", slot, "RIGHT", -4, 0)
            end
            local sel = sp.key == currentSpell and not (searchPage and searchPage:IsShown())
            if changed or slot.wasSelected ~= sel then
                slot.wasSelected = sel
                slot.sel:SetShown(sel)
                SetBorderColor(slot, sel and T.accent or { 0, 0, 0, 0 })
            end
            slot:Show()
        else
            slot.spell = nil
            slot:Hide()
        end
    end
end

local function ShowChapter(key)
    local ci = chapterIndex[key] or 1
    local ch = CHAPTERS[ci]
    currentChapter = ch.key
    -- Fewer spells sit in the middle of the space instead of leaving a gap
    local rows = math.ceil(#ch.spells / SLOT_COLS)
    win.slotGrid:ClearAllPoints()
    win.slotGrid:SetPoint("TOPLEFT", win.leftPage, "TOPLEFT", INSET, -100 - (4 - rows) * (SLOT_H + SLOT_GAP) / 2)
    win.chapterTitle:SetText(ch.title)
    win.chapterBlurb:SetText(ch.blurb)
    win.pageNum:SetText(T8("Chapter %d of %d"):format(ci, #CHAPTERS))
    win.prevButton:SetAlpha(ci > 1 and 1 or 0.35)
    win.nextButton:SetAlpha(ci < #CHAPTERS and 1 or 0.35)
    for k, tab in pairs(tabButtons) do
        local on = k == ch.key
        SetBorderColor(tab, on and T.gold or T.leatherD)
        tab:ClearAllPoints()
        tab:SetPoint("TOPLEFT", win, "TOPLEFT", BOOK_W - (on and 0 or 6), tab.y)
    end
    RefreshSlots()
end

ShowSpell = function(key)
    key = OLD_PAGES[key] or key
    local sp = spellByKey[key]
    if not sp then
        -- a chapter key opens that chapter's first spell
        local ci = chapterIndex[key]
        sp = ci and CHAPTERS[ci].spells[1] or CHAPTERS[1].spells[1]
    end
    currentSpell = sp.key
    if searchPage then searchPage:Hide() end
    for k, pg in pairs(spellPages) do pg:SetShown(k == sp.key) end
    local pg = spellPages[sp.key]
    if pg then
        pg.body.scroll:SetVerticalScroll(0)
        pg:RefreshAll()
    end
    ShowChapter(chapterOf[sp.key].key)
    CG.settingsPage = sp.key
end

local function TurnChapter(step)
    local ci = (chapterIndex[currentChapter] or 1) + step
    if ci < 1 or ci > #CHAPTERS then return end
    if win.search:GetText() ~= "" then win.search:SetText("") end
    ShowSpell(CHAPTERS[ci].spells[1].key)
end

RebuildSpellPage = function(key)
    local sp = spellByKey[key]
    local old = spellPages[key]
    if not sp or not old then return end
    old:Hide()
    old:SetParent(nil)
    for i = #allEntries, 1, -1 do
        if allEntries[i].spell == sp then table.remove(allEntries, i) end
    end
    spellPages[key] = nil
    BuildSpellPage(sp)
    if currentSpell == key and win:IsShown() and not (searchPage and searchPage:IsShown()) then
        ShowSpell(key)
    end
    RefreshSlots()
end

local function MakeSlot(parent, i, width)
    local s = CreateFrame("Button", nil, parent)
    s:SetSize(width, SLOT_H)
    local col, row = (i - 1) % SLOT_COLS, math.floor((i - 1) / SLOT_COLS)
    s:SetPoint("TOPLEFT", col * (width + 12), -row * (SLOT_H + SLOT_GAP))
    s.sel = s:CreateTexture(nil, "BACKGROUND")
    s.sel:SetAllPoints()
    s.sel:SetColorTexture(T.card[1], T.card[2], T.card[3], 1)
    s.sel:Hide()
    Border(s, { 0, 0, 0, 0 })
    local hi = s:CreateTexture(nil, "HIGHLIGHT")
    hi:SetAllPoints()
    hi:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 0.08)
    s.iconFrame = SpellIcon(s, 40)
    s.iconFrame:SetPoint("LEFT", 3, 0)
    s.name = s:CreateFontString(nil, "OVERLAY")
    s.name:SetFont(BODY_FONT, 13, "")
    s.name:SetTextColor(T.text[1], T.text[2], T.text[3])
    s.name:SetPoint("TOPLEFT", s.iconFrame, "TOPRIGHT", 9, -5)
    s.name:SetPoint("RIGHT", s, "RIGHT", -4, 0)
    s.name:SetJustifyH("LEFT")
    s.name:SetWordWrap(false)
    s.status = Text(s, 11, T.muted)
    s.status:SetPoint("TOPLEFT", s.name, "BOTTOMLEFT", 0, -4)
    s:SetScript("OnClick", function(self)
        if not self.spell then return end
        if win.search:GetText() ~= "" then win.search:SetText("") end
        ShowSpell(self.spell.key)
    end)
    s:SetScript("OnEnter", function(self)
        if not self.spell then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(self.spell.name, 1, 0.82, 0)
        GameTooltip:AddLine(Resolve(self.spell.about) or "", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    s:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return s
end

------------------------------------------------------------
-- Scrying pool
------------------------------------------------------------
local preview = { mode = "auto", t = 0, idleUntil = 0, shakeUntil = 0, x = 0, y = 0, active = false }
local trial = { def = nil, started = 0, ends = 0, saved = {}, profile = nil, extra = nil, step = 0 }
local tour = { on = false, index = 0 }
local holidayPick = 0
local MOUSEOVER_KINDS = { "hostile", "neutral", "friendly" }
local MOUSEOVER_NAMES = { hostile = "Enemy", neutral = "Neutral", friendly = "Friendly" }

local function StageRect()
    local st = win.stage
    local scale = st:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local l, b2, w, h = st:GetLeft(), st:GetBottom(), st:GetWidth(), st:GetHeight()
    if not l then return nil end
    return l * scale, b2 * scale, w * scale, h * scale
end

local function PreviewCursorFn()
    if not preview.active then return nil end
    return preview.x, preview.y
end

SetPreviewActive = function(on)
    preview.active = on and true or false
    CG.PreviewCursor = on and PreviewCursorFn or nil
end

function CG:PreviewImport(values)
    preview.mode = "auto"
    SetPreviewActive(true)
    StartTrial({ id = "import", label = T8("Preview"), time = 10, motion = "loop", set = Copy(values) })
end

local function Burst() S().TriggerExplosion() end

-- Every effect the addon has. set: settings switched on for the try (put back
-- afterwards). motion: how the ghost moves. tick(t, dt): runs every frame.
local EFFECTS = {
    -- Glow, tail and clicks
    { id = "burst", label = "Click Burst", page = "Trails & Clicks", time = 5, motion = "still",
      set = { enableExplosion = true },
      tick = function(t) if t >= trial.step then trial.step = trial.step + 1.1; Burst() end end },
    { id = "ripple", label = "Ripples", page = "Trails & Clicks", time = 5, motion = "still",
      set = { rippleEnabled = true, rippleButtons = "both" },
      tick = function(t)
          if t >= trial.step then
              trial.step = trial.step + 0.7
              trial.flip = not trial.flip
              S().TriggerRipple(trial.flip and "LeftButton" or "RightButton")
          end
      end },
    { id = "tail", label = "Tail", page = "Trails & Clicks", time = 6, motion = "loop", set = { enableTail = true } },
    { id = "pulse", label = "Pulse", page = "Glow", time = 5, motion = "still", set = { pulseEnabled = true } },
    { id = "spin", label = "Spin", page = "Glow", time = 5, motion = "loop", set = { rotationEnabled = true } },
    { id = "bounce", label = "Bounce", page = "Glow", time = 6, motion = "dart", set = { bounceEnabled = true } },
    { id = "elastic", label = "Elastic", page = "Glow", time = 6, motion = "dart", set = { elasticEnabled = true } },
    { id = "cycle", label = "Color Cycle", page = "Glow", time = 6, motion = "loop", set = { colorCycleEnabled = true } },
    { id = "outline", label = "Outline", page = "Find My Cursor", time = 5, motion = "loop", set = { outlineEnabled = true } },
    { id = "sparkle", label = "Sparkles", page = "Trails & Clicks", time = 5, motion = "still", set = { stationarySparkleEnabled = true } },
    { id = "zzz", label = "ZZZ Idle", page = "Find My Cursor", time = 5, motion = "idle", set = { idleIndicatorEnabled = true } },
    { id = "shake", label = "Shake to Find", page = "Find My Cursor", time = 5, motion = "shake",
      set = { shakeEnabled = true, shakeSensitivity = "high" } },
    -- Wacky Effects
    { id = "wisp", label = "Wisp Pet", page = "Wacky Effects", time = 7, motion = "loop", set = { wispEnabled = true } },
    { id = "sat", label = "Satellites", page = "Wacky Effects", time = 6, motion = "loop", set = { satEnabled = true } },
    { id = "ghost", label = "Echo Ghosts", page = "Wacky Effects", time = 6, motion = "loop", set = { ghostEnabled = true } },
    { id = "mirror", label = "Mirror Mode", page = "Wacky Effects", time = 6, motion = "loop", set = { mirrorEnabled = true },
      hint = "Copies land across your screen" },
    { id = "bolt", label = "Lightning", page = "Wacky Effects", time = 5, motion = "zip",
      set = { boltEnabled = true, boltThreshold = 450 } },
    { id = "comet", label = "Comet", page = "Wacky Effects", time = 5, motion = "zip", set = { cometEnabled = true } },
    { id = "hole", label = "Black Hole", page = "Wacky Effects", time = 7, motion = "idle", set = { holeEnabled = true } },
    { id = "doodle", label = "Doodles", page = "Wacky Effects", time = 9, motion = "idle", set = { doodleEnabled = true } },
    -- Celebrations
    { id = "fw", label = "Fireworks", page = "Celebrations", time = 4, motion = "still", set = { fwEnabled = true },
      start = function() if CG.CelebrateFireworks then CG:CelebrateFireworks() end end },
    { id = "loot", label = "Epic Loot", page = "Celebrations", time = 4, motion = "still", set = { lootEnabled = true },
      start = function() if CG.CelebrateLoot then CG:CelebrateLoot(4) end end },
    { id = "rc", label = "Ready Check", page = "Celebrations", time = 5, motion = "still", set = { rcEnabled = true },
      start = function() if CG.StartReadyCheckPulse then CG:StartReadyCheckPulse(5) end end,
      stop = function() if CG.StopReadyCheckPulse then CG:StopReadyCheckPulse() end end },
    { id = "dance", label = "Dance Party", page = "Celebrations", time = 6, motion = "loop", set = { danceEnabled = true },
      start = function() if CG.StartDanceParty then CG:StartDanceParty() end end,
      stop = function() if CG.StopDanceParty then CG:StopDanceParty() end end },
    { id = "drunk", label = "Drunk", page = "Celebrations", time = 7, motion = "loop", set = { drunkEnabled = true },
      start = function() trial.extra = CG.GetDrunkLevel and CG:GetDrunkLevel() or 0 end,
      tick = function(t)
          local level = math.min(3, math.floor(t / 2) + 1)
          if CG.SetDrunkLevel then CG:SetDrunkLevel(level) end
          trial.note = ({ "Tipsy", "Drunk", "Smashed" })[level]
      end,
      stop = function() if CG.SetDrunkLevel then CG:SetDrunkLevel(trial.extra or 0) end end },
    -- Themes
    { id = "holiday", label = "Holiday", page = "Themes", time = 6, motion = "loop",
      build = function()
          local info = CG.holidayInfo
          if not info then return {} end
          holidayPick = holidayPick % #info.order + 1
          local key = info.order[holidayPick]
          trial.note = info.list[key] and info.list[key].name
          return { holidayMode = key, holidayAmbient = true, holidayColor = true, holidayTexture = true }
      end,
      tip = "Each press shows the next holiday." },
    { id = "class", label = "Class Theme", page = "Themes", time = 6, motion = "loop",
      set = { classEnabled = true, classAmbient = true, classColor = true, classTexture = true },
      hint = "Your class and spec" },
    { id = "tint", label = "Mouseover", page = "Themes", time = 6, motion = "loop",
      set = { mouseoverEnabled = true, mouseoverHostileOn = true, mouseoverNeutralOn = true, mouseoverFriendlyOn = true },
      tick = function(t)
          local kind = MOUSEOVER_KINDS[math.floor(t / 2) % 3 + 1]
          if CG.previewMouseover ~= kind then CG.engine.Wake() end
          CG.previewMouseover = kind
          trial.note = "Over: " .. MOUSEOVER_NAMES[kind]
      end,
      stop = function() CG.previewMouseover = nil end },
    -- Games and the pointer
    { id = "ink", label = "Ink Mode", page = "Games", time = 6, motion = "loop", set = { inkEnabled = true },
      start = function() CG.previewInk = true end,
      stop = function() CG.previewInk = nil end },
    { id = "cursor", label = "Custom Cursor", page = "Custom Cursor", time = 7, motion = "loop", set = { cursorEnabled = true },
      hint = "Move your mouse to see it" },
}
CG.previewEffects = EFFECTS
for _, def in ipairs(EFFECTS) do EFFECT_BY_ID[def.id] = def end

TrialRunning = function(id)
    return trial.def ~= nil and trial.def.id == id
end

-- Presets preview through the same system as Try It: the whole look goes on
-- for a while and your own settings come back after.
local presetDefs = {}
local function PresetDef(pr)
    local def = presetDefs[pr.id]
    if def then return def end
    def = {
        id = "preset:" .. pr.id, label = pr.name, time = 10, motion = "auto",
        hint = "Use It to keep it",
        build = function()
            if pr.mine then return LookFromValues(pr.values) end
            local look = CG.presets.look(pr.id)
            return look or {}
        end,
        tick = function(t)
            -- a click now and then, so click bursts and ripples show too
            if t >= trial.step then
                trial.step = trial.step + 2.5
                S().TriggerExplosion()
                S().TriggerRipple("LeftButton")
            end
        end,
    }
    presetDefs[pr.id] = def
    return def
end

PresetPreviewing = function(pr)
    return TrialRunning("preset:" .. pr.id)
end

PresetPreview = function(pr)
    StopTour()
    if PresetPreviewing(pr) then
        EndTrial()
    else
        if preview.mode ~= "auto" then
            preview.mode = "auto"
            SetPreviewActive(true)
        end
        StartTrial(PresetDef(pr))
    end
end

PresetUse = function(pr)
    StopTour()
    EndTrial()
    local p = P()
    if not presetUndo then
        presetUndo = {}
        for k in pairs(S().defaults.profile) do
            if CG.presets.isPresetKey(k) then presetUndo[k] = Copy(p[k]) end
        end
    end
    if pr.mine then
        for k, v in pairs(LookFromValues(pr.values)) do p[k] = Copy(v) end
        CG:ApplySettings()
        NotifyModules()
        CG:Print(T8("In use") .. "  " .. pr.name)
    else
        CG.presets.apply(pr.id)
    end
    lastPreset = pr.name
end

local function SnapshotProfile() return CG.db.profile end

-- Put back every setting the try switched on. A setting you changed yourself
-- during the try is left the way you set it.
EndTrial = function()
    local def = trial.def
    if not def then return end
    trial.def = nil
    if def.stop then pcall(def.stop) end
    local prof = trial.profile or SnapshotProfile()
    local changed = false
    for k, rec in pairs(trial.saved) do
        if prof[k] == rec.new then
            prof[k] = rec.old
            changed = true
        end
    end
    wipe(trial.saved)
    trial.profile, trial.note, trial.extra = nil, nil, nil
    if changed then CG:ApplySettings() end
    if win and win.OnTrialChanged then win.OnTrialChanged() end
end
CG.EndPreviewTrial = EndTrial

StartTrial = function(def, seconds)
    EndTrial()
    local p = P()
    trial.profile = p
    trial.step, trial.flip, trial.note = 0, false, nil
    local set = def.build and def.build() or def.set or {}
    local changed = false
    for k, v in pairs(set) do
        if p[k] ~= v then
            trial.saved[k] = { old = p[k], new = v }
            p[k] = v
            changed = true
        end
    end
    trial.def = def
    trial.started = GetTime()
    trial.ends = trial.started + (seconds or def.time or 6)
    if changed then CG:ApplySettings() end

    preview.t = 0
    preview.idleUntil, preview.shakeUntil = 0, 0
    if def.motion == "idle" then
        preview.idleUntil = trial.ends
        CG.previewSkipIdle = true
    elseif def.motion == "still" then
        preview.idleUntil = trial.ends
    elseif def.motion == "shake" then
        preview.shakeUntil = trial.started + 1.2
        trial.reshake = trial.started + 2.6
    end
    if def.start then pcall(def.start) end
    CG.engine.Wake()
    if win and win.OnTrialChanged then win.OnTrialChanged() end
end

StopTour = function()
    tour.on = false
    tour.index = 0
    if win and win.tourButton then win.tourButton:Refresh() end
end

local function NextTourStep()
    tour.index = tour.index + 1
    local def = EFFECTS[tour.index]
    if not def then
        StopTour()
        return
    end
    StartTrial(def, math.min(def.time or 5, def.motion == "idle" and 6 or 4.5))
    if win and win.tourButton then win.tourButton:Refresh() end
end

local function TickTrial(dt)
    local def = trial.def
    if not def then return end
    local now = GetTime()
    if now >= trial.ends then
        EndTrial()
        if tour.on then NextTourStep() end
        return
    end
    if def.motion == "shake" and trial.reshake and now >= trial.reshake then
        preview.shakeUntil = now + 1.2
        trial.reshake = nil
    end
    if def.tick then
        pcall(def.tick, now - trial.started, dt)
    end
end

local function StepPreview(dt)
    local l, b2, w, h = StageRect()
    if not l then return end
    local now = GetTime()
    local cx, cy = l + w / 2, b2 + h / 2
    if now < preview.shakeUntil then
        -- fast side to side, the way a player shakes to find the cursor
        local k = (preview.shakeUntil - now)
        preview.x = cx + math.sin(now * 38) * w * 0.3
        preview.y = cy + math.sin(k * 3) * 6
        return
    end
    if now < preview.idleUntil then
        local def = trial.def
        if def and (def.motion == "still" or def.motion == "idle") then
            preview.x, preview.y = cx, cy
        end
        return
    end
    local motion = trial.def and trial.def.motion or "auto"
    preview.t = preview.t + dt
    if motion == "zip" then
        -- fast laps around the stage, quick enough for Lightning and Comet
        local t = preview.t * 7
        preview.x = cx + math.sin(t) * w * 0.38
        preview.y = cy + math.sin(t * 2) * h * 0.3
        return
    elseif motion == "dart" then
        -- jump to a spot, stop, jump again: shows springs and bounces settling
        local slot = math.floor(preview.t / 0.9)
        local into = (preview.t % 0.9) / 0.15
        local function spot(n)
            return cx + math.sin(n * 2.4) * w * 0.32, cy + math.cos(n * 1.7) * h * 0.28
        end
        local x1, y1 = spot(slot)
        local x2, y2 = spot(slot + 1)
        local k = math.min(into, 1)
        preview.x, preview.y = x1 + (x2 - x1) * k, y1 + (y2 - y1) * k
        return
    end
    if motion == "auto" then
        -- 6 seconds of looping, then 2 seconds of rest so pulse and idle effects show
        local cycle = preview.t % 8
        if cycle > 6 then return end
    end
    local t = preview.t * 0.9
    preview.x = cx + math.sin(t * 1.3) * w * 0.34
    preview.y = cy + math.sin(t * 2.1 + 0.6) * h * 0.32
end


-- Never let a try end up saved: put everything back before the game writes settings
local logoutGuard = CreateFrame("Frame")
logoutGuard:RegisterEvent("PLAYER_LOGOUT")
logoutGuard:SetScript("OnEvent", function()
    tour.on = false
    EndTrial()
end)



local function UpdateStageHint()
    if not win or not win.stageHint then return end
    local now = GetTime()
    local def = trial.def
    if def then
        local left = math.max(0, math.ceil(trial.ends - now))
        local text = T8(def.label)
        if trial.note then text = text .. ": " .. trial.note end
        if def.hint then text = text .. ". " .. def.hint end
        win.stageHint:SetText(("%s  (%ds)"):format(text, left))
    elseif preview.mode == "mouse" then
        win.stageHint:SetText(T8("Your glow is back on your mouse"))
    else
        win.stageHint:SetText(T8("Your glow, live. Changes show right away."))
    end
end

local function BuildScryingPool(left, top)
    local label = left:CreateFontString(nil, "OVERLAY")
    label:SetFont(TITLE_FONT, 16, "")
    label:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    label:SetPoint("TOPLEFT", INSET, top)
    label:SetText(T8("Scrying Pool"))
    local sub = Text(left, 11, T.muted)
    sub:SetPoint("LEFT", label, "RIGHT", 10, -1)
    sub:SetText(T8("A ghost cursor wears your glow here"))

    local stage = CreateFrame("Frame", nil, left)
    stage:SetPoint("TOPLEFT", INSET, top - 24)
    stage:SetPoint("TOPRIGHT", -INSET, top - 24)
    stage:SetHeight(176)
    Fill(stage, T.stage)
    Border(stage, T.gold)
    GoldFrame(stage, 3):SetAlpha(0.35)
    win.stage = stage
    local hint = Text(stage, 11, { 0.85, 0.75, 0.55, 1 })
    hint:SetPoint("BOTTOMLEFT", 8, 7)
    hint:SetPoint("BOTTOMRIGHT", -8, 7)
    hint:SetJustifyH("CENTER")
    hint:SetWordWrap(false)
    win.stageHint = hint

    local rowY = top - 24 - 176 - 10
    local modes = MakeCards(left, {
        items = { { key = "auto", label = "Ghost Path" }, { key = "mouse", label = "My Mouse" } },
        cols = 2, cardHeight = 26,
        pick = function(key)
            preview.mode = key
            SetPreviewActive(key == "auto" and win:IsShown())
        end,
        selected = function() return preview.mode end,
    }, 210)
    modes:SetPoint("TOPLEFT", INSET, rowY)
    for _, c in ipairs(modes.cards) do
        c.text:SetFont(BODY_FONT, 12, "")
    end
    modes.cards[1]:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Ghost Path", 1, 0.82, 0)
        GameTooltip:AddLine("A ghost cursor moves around the pool wearing your glow, so you can watch it while you change settings.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    modes.cards[2]:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("My Mouse", 1, 0.82, 0)
        GameTooltip:AddLine("Puts your glow back on your real mouse, so you can try it yourself anywhere on screen.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    win.modeCards = modes

    local tourBtn = MakeButton(left, {
        label = function()
            if tour.on then return ("Stop  (%d of %d)"):format(tour.index, #EFFECTS) end
            return "Play Every Effect"
        end,
        tip = "Shows every effect in the book in the scrying pool, a few seconds each, even the ones you have off. Your settings are put back after each one.",
        primary = true,
        click = function()
            if tour.on then
                StopTour()
                EndTrial()
            else
                tour.on = true
                tour.index = 0
                NextTourStep()
            end
        end,
    }, PAGE_W - INSET * 2 - 210 - 12)
    tourBtn:SetPoint("TOPRIGHT", -INSET, rowY)
    tourBtn:Refresh()
    win.tourButton = tourBtn
end

------------------------------------------------------------
-- The book itself
------------------------------------------------------------
local function PageButton(parent, text, fn)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(28, 24)
    local fs = b:CreateFontString(nil, "OVERLAY")
    fs:SetFont(TITLE_FONT, 20, "")
    fs:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    fs:SetPoint("CENTER")
    fs:SetText(text)
    b:SetScript("OnClick", fn)
    b:SetScript("OnEnter", function() fs:SetTextColor(T.text[1], T.text[2], T.text[3]) end)
    b:SetScript("OnLeave", function() fs:SetTextColor(T.accent[1], T.accent[2], T.accent[3]) end)
    return b
end

local function BuildWindow()
    win = CreateFrame("Frame", "CursorGlowSettingsWindow", UIParent)
    win:SetSize(BOOK_W, BOOK_H)
    win:SetScale(G().settingsScale or 1)
    CG.settingsWindow = win
    win:SetFrameStrata("HIGH")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        G().settingsPos = { point, relPoint, x, y }
    end)
    local pos = G().settingsPos
    if pos then
        win:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        win:SetPoint("CENTER", -20, 0)
    end
    tinsert(UISpecialFrames, "CursorGlowSettingsWindow")

    -- Leather cover with a gold tooled line
    Fill(win, T.leather)
    Border(win, T.leatherD)
    GoldFrame(win, 6):SetAlpha(0.7)

    -- Title band
    titleFS = win:CreateFontString(nil, "OVERLAY")
    titleFS:SetFont(TITLE_FONT, 24, "")
    titleFS:SetTextColor(T.gold[1], T.gold[2], T.gold[3])
    titleFS:SetPoint("TOPLEFT", COVER + 8, -12)
    titleFS:SetText(TitleText())
    local subtitle = win:CreateFontString(nil, "OVERLAY")
    subtitle:SetFont(TITLE_FONT, 15, "")
    subtitle:SetTextColor(0.75, 0.6, 0.38)
    subtitle:SetPoint("LEFT", titleFS, "RIGHT", 10, -2)
    subtitle:SetText(T8("Spellbook"))
    win.note = win:CreateFontString(nil, "OVERLAY")
    win.note:SetFont(BODY_FONT, 12, "")
    win.note:SetTextColor(0.95, 0.85, 0.6)
    win.note:SetPoint("LEFT", subtitle, "RIGHT", 16, 0)
    local version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("CursorGlow", "Version"))
        or (GetAddOnMetadata and GetAddOnMetadata("CursorGlow", "Version")) or ""
    win.version = version

    local close = CreateFrame("Button", nil, win)
    close:SetSize(26, 26)
    close:SetPoint("TOPRIGHT", -12, -10)
    local cx = close:CreateFontString(nil, "OVERLAY")
    cx:SetFont(TITLE_FONT, 20, "")
    cx:SetTextColor(T.gold[1], T.gold[2], T.gold[3])
    cx:SetPoint("CENTER")
    cx:SetText("X")
    close:SetScript("OnEnter", function() cx:SetTextColor(1, 0.9, 0.6) end)
    close:SetScript("OnLeave", function() cx:SetTextColor(T.gold[1], T.gold[2], T.gold[3]) end)
    close:SetScript("OnClick", function() win:Hide() end)

    -- Search
    local search = CreateFrame("EditBox", nil, win)
    search:SetSize(230, 22)
    search:SetPoint("RIGHT", close, "LEFT", -14, 0)
    search:SetAutoFocus(false)
    search:SetFont(BODY_FONT, 12, "")
    search:SetTextColor(T.text[1], T.text[2], T.text[3])
    search:SetTextInsets(8, 8, 0, 0)
    Fill(search, T.sidebar)
    Border(search, T.gold)
    local placeholder = Text(search, 12, T.muted)
    placeholder:SetPoint("LEFT", 8, 0)
    placeholder:SetText(T8("Search the book"))
    search:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
    end)
    search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    search:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        placeholder:SetShown(text == "")
        RunSearch(text)
        RefreshSlots()
    end)
    win.search = search

    -- Pages
    local left = CreateFrame("Frame", nil, win)
    left:SetPoint("TOPLEFT", COVER, -TOPBAND)
    left:SetSize(PAGE_W, PAGE_H)
    Fill(left, T.bg)
    EdgeShade(left, "RIGHT", { 46, 24, 10 }, { 0.05, 0.07, 0.10 })
    EdgeShade(left, "LEFT", { 4 }, { 0.12 })
    EdgeShade(left, "TOP", { 3 }, { 0.10 })
    EdgeShade(left, "BOTTOM", { 3 }, { 0.12 })
    win.leftPage = left

    local right = CreateFrame("Frame", nil, win)
    right:SetPoint("TOPLEFT", COVER + PAGE_W, -TOPBAND)
    right:SetSize(PAGE_W, PAGE_H)
    Fill(right, T.bg)
    EdgeShade(right, "LEFT", { 46, 24, 10 }, { 0.05, 0.07, 0.10 })
    EdgeShade(right, "RIGHT", { 4 }, { 0.12 })
    EdgeShade(right, "TOP", { 3 }, { 0.10 })
    EdgeShade(right, "BOTTOM", { 3 }, { 0.12 })
    win.rightPage = right

    local spine = win:CreateTexture(nil, "OVERLAY")
    spine:SetWidth(2)
    spine:SetPoint("TOP", win, "TOPLEFT", COVER + PAGE_W, -TOPBAND)
    spine:SetPoint("BOTTOM", win, "BOTTOMLEFT", COVER + PAGE_W, COVER)
    spine:SetColorTexture(0.3, 0.18, 0.08, 0.6)

    -- Left page: chapter heading
    win.chapterTitle = left:CreateFontString(nil, "OVERLAY")
    win.chapterTitle:SetFont(TITLE_FONT, 28, "")
    win.chapterTitle:SetTextColor(T.text[1], T.text[2], T.text[3])
    win.chapterTitle:SetPoint("TOP", 0, -18)
    win.chapterBlurb = Text(left, 12, T.muted)
    win.chapterBlurb:SetPoint("TOP", win.chapterTitle, "BOTTOM", 0, -6)
    win.chapterBlurb:SetWidth(PAGE_W - INSET * 2 - 20)
    win.chapterBlurb:SetJustifyH("CENTER")
    win.chapterBlurb:SetWordWrap(true)
    local rule = left:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", INSET + 40, -86)
    rule:SetPoint("TOPRIGHT", -INSET - 40, -86)
    rule:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.9)
    local gem = left:CreateTexture(nil, "OVERLAY")
    gem:SetSize(7, 7)
    gem:SetPoint("CENTER", rule, "CENTER")
    gem:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)

    -- Spell slots
    local grid = CreateFrame("Frame", nil, left)
    grid:SetPoint("TOPLEFT", INSET, -100)
    win.slotGrid = grid
    grid:SetSize(PAGE_W - INSET * 2, 4 * (SLOT_H + SLOT_GAP))
    local slotW = math.floor((PAGE_W - INSET * 2 - 12) / 2)
    for i = 1, MAX_SLOTS do slotButtons[i] = MakeSlot(grid, i, slotW) end

    BuildScryingPool(left, -326)

    -- Page turning
    win.pageNum = Text(left, 12, T.muted)
    win.pageNum:SetPoint("BOTTOM", 0, 16)
    win.pageNum:SetJustifyH("CENTER")
    win.prevButton = PageButton(left, "<", function() TurnChapter(-1) end)
    win.prevButton:SetPoint("RIGHT", win.pageNum, "LEFT", -10, 1)
    win.nextButton = PageButton(left, ">", function() TurnChapter(1) end)
    win.nextButton:SetPoint("LEFT", win.pageNum, "RIGHT", 10, 1)
    local credit = Text(right, 10, T.muted)
    credit:SetPoint("BOTTOMRIGHT", -INSET, 10)
    credit:SetAlpha(0.75)
    credit:SetText("by Sharpedge_Gaming" .. (version ~= "" and ("   v" .. version) or ""))

    -- Chapter tabs down the outside edge, like the game's spellbook
    for i, ch in ipairs(CHAPTERS) do
        local tab = CreateFrame("Button", nil, win)
        tab:SetSize(42, 42)
        tab.y = -TOPBAND - 6 - (i - 1) * 48
        tab:SetPoint("TOPLEFT", win, "TOPLEFT", BOOK_W - 6, tab.y)
        tab:SetFrameLevel(math.max(0, win:GetFrameLevel() - 1))
        Fill(tab, T.leather)
        local ic = tab:CreateTexture(nil, "ARTWORK")
        ic:SetPoint("TOPLEFT", 6, -5)
        ic:SetPoint("BOTTOMRIGHT", -5, 5)
        ic:SetTexture(SafeIcon(ch.icon))
        ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        Border(tab, T.leatherD)
        local hi = tab:CreateTexture(nil, "HIGHLIGHT")
        hi:SetAllPoints(ic)
        hi:SetColorTexture(1, 0.9, 0.6, 0.15)
        tab:SetScript("OnClick", function()
            if search:GetText() ~= "" then search:SetText("") end
            ShowSpell(ch.spells[1].key)
        end)
        Tooltip(tab, ch.title, ch.blurb)
        tabButtons[ch.key] = tab
    end

    -- Right page: every spell, built once
    for _, ch in ipairs(CHAPTERS) do
        for _, sp in ipairs(ch.spells) do BuildSpellPage(sp) end
    end
    BuildSearchPage()

    win.OnTrialChanged = function()
        local pg = currentSpell and spellPages[currentSpell]
        if pg and pg:IsShown() then pg:RefreshAll() end
    end

    win:SetScript("OnShow", function()
        CG.previewForce = true
        S().UpdateAddonVisibility()
        SetPreviewActive(preview.mode == "auto")
        ShowSpell(currentSpell or CG.settingsPage or "glow")
        if win.modeCards then win.modeCards:Refresh() end
    end)
    win:SetScript("OnHide", function()
        StopTour()
        EndTrial()
        SetPreviewActive(false)
        CG.previewForce = nil
        S().UpdateAddonVisibility()
        Menu.Close()
        if CG.ResetSetup then CG.ResetSetup() end
        win.note:SetText("")
    end)

    -- Edits refresh directly. Coalesce slider and module notifications and
    -- keep a slow fallback for values changed outside the book.
    local since, hintTime = 0, 0
    CG.engine.OnRefresh(function()
        if win:IsShown() then win.needsRefresh = true end
    end)
    win:SetScript("OnUpdate", function(_, elapsed)
        TickTrial(elapsed)
        if preview.active then StepPreview(elapsed) end
        since, hintTime = since + elapsed, hintTime + elapsed
        if hintTime >= 0.5 then
            hintTime = 0
            UpdateStageHint()
        end
        if since < 3 and not (win.needsRefresh and since >= 0.1) then return end
        since = 0
        CG:RefreshSettings()
        if win.modeCards then win.modeCards:Refresh() end
        if win.tourButton then win.tourButton:Refresh() end
    end)

    currentSpell = OLD_PAGES[CG.settingsPage or ""] or CG.settingsPage
    if not spellByKey[currentSpell or ""] then currentSpell = "glow" end
    ShowSpell(currentSpell)
    win:Hide()
end

function CG:RefreshSettings()
    if not win or not win:IsShown() then return end
    win.needsRefresh = nil
    if CG.perf then CG.perf.refresh = CG.perf.refresh + 1 end
    if searchPage:IsShown() then
        searchPage:RefreshAll()
    elseif currentSpell and spellPages[currentSpell] then
        spellPages[currentSpell]:RefreshAll()
    end
    RefreshSlots()
end

------------------------------------------------------------
-- What's New
-- Shows once per update, on the first login after it, and waits until
-- you are out of combat and out of battlegrounds and arenas.
------------------------------------------------------------
local WHATS_NEW_ID = "9.0.0-Alpha3"
local WHATS_NEW = {
    { title = "Ring pointers", body = "Replace the glove with any of ten rings. Click at the center.", page = "pointer" },
    { title = "Clickable gallery", body = "Select a gauntlet, elemental pointer or ring from its picture.", page = "pointer" },
    { title = "Ring effects", body = "Tune light, motion, sparks, trails and click waves.", page = "collections" },
    { title = "Effects budget", body = "Switch between Economy, Balanced and Ultra.", page = "collections" },
    { title = "Legacy", body = "Choose a classic shape to restore the original glow and tail.", page = "glow" },
}

local whatsNew
local function BuildWhatsNew()
    local W, H = 560, 520
    local f = CreateFrame("Frame", "CursorGlowWhatsNew", UIParent)
    f:SetSize(W, H)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScale(G().settingsScale or 1)
    Fill(f, T.leather)
    Border(f, T.leatherD)
    GoldFrame(f, 6):SetAlpha(0.7)
    local paper = CreateFrame("Frame", nil, f)
    paper:SetPoint("TOPLEFT", 14, -58)
    paper:SetPoint("BOTTOMRIGHT", -14, 14)
    Fill(paper, T.bg)
    EdgeShade(paper, "TOP", { 3 }, { 0.12 })
    tinsert(UISpecialFrames, "CursorGlowWhatsNew")

    whatsNewTitleFS = f:CreateFontString(nil, "OVERLAY")
    whatsNewTitleFS:SetFont(TITLE_FONT, 22, "")
    whatsNewTitleFS:SetTextColor(T.gold[1], T.gold[2], T.gold[3])
    whatsNewTitleFS:SetPoint("TOPLEFT", 22, -14)
    whatsNewTitleFS:SetText(TitleText("What's New in "))
    local version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("CursorGlow", "Version"))
        or (GetAddOnMetadata and GetAddOnMetadata("CursorGlow", "Version")) or WHATS_NEW_ID
    local sub = Text(f, 11, { 0.85, 0.72, 0.5, 1 })
    sub:SetPoint("TOPLEFT", whatsNewTitleFS, "BOTTOMLEFT", 0, -2)
    sub:SetText("CursorGlow  " .. version .. "     /cgnew")

    local close = CreateFrame("Button", nil, f)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -8, -8)
    local cx = close:CreateFontString(nil, "OVERLAY")
    cx:SetFont(TITLE_FONT, 18, "")
    cx:SetTextColor(T.gold[1], T.gold[2], T.gold[3])
    cx:SetPoint("CENTER")
    cx:SetText("X")
    close:SetScript("OnClick", function() f:Hide() end)

    local scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", 28, -72)
    scroll:SetPoint("BOTTOMRIGHT", -30, 60)
    local child = CreateFrame("Frame", nil, scroll)
    local innerW = W - 58 - 10
    child:SetWidth(innerW)
    scroll:SetScrollChild(child)

    local y = 0
    for _, item in ipairs(WHATS_NEW) do
        local card = CreateFrame("Frame", nil, child)
        card:SetWidth(innerW)
        Fill(card, T.card)
        Border(card, T.border)
        local bar = card:CreateTexture(nil, "ARTWORK")
        bar:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
        bar:SetPoint("TOPLEFT", 1, -1)
        bar:SetPoint("BOTTOMLEFT", 1, 1)
        bar:SetWidth(3)
        local head = card:CreateFontString(nil, "OVERLAY")
        head:SetFont(TITLE_FONT, 16, "")
        head:SetTextColor(T.text[1], T.text[2], T.text[3])
        head:SetPoint("TOPLEFT", 14, -10)
        head:SetText(T8(item.title))
        local body = Text(card, 12, T.muted)
        body:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -6)
        body:SetWidth(innerW - 130)
        body:SetJustifyV("TOP")
        body:SetWordWrap(true)
        body:SetText(T8(item.body))
        local h = math.max(54, 10 + 18 + 6 + body:GetStringHeight() + 12)
        card:SetHeight(h)
        card:SetPoint("TOPLEFT", 0, -y)
        if item.page then
            local btn = MakeButton(card, { label = "Show Me", click = function()
                f:Hide()
                CG:OpenSettingsPage(item.page)
            end }, 90)
            btn:SetPoint("RIGHT", card, "RIGHT", -12, 0)
            btn:Refresh()
        end
        y = y + h + 8
    end
    child:SetHeight(y)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, y - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 50)))
    end)

    local keep = MakeToggle(f, {
        label = "Show What's New after updates",
        get = function() return G().showWhatsNew ~= false end,
        set = function(v) G().showWhatsNew = v end,
    }, 260)
    keep:SetPoint("BOTTOMLEFT", 28, 24)
    keep:SetScript("OnClick", function(self)
        G().showWhatsNew = not (G().showWhatsNew ~= false)
        self:Refresh()
    end)
    keep:Refresh()

    local done = MakeButton(f, { label = "Got It", primary = true, click = function() f:Hide() end }, 110)
    done:SetPoint("BOTTOMRIGHT", -28, 22)
    done:Refresh()

    f:Hide()
    whatsNew = f
end

function CG:ShowWhatsNew()
    if not self.db then return end
    if not whatsNew then BuildWhatsNew() end
    G().whatsNewSeen = WHATS_NEW_ID
    whatsNew:Show()
end

function CG:OpenSettingsPage(key)
    if not self.db then return end
    if not win then BuildWindow() end
    if win.search and win.search:GetText() ~= "" then win.search:SetText("") end
    local k = OLD_PAGES[key] or key
    if spellByKey[k] then
        currentSpell = k
    elseif chapterIndex[k] then
        currentSpell = CHAPTERS[chapterIndex[k]].spells[1].key
    end
    if win:IsShown() then ShowSpell(currentSpell) else win:Show() end
end

-- Waits for a calm moment: out of combat, and not in a battleground or arena
local function WhenCalm(fn)
    local waiter = CreateFrame("Frame")
    local function Busy()
        if InCombatLockdown() then return true end
        local _, kind = IsInInstance()
        return kind == "pvp" or kind == "arena"
    end
    local function Try()
        if Busy() then return false end
        waiter:UnregisterAllEvents()
        fn()
        return true
    end
    if not Try() then
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        waiter:SetScript("OnEvent", function() C_Timer.After(2, Try) end)
    end
end

-- First run: open on Home with a welcome line, once per account
function CG:ShowWelcome()
    self:OpenSettingsPage("welcome")
end

function CG:IsSettingsShown()
    return win and win:IsShown() or false
end

function CG:ToggleSettings(forceOpen)
    if not self.db then return end
    if not win then BuildWindow() end
    if win:IsShown() and not forceOpen then
        win:Hide()
    else
        win:Show()
    end
end

-- Profile changes rebuild nothing: every widget reads the profile live
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:SetScript("OnEvent", function()
    if not CG.db then return end
    local owner = {}
    local function refresh(event)
        if CG.ClearReview then CG.ClearReview() end
        if CG.ResetSetup then CG.ResetSetup() end
        presetUndo, lastPreset = nil, nil
        if event ~= "OnProfileChanged" then CG:ClearImportHistory() end
        CG:RefreshSettings()
    end
    CG.db.RegisterCallback(owner, "OnProfileShutdown", function()
        StopTour()
        EndTrial()
    end)
    CG.db.RegisterCallback(owner, "OnProfileChanged", refresh)
    CG.db.RegisterCallback(owner, "OnProfileCopied", refresh)
    CG.db.RegisterCallback(owner, "OnProfileReset", refresh)
    watcher:UnregisterAllEvents()

    CG:RegisterChatCommand("cgsetup", function() CG:ShowWelcome() end)
    CG:RegisterChatCommand("cgnew", function() CG:ShowWhatsNew() end)

    local g = G()
    if CG.freshInstall and not g.welcomed then
        -- Brand new players get the welcome, not a list of changes
        g.welcomed = true
        g.whatsNewSeen = WHATS_NEW_ID
        C_Timer.After(3, function() WhenCalm(function() CG:ShowWelcome() end) end)
    else
        g.welcomed = true
        if g.whatsNewSeen ~= WHATS_NEW_ID and g.showWhatsNew ~= false then
            C_Timer.After(4, function() WhenCalm(function() CG:ShowWhatsNew() end) end)
        end
    end
end)

------------------------------------------------------------
-- Update notice
-- Addons can't go online, so copies of CursorGlow tell each other which
-- version they are. Each copy says its version to your guild, group or raid
-- now and then. If anyone has a newer version, you get a popup once per
-- version, out of combat, telling you an update is out.
------------------------------------------------------------
local UPDATE_PREFIX = "CursorGlow"
local SEND_GAP = 60          -- seconds between version messages on one channel
local updateFrame, updateShown

-- "8.6", "v8.6.1" and "8.6.1-beta" all turn into { 8, 6, 1 }
local function ParseVersion(text)
    if type(text) ~= "string" then return nil end
    local parts = {}
    for n in text:gmatch("%d+") do
        parts[#parts + 1] = tonumber(n)
        if #parts == 4 then break end
    end
    if #parts == 0 then return nil end
    return parts
end

-- 1 when a is newer, -1 when older, 0 when the same
local function CompareVersions(a, b)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x > y and 1 or -1 end
    end
    return 0
end

local function MyVersionText()
    local v = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("CursorGlow", "Version"))
        or (GetAddOnMetadata and GetAddOnMetadata("CursorGlow", "Version"))
    return v or "0"
end

local function ShowUpdateNotice(newer, isTest)
    if updateShown and not isTest then return end
    updateShown = true
    local g = G()
    if g.updateDismissed == newer and not isTest then return end
    if updateFrame then updateFrame:Hide() end

    local f = CreateFrame("Frame", "CursorGlowUpdateNotice", UIParent)
    f:SetSize(400, 164)
    f:SetPoint("TOP", 0, -150)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Fill(f, T.leather)
    Border(f, T.leatherD)
    GoldFrame(f, 5):SetAlpha(0.7)
    tinsert(UISpecialFrames, "CursorGlowUpdateNotice")

    local paper = CreateFrame("Frame", nil, f)
    paper:SetPoint("TOPLEFT", 11, -11)
    paper:SetPoint("BOTTOMRIGHT", -11, 11)
    Fill(paper, T.bg)
    EdgeShade(paper, "TOP", { 3 }, { 0.12 })

    -- The addon's icon in a gold frame, like a spell you just learned
    local icon = SpellIcon(paper, 52)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetSpell(237545, true)

    local title = paper:CreateFontString(nil, "OVERLAY")
    title:SetFont(TITLE_FONT, 19, "")
    title:SetTextColor(T.accent[1], T.accent[2], T.accent[3])
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 14, -2)
    title:SetText("A New CursorGlow Is Out")

    local body = Text(paper, 12, T.text)
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    body:SetWidth(270)
    body:SetJustifyH("LEFT")
    body:SetWordWrap(true)
    body:SetText(("Version |cff7a1a0a%s|r is ready to download. You have %s.\nUpdate through the CurseForge app or your addon manager."):format(newer, MyVersionText()))

    local ok = MakeButton(paper, { label = "Okay", primary = true, click = function() f:Hide() end }, 96)
    ok:SetPoint("BOTTOMRIGHT", -14, 12)
    ok:Refresh()

    local skip = CreateFrame("Button", nil, paper)
    skip:SetSize(200, 20)
    skip:SetPoint("BOTTOMLEFT", 16, 14)
    local skipText = Text(skip, 11, T.muted)
    skipText:SetPoint("LEFT")
    skipText:SetText(("Don't remind me about %s"):format(newer))
    skip:SetScript("OnEnter", function() skipText:SetTextColor(T.accent[1], T.accent[2], T.accent[3]) end)
    skip:SetScript("OnLeave", function() skipText:SetTextColor(T.muted[1], T.muted[2], T.muted[3]) end)
    skip:SetScript("OnClick", function()
        if not isTest then G().updateDismissed = newer end
        f:Hide()
    end)

    f.ok, f.skip = ok, skip
    updateFrame = f
    f:Show()
    PlaySound(SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_OPEN or 875)
end

-- Someone told us their version
local function HeardVersion(text, sender)
    if type(text) ~= "string" then return end
    local mine = ParseVersion(MyVersionText())
    local theirsText = text:match("^V:(.+)$")
    local theirs = ParseVersion(theirsText)
    if not mine or not theirs then return end
    -- Ignore anything silly: more than one major version ahead isn't a real release
    if (theirs[1] or 0) > (mine[1] or 0) + 1 then return end
    if CompareVersions(theirs, mine) <= 0 then return end
    local g = G()
    local best = ParseVersion(g.newestHeard)
    if not best or CompareVersions(theirs, best) > 0 then
        g.newestHeard = theirsText
    end
    if not updateShown and g.updateDismissed ~= g.newestHeard then
        CG:Print(("Version %s is out and ready to download. You have %s."):format(g.newestHeard, MyVersionText()))
        WhenCalm(function() ShowUpdateNotice(g.newestHeard) end)
    end
end

local lastSent = {}
local pretendVersion   -- /cgupdate pretend: this session only, never saved
-- Test builds ("8.7-beta", "8.7a2") stay quiet, so testers never set off
-- update popups for everyone else
local function IsTestBuild()
    local v = MyVersionText():lower()
    return v:find("alpha") or v:find("beta") or v:find("%d[ab]%d*$") or v:find("@") and true or false
end

local function SayVersion(channel, target)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
    if IsTestBuild() then return end
    if InCombatLockdown() then return end
    local key = channel .. (target or "")
    local now = GetTime()
    if lastSent[key] and now - lastSent[key] < SEND_GAP then return end
    lastSent[key] = now
    -- A pretend version only goes to your group, never your whole guild
    if pretendVersion and channel == "GUILD" then return end
    pcall(C_ChatInfo.SendAddonMessage, UPDATE_PREFIX, "V:" .. (pretendVersion or MyVersionText()), channel, target)
end

local function SayVersionEverywhere()
    if IsInGuild and IsInGuild() then SayVersion("GUILD") end
    if IsInGroup and IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) then
        SayVersion("INSTANCE_CHAT")
    elseif IsInRaid and IsInRaid() then
        SayVersion("RAID")
    elseif IsInGroup and IsInGroup() then
        SayVersion("PARTY")
    end
end

local versionFrame = CreateFrame("Frame")
versionFrame:RegisterEvent("PLAYER_LOGIN")
versionFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
versionFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
versionFrame:RegisterEvent("CHAT_MSG_ADDON")
versionFrame:SetScript("OnEvent", function(_, event, prefix, text, channel, sender)
    if event == "PLAYER_LOGIN" then
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            C_ChatInfo.RegisterAddonMessagePrefix(UPDATE_PREFIX)
        end
        C_Timer.After(15, SayVersionEverywhere)
        -- A newer version heard in an earlier session still counts
        local g = G()
        local heard, mine = ParseVersion(g.newestHeard), ParseVersion(MyVersionText())
        if heard and mine and CompareVersions(heard, mine) > 0 then
            C_Timer.After(8, function() WhenCalm(function() ShowUpdateNotice(g.newestHeard) end) end)
        elseif heard then
            g.newestHeard = nil   -- you've updated since
        end
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_REGEN_ENABLED" then
        C_Timer.After(3, SayVersionEverywhere)
    elseif event == "CHAT_MSG_ADDON" then
        -- Midnight can hide chat details from addons in some places; skip those
        if issecretvalue and (issecretvalue(prefix) or issecretvalue(text)) then return end
        if prefix ~= UPDATE_PREFIX then return end
        -- You hear your own messages too; ignore them
        if type(sender) == "string" and not (issecretvalue and issecretvalue(sender)) then
            local me = UnitName and UnitName("player")
            local who = Ambiguate and Ambiguate(sender, "none") or sender:match("^[^-]+")
            if me and who == me then return end
        end
        HeardVersion(text)
        -- Someone on an older version? Answer so they find out too.
        local theirs, mine = ParseVersion(type(text) == "string" and text:match("^V:(.+)$")), ParseVersion(MyVersionText())
        if theirs and mine and CompareVersions(mine, theirs) > 0 and channel then
            if channel == "WHISPER" then return end
            SayVersion(channel)
        end
    end
end)

-- /cgupdate: see and test the update notice
--   /cgupdate              what version you have and what's been heard
--   /cgupdate test         shows the popup right now (nothing is saved)
--   /cgupdate pretend 8.7  this session, tell your party or raid you have 8.7
--   /cgupdate pretend off  back to your real version
--   /cgupdate reset        forget any newer version heard and any "don't remind"
local function UpdateCommand(input)
    local cmd, arg = strtrim(input or ""):match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()
    local g = G()
    if cmd == "test" then
        local mine = ParseVersion(MyVersionText()) or { 0 }
        local fake = ("%d.%d"):format(mine[1] or 0, (mine[2] or 0) + 1)
        ShowUpdateNotice(fake, true)
        CG:Print("Test popup for a made up version " .. fake .. ". Nothing was saved.")
    elseif cmd == "pretend" then
        if arg == "" or arg:lower() == "off" then
            pretendVersion = nil
            CG:Print("Back to announcing your real version, " .. MyVersionText() .. ".")
            return
        end
        if not ParseVersion(arg) then
            CG:Print("Use a version number, like /cgupdate pretend 8.7")
            return
        end
        pretendVersion = arg
        wipe(lastSent)
        local inGroup = IsInGroup and IsInGroup()
        SayVersionEverywhere()
        CG:Print(("Pretending to have %s for this session. Party, raid and instance groups only, never your guild."):format(arg))
        if not inGroup then
            CG:Print("You're not in a group. Invite a friend who has CursorGlow and they'll get the popup within a few seconds.")
        end
    elseif cmd == "reset" then
        g.newestHeard, g.updateDismissed = nil, nil
        updateShown = nil
        CG:Print("Update notice reset. Newer versions heard and \"don't remind\" choices are forgotten.")
    else
        CG:Print(("You have %s%s. Newest heard: %s. Don't remind: %s."):format(
            MyVersionText(), IsTestBuild() and " (test build, stays quiet)" or "",
            g.newestHeard or "nothing newer", g.updateDismissed or "none"))
        CG:Print("/cgupdate test, /cgupdate pretend 8.7, /cgupdate pretend off, /cgupdate reset")
    end
end
CG._updateCommand = UpdateCommand

local slashFrame = CreateFrame("Frame")
slashFrame:RegisterEvent("PLAYER_LOGIN")
slashFrame:SetScript("OnEvent", function()
    CG:RegisterChatCommand("cgupdate", UpdateCommand)
end)

CG._updateDebug = function()
    return { parse = ParseVersion, compare = CompareVersions, heard = HeardVersion,
        frame = function() return updateFrame end, reset = function() updateShown = nil end }
end

------------------------------------------------------------
-- Addon compartment
-- Retail's addon list button on the minimap. Players who hide minimap
-- buttons can still open the book from there. The .toc points at these.
------------------------------------------------------------
function CursorGlow_OnAddonCompartmentClick()
    CG:ToggleSettings()
end

function CursorGlow_OnAddonCompartmentEnter(_, button)
    GameTooltip:SetOwner(button or UIParent, "ANCHOR_LEFT")
    GameTooltip:AddLine(TitleText())
    GameTooltip:AddLine("Click to open or close the CursorGlow Spellbook.", 1, 1, 1, true)
    GameTooltip:Show()
end

function CursorGlow_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end

-- For the test harness
CG._settingsDebug = function()
    return { chapters = CHAPTERS, spells = spellByKey, pages = spellPages, entries = allEntries, win = win,
        preview = preview, search = RunSearch, show = ShowSpell, chapter = ShowChapter, slots = slotButtons,
        tabs = tabButtons, searchPage = searchPage, desc = DESC, current = function() return currentSpell end,
        turn = TurnChapter, accent = T.accent }
end
