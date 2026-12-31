-- Collections share CursorGlow's visibility, preview and motion loop.
local CG = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local D = CG.shared.defaults.profile
local C = { rules = {}, names = {}, order = {"Legacy"} }
CG.collections = C
local root = "Interface\\AddOns\\CursorGlow\\Collections\\"
local function style(name, r,g,b, spin, drift)
    C.order[#C.order+1] = name
    C.names[name] = {r,g,b,spin,drift}
end
style("Deadeye",     .05,1,1,    0, 0)
style("Spellweave",  .78,.39,1, .32, 1)
style("Sunforge",    1,.72,.18,  0, 1)
style("Deathbringer",.32,.8,1,   0,-1)
style("Bloodfang",   1,.08,.13,-.5,-1)
style("Felstorm",    .48,1,.04,  0, 1)
style("Nightfall",   .62,.17,1,-.22,0)
style("Stormcaller", .23,.62,1, .61,0)
style("Dragonheart", 1,.31,.04, .17,1)
style("Wildheart",   .4,1,.18,   0,-1)

local choices = {}
for _,name in ipairs(C.order) do choices[name] = name end
local tiers = {Economy="Economy", Balanced="Balanced", Ultra="Ultra"}
D.collection, D.cgQuality = "Legacy","Balanced"
C.rules.collection, C.rules.cgQuality = {choices=choices},{choices=tiers}
D.cgTint = {1,1,1}
local sliders = {
    {"cgSize","Diameter",100,32,220,1},
    {"cgOpacity","Opacity",1,0,1,.05},
    {"cgSpeed","Animation speed",1,0,3,.05},
    {"cgIntensity","Light intensity",.65,0,1,.05},
    {"cgWidth","Band thickness",1,1,1.6,.05},
}
for _,v in ipairs(sliders) do
    D[v[1]]=v[3]
    C.rules[v[1]]={lo=v[4],hi=v[5],step=v[6]}
end
local switches = {
    {"cgArt","Ring artwork"}, {"cgLight","Illumination"},
    {"cgMotion","Rotating accents"}, {"cgSparks","Particles"},
    {"cgTrail","Movement trail"}, {"cgClick","Click wave"},
    {"cgCombat","Combat transition"}, {"cgCustom","Custom accent color",false},
}
for _,v in ipairs(switches) do D[v[1]]=v[3]~=false end

local sin,cos,min,max = math.sin,math.cos,math.min,math.max
-- A pointer uses real mouse coordinates even when previewing a glow in the book.
-- Keep separate lazy pools so preview, camera movement and visibility never
-- move the click target or carry a trail from one coordinate system to the other.
local function newRenderer()
    local renderer={}
    local host,art,band,light,inner,outer,wave
    local sparks,trail = {},{}
    local active,profile,clicked,phase,combat,head,artKey
    local function layer(level,file,blend)
        local t=host:CreateTexture(nil,level)
        if file then t:SetTexture(root..file..".tga") end
        t:SetBlendMode(blend or "ADD")
        t:Hide()
        return t
    end
    local function init(parent)
        host=CreateFrame("Frame",nil,parent)
        host:SetSize(1,1)
        host:EnableMouse(false)
        band=layer("BORDER",nil,"BLEND")
        art=layer("ARTWORK",nil,"BLEND")
        light=layer("BORDER","Halo")
        inner=layer("OVERLAY","Orbit")
        outer=layer("OVERLAY","Orbit")
        wave=layer("OVERLAY","Wave")
        for i=1,12 do
            sparks[i]=layer("OVERLAY","Spark")
            trail[i]={tex=layer("BACKGROUND","Spark")}
        end
    end
    local path={}
    local function clearTrail()
        path.x,head=nil,0
        for _,v in ipairs(trail) do v.start=nil; v.tex:Hide() end
    end
    local function emit(x,y,size,now)
        head=head%path.limit+1
        local v=trail[head]
        v.start,v.x,v.y,v.size=now,x,y,size
    end
    function renderer.Hide()
        if not active then return end
        host:Hide()
        active,profile,clicked=nil,nil,nil
        clearTrail()
    end
    function renderer.Click()
        if active then clicked=GetTime() end
    end
    local function draw(t,size,alpha,r,g,b,x,y,angle)
        if alpha<=0 then if t:IsShown() then t:Hide() end; return end
        t:SetPoint("CENTER",host,"CENTER",x or 0,y or 0)
        t:SetSize(size,size)
        t:SetAlpha(min(alpha,1))
        t:SetVertexColor(r,g,b)
        if angle then t:SetRotation(angle) end
        if not t:IsShown() then t:Show() end
    end

    function renderer.Draw(parent,p,x,y,dt,now,moving,fighting,boost,ring)
        local name=ring or p.collection
        local s=C.names[name]
        if not s then renderer.Hide(); return false end
        if not host then init(parent) end
        if active~=name or profile~=p then
            renderer.Hide()
            active,profile=name,p
            phase,combat,head=0,0,0
            host:Show()
        end
        local key=name=="Deadeye" and p.cgCustom and "Reticle" or name
        if artKey~=key then
            artKey=key
            art:SetTexture(root..key..".tga")
            band:SetTexture(root..key..".tga")
        end
        if ring then
            -- The full-speed pointer driver owns this frame and its exact hotspot.
            host:SetPoint("CENTER",parent,"CENTER",0,0)
            host:SetAlpha(max(.55,p.cgOpacity))
        else
            host:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,y)
            host:SetAlpha(p.cgOpacity)
        end
        local target=p.cgCombat and fighting and 1 or 0
        combat=combat+(target-combat)*min(1,dt*9)
        local click=clicked and p.cgClick and (now-clicked)/.36 or 1
        local speed=p.cgSpeed
        phase=phase+dt*speed
        local size=max(ring and p.cursorSize or p.cgSize,boost or 0)*(1+.08*combat)
        if name=="Deadeye" and click<.55 then size=size*(1-.16*sin(click*5.71)) end
        local r,g,b=s[1],s[2],s[3]
        if p.cgCustom then r,g,b=unpack(p.cgTint) end
        r,g,b=CG.shared.ResolveColor(r,g,b)
        local ar,ag,ab=1,1,1
        if key=="Reticle" then ar,ag,ab=r,g,b end
        local intensity=p.cgIntensity
        local pulse=.66+(p.cgMotion and .17*sin(phase*3) or 0)+combat*.28
        if p.cgMotion and name=="Stormcaller" then pulse=pulse+.12*sin(phase*19) end
        local angle=p.cgMotion and phase*s[4] or 0
        local extra=p.cgWidth-1
        draw(band,size*(1-extra*.15),p.cgArt and min(extra*8,1) or 0,ar,ag,ab,0,0,angle)
        draw(art,size,(ring or p.cgArt) and 1 or 0,ar,ag,ab,0,0,angle)
        draw(light,size,p.cgLight and pulse*intensity or 0,r,g,b)
        draw(wave,size*(.78+click*.88),1-click,r,g,b)
        local economy=p.cgQuality=="Economy" or CG.shared.IsLowCPU()
        local ultra=not economy and p.cgQuality=="Ultra"
        local animate=p.cgMotion and name~="Deadeye" and not economy
        local offset=.025*extra
        draw(inner,size*(.78-offset),animate and intensity*.78 or 0,r,g,b,0,0,-phase*.81)
        draw(outer,size*(1.10+offset),animate and intensity or 0,r,g,b,0,0,phase*.49)
        local count=ultra and 12 or economy and 0 or 6
        if not p.cgSparks or name=="Deadeye" then count=0 end
        for i,t in ipairs(sparks) do
            if i<=count then
                local f=(phase*.59+i*.618)%1
                local a=i*2.4+phase*.44
                local radius=size*(.39+.15*f)
                draw(t,size*(.08+.05*f),sin(f*3.14159)*intensity,r,g,b,
                    radius*cos(a),radius*sin(a)+s[5]*size*.09*f)
            elseif t:IsShown() then t:Hide() end
        end
        local limit=ultra and 12 or economy and 3 or 7
        if path.limit~=limit or (not p.cgTrail and path.x) then
            clearTrail()
            path.limit=limit
        end
        if p.cgTrail then
            if ring and not path.x then
                -- Seed the real mouse position without a bright spot on an idle pointer.
                path.x,path.y,path.size,path.time,path.moved=x,y,size,now,now
                path.serial,path.rest=0,0
            elseif moving or (path.x and (x~=path.x or y~=path.y)) then
                CG.SamplePath(path,x,y,size,now,max(2,min(12,size*.072)),limit,emit)
            elseif path.x then
                path.time=now
            end
            for i=1,limit do
                local v=trail[i]
                if v.start then
                    local age=(now-v.start)/.23
                    local fraction=((head-i)%limit+path.rest)/limit
                    local fade=max(0,1-age)*(1-fraction*fraction)
                    if age<1 then
                        draw(v.tex,v.size*(.26-.08*fraction),.54*fade*intensity,r,g,b,v.x-x,v.y-y)
                    else v.tex:Hide(); v.start=nil end
                end
            end
        end
        return true
    end

    return renderer
end

local glow=newRenderer()
C.pointer=newRenderer()
C.Draw,C.Hide=glow.Draw,glow.Hide
function C.Click()
    glow.Click()
    C.pointer.Click()
end

function C.Page(b)
    local function P() return CG.db.profile end
    local function bind(kind,k,label,extra)
        local spec=extra or {}
        spec.label,spec.dbKey=label,k
        spec.get=function() return P()[k] end
        spec.set=function(value) P()[k]=value end
        b[kind](b,spec)
    end
    b:Header("Choose a collection")
    b:Desc("These rings surround your pointer. To replace the glove, open Custom Pointer. A ring pointer takes priority over the glow and uses the layer controls below.")
    b:Button({label="Open Custom Pointer",click=function() CG:OpenSettingsPage("pointer") end})
    local grid=CreateFrame("Frame",nil,b.child)
    local w=math.floor(b.width/5)
    grid:SetSize(b.width,2*w)
    local buttons={}
    for i=1,10 do
        local name=C.order[i+1]
        local btn=CreateFrame("Button",nil,grid)
        btn:SetSize(w-4,w-4)
        btn:SetPoint("TOPLEFT",((i-1)%5)*w,-math.floor((i-1)/5)*w)
        local bg=btn:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        local tex=btn:CreateTexture(nil,"ARTWORK")
        tex:SetTexture(root..name..".tga")
        tex:SetSize(w-20,w-20)
        tex:SetPoint("TOP",0,-1)
        local label=btn:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        label:SetPoint("BOTTOM",0,2)
        label:SetText(name)
        label:SetWidth(w-4)
        label:SetWordWrap(false)
        btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
        btn:SetScript("OnClick",function() P().collection=name; CG:RefreshSettings() end)
        buttons[name]=bg
    end
    function grid:Refresh()
        for name,bg in pairs(buttons) do
            if P().collection==name then bg:SetColorTexture(.12,.32,.36,.9)
            else bg:SetColorTexture(.04,.06,.10,.85) end
        end
    end
    b:Place(grid)
    bind("Dropdown","collection","Active design",{values=choices,order=C.order,half=true})
    bind("Dropdown","cgQuality","Effects budget",{values=tiers,order={"Economy","Balanced","Ultra"},half=true})
    b:Desc("Economy keeps three trail points and skips orbit effects and particles. Balanced uses six particles. Ultra uses twelve. Deadeye stays clear of particles and orbit effects.")
    b:Header("Layers")
    for _,v in ipairs(switches) do bind("Toggle",v[1],v[2],{half=true}) end
    b:Color({label="Accent color",dbKey="cgTint",getRGB=function() return unpack(P().cgTint) end,
        setRGB=function(r,g,b) P().cgTint={r,g,b}; P().cgCustom=true; CG:RefreshSettings() end})
    for _,v in ipairs(sliders) do
        bind("Slider",v[1],v[2],{min=v[4],max=v[5],step=v[6],half=true})
    end
end
