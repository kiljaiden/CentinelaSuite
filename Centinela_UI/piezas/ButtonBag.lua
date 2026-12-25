--[[
    Centinela Suite - Boton de accesorios (2.15)

    Un icono grande y redondo (se pone donde se quiera) que abre un cuadro con TODOS los botones de minimapa de
    los demas accesorios, en rejilla y con su nombre. Recoge los de LibDBIcon y cualquier boton suelto colgado del
    minimapa; deja en paz los de Blizzard (correo, buscador, reloj, rastreo...). Al apagar el modulo, cada boton
    vuelve a su sitio tal y como estaba.

      Clic izquierdo: abrir/cerrar · Clic derecho: opciones · Arrastrar: mover (si no esta bloqueado)
]]
local C = Centinela_UI.Piezas
local CreateFrame = C.API.CreateFrame
local L = C.L
local S = C.Skin

local BB = { buttons = {}, order = {} }
C.ButtonBag = BB

local function db() return C.db.buttonbag end
local function noop() end

-- Nunca se recogen (Blizzard, Centinela y adornos del minimapa)
local IGNORE = {
    MiniMapTracking = true, MiniMapTrackingButton = true, MiniMapMailFrame = true, MiniMapBattlefieldFrame = true,
    QueueStatusMinimapButton = true, LFGMinimapFrame = true, GuildInstanceDifficulty = true, MiniMapChallengeMode = true,
    MiniMapLFGFrame = true, MiniMapVoiceChatFrame = true, MiniMapWorldMapButton = true, MinimapZoomIn = true,
    MinimapZoomOut = true, GameTimeFrame = true, TimeManagerClockButton = true, MiniMapInstanceDifficulty = true,
    MinimapZoneTextButton = true, MinimapBackdrop = true, MinimapPing = true, MiniMapMeetingStoneFrame = true,
    CentinelaButtonBagLauncher = true,
}
local IGNORE_PATTERNS = { "^Minimap", "^MiniMap", "^GameTime", "^TimeManager", "Pin%d", "^GatherNote", "^GatherMatePin",
                          "^HandyNotes", "^QuestPointer", "^CentinelaMap", "^Cartographer.*Note", "^TomTom",
                          -- (2.16) los módulos Sausage viven dentro de Pathwatch Utilitarios, que tiene su propio icono
                          "^Sausage", "^SRIMinimap", "^PWMount",
                          -- (4.4) el minimapa de Centinela Forever: sus botones (engranaje, flecha de su bolsa...) son suyos
                          "^Centinela_UI", "^CentinelaUI" }

-- (4.4) Centinela Forever trae su propia bolsa de iconos: si está encendida, las dos se quitaban los botones
-- (uno se iba a la de Forever, otro a esta, otros se quedaban sin sitio). Mientras esté encendida, esta se aparta.
local function ForeverCollector()
    local F = _G.Centinela_UI
    local p = F and F.db and F.db.profile
    local m = p and p.minimap
    if not m or m.collector_enabled == false then return nil end
    local mm = p.modules and p.modules.minimap
    if type(mm) == "table" and mm.enabled == false then return nil end
    return true
end
BB.ForeverCollector = ForeverCollector

local function Ignored(f)
    local name = f:GetName()
    if not name or IGNORE[name] then return true end
    local parent = f:GetParent()
    local pn = parent and parent.GetName and parent:GetName()
    if pn and pn:find("^Centinela_UI") then return true end   -- ya dentro de la bolsa de Forever
    if f.__pwRoot then return true end   -- iconos que Pathwatch gestiona (y oculta)
    if name == "CentinelaMinimapButton" then return not db().includeOwn end
    for _, p in ipairs(IGNORE_PATTERNS) do if name:find(p) then return true end end
    if (db().exclude or {})[name] then return true end
    return false
end

local function LooksLikeButton(f)
    if not f.IsObjectType or not f:IsObjectType("Frame") then return false end
    if not f:IsMouseEnabled() then return false end
    local w, h = f:GetWidth() or 0, f:GetHeight() or 0
    if w < 14 or h < 14 or w > 70 or h > 70 then return false end
    return f:IsObjectType("Button") or f:GetScript("OnClick") or f:GetScript("OnMouseUp") or f:GetScript("OnMouseDown")
end

-- Nombre legible: "LibDBIcon10_Recount" -> "Recount", "AtlasButton" -> "Atlas"
local function Pretty(name)
    local n = name:gsub("^LibDBIcon10_", ""):gsub("MinimapButton$", ""):gsub("_?Minimap_?Button$", "")
    n = n:gsub("_?MiniMap$", ""):gsub("_?Minimap$", ""):gsub("Button$", ""):gsub("Frame$", ""):gsub("_", " ")
    if n == "" then n = name end
    return n
end
BB.Pretty = Pretty

-------------------------------------------------------------------------------
-- Recoger y devolver
-------------------------------------------------------------------------------
local bag, content, launcher

local function Collect(btn)
    if BB.buttons[btn] then return end
    local o = { parent = btn:GetParent(), scale = btn:GetScale(), strata = btn:GetFrameStrata(), level = btn:GetFrameLevel(),
                points = {}, SetPoint = btn.SetPoint, ClearAllPoints = btn.ClearAllPoints, SetParent = btn.SetParent,
                alpha = btn:GetAlpha(), SetAlpha = btn.SetAlpha }
    for i = 1, btn:GetNumPoints() do o.points[i] = { btn:GetPoint(i) } end
    BB.buttons[btn] = o
    BB.order[#BB.order + 1] = btn
    btn:SetParent(content)
    -- los accesorios suelen recolocar su boton alrededor del minimapa: dentro del cuadro no se mueven
    btn.SetPoint, btn.ClearAllPoints, btn.SetParent = noop, noop, noop
    -- (2.16) el minimapa (de Centinela o de otros) los deja transparentes cuando no tiene el raton encima:
    -- dentro del cuadro siempre se ven
    o.SetAlpha(btn, 1)
    btn.SetAlpha = noop
    btn.cenOwnAlpha = true
    o.dragStart, o.dragStop = btn:GetScript("OnDragStart"), btn:GetScript("OnDragStop")
    btn:SetScript("OnDragStart", nil); btn:SetScript("OnDragStop", nil)
    btn.cenBagged = true
end

local function Release(btn)
    local o = BB.buttons[btn]
    if not o then return end
    btn.SetPoint, btn.ClearAllPoints, btn.SetParent, btn.SetAlpha = o.SetPoint, o.ClearAllPoints, o.SetParent, o.SetAlpha
    btn.cenOwnAlpha = nil
    btn:SetAlpha(o.alpha or 1)
    btn:SetScript("OnDragStart", o.dragStart); btn:SetScript("OnDragStop", o.dragStop)
    btn:SetParent(o.parent)
    btn:SetScale(o.scale)
    btn:SetFrameStrata(o.strata); btn:SetFrameLevel(o.level)
    btn:ClearAllPoints()
    for _, p in ipairs(o.points) do btn:SetPoint(unpack(p)) end
    if btn.cenLabel then btn.cenLabel:Hide() end
    btn.cenBagged = nil
    BB.buttons[btn] = nil
end

function BB:ReleaseAll()
    for _, btn in ipairs(BB.order) do Release(btn) end
    wipe(BB.order)
end

function BB:Scan()
    if not db().enabled or not content then return 0 end
    if ForeverCollector() then return 0 end
    local found = 0
    for _, parent in ipairs({ Minimap, MinimapBackdrop, MinimapCluster }) do
        if parent then
            for _, f in ipairs({ parent:GetChildren() }) do
                if not f.cenBagged and not Ignored(f) and LooksLikeButton(f) then
                    Collect(f)
                    found = found + 1
                end
            end
        end
    end
    -- LibDBIcon puede tener botones con otro padre (minimapas propios de otros accesorios)
    local LDBI = LibStub and LibStub("LibDBIcon-1.0", true)
    if LDBI and LDBI.objects then
        for _, btn in pairs(LDBI.objects) do
            if btn and not btn.cenBagged and not Ignored(btn) then Collect(btn); found = found + 1 end
        end
    end
    if found > 0 then BB:Layout() end
    return found
end

-------------------------------------------------------------------------------
-- Cuadro
-------------------------------------------------------------------------------
local SLOT_PAD = 6

function BB:Layout()
    if not bag then return end
    local d = db()
    local slot = d.slotSize
    local labelH = d.labels and 12 or 0
    local cols = math.max(1, d.columns)
    -- solo los visibles (algunos accesorios ocultan su boton)
    local list = {}
    for _, btn in ipairs(BB.order) do
        if btn:IsShown() then
            list[#list + 1] = btn
        elseif btn.cenLabel then
            btn.cenLabel:Hide()   -- (2.16) antes el nombre de un boton oculto se quedaba encima de otro
        end
    end
    table.sort(list, function(a, b) return Pretty(a:GetName() or ""):lower() < Pretty(b:GetName() or ""):lower() end)
    -- (4.3.3) con nombres, celdas más anchas para que no salgan cortados
    local cellW, cellH = math.max(slot + SLOT_PAD * 2, d.labels and 70 or 0), slot + labelH + SLOT_PAD
    for i, btn in ipairs(list) do
        local o = BB.buttons[btn]
        local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
        local w = math.max(btn:GetWidth() or slot, btn:GetHeight() or slot, 1)
        local sc = slot / w
        btn:SetScale(sc)
        o.ClearAllPoints(btn)
        local cx = 10 + col * cellW + cellW / 2
        local cy = -(36 + row * cellH + slot / 2 + 2)
        o.SetPoint(btn, "CENTER", content, "TOPLEFT", cx / sc, cy / sc)
        btn:SetFrameStrata("DIALOG"); btn:SetFrameLevel(bag:GetFrameLevel() + 5)
        -- (4.3.3) dentro del cuadro el icono siempre se ve (el minimapa los funde y algunas pieles bajan su icono a 0)
        if UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(btn) end
        if o.SetAlpha then o.SetAlpha(btn, 1) end
        for _, r in ipairs({ btn:GetRegions() }) do
            if r.GetObjectType and r:GetObjectType() == "Texture" and (r == btn.icon or r:GetDrawLayer() == "ARTWORK") then r:SetAlpha(1) end
        end
        -- nombre debajo
        if d.labels then
            if not btn.cenLabel then
                btn.cenLabel = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            end
            local lb = btn.cenLabel
            C.Media:Style(lb, C.db.buttonbag, C.db.buttonbag.labelSize or 9, nil, (C.db.buttonbag.font ~= "" and C.db.buttonbag.font) or (S.theme and S.theme.font))
            lb:ClearAllPoints(); lb:SetPoint("TOP", content, "TOPLEFT", cx, -(36 + row * cellH + slot + 3))
            lb:SetWidth(cellW - 2); lb:SetHeight(11)
            lb:SetText(Pretty(btn:GetName() or "?"))
            lb:SetTextColor(S.C.dim[1], S.C.dim[2], S.C.dim[3])
            lb:Show()
        elseif btn.cenLabel then
            btn.cenLabel:Hide()
        end
    end
    local rows = math.max(1, math.ceil(#list / cols))
    bag:SetWidth(20 + math.min(#list > 0 and #list or cols, cols) * cellW)
    bag:SetHeight(44 + rows * cellH)
    bag.title:SetText(L.BB_TITLE .. "  " .. S:Color("dim", "(" .. #list .. ")"))
    bag.empty:SetText(ForeverCollector() and L.BB_FOREVER or L.BB_EMPTY)
    bag.empty:SetWidth(math.max(160, (bag:GetWidth() or 300) - 24)); bag.empty:SetJustifyH("LEFT")
    if #list == 0 then bag.empty:Show() else bag.empty:Hide() end
    if launcher then launcher.count:SetText(#list > 0 and #list or "") end
end

local function PlaceBag()
    bag:ClearAllPoints()
    local x = launcher:GetCenter() or 0
    local y = select(2, launcher:GetCenter()) or 0
    local right = x > (UIParent:GetWidth() or 1000) / 2
    local top = y > (UIParent:GetHeight() or 800) / 2
    local p = (top and "TOP" or "BOTTOM") .. (right and "RIGHT" or "LEFT")
    local rp = (top and "TOP" or "BOTTOM") .. (right and "LEFT" or "RIGHT")
    bag:SetPoint(p, launcher, rp, right and -6 or 6, 0)
end

-- (4.3.3) con Centinela Forever: caja y cierre de Forever (Forever carga después: se aplica al abrir la bolsa)
local function ForeverSkin()
    if bag.fvDone then return end
    local K = _G.Centinela_UI and _G.Centinela_UI.ForeverUI
    if not (K and K.AttachBoxBorder) then return end
    bag.fvDone = true
    bag:SetBackdrop(nil); bag.head:Hide()
    pcall(K.AttachBoxBorder, bag, { 0.035, 0.032, 0.03, 0.97 })
    bag.title:SetTextColor(1, 0.82, 0)
    if K.CreateCloseButton then bag.close:Hide(); local x = K.CreateCloseButton(bag); x:SetPoint("TOPRIGHT", -4, -4) end
end

function BB:Toggle(show)
    if not bag then return end
    if show == nil then show = not bag:IsShown() end
    if show then
        ForeverSkin()
        BB:Scan()
        BB:Layout()
        PlaceBag()
        bag:Show()
    else
        bag:Hide()
    end
end

local function BuildBag()
    bag = CreateFrame("Frame", "CentinelaButtonBag", UIParent)
    bag:SetFrameStrata("DIALOG"); bag:SetToplevel(true); bag:EnableMouse(true)
    bag:SetClampedToScreen(true)
    S:Backdrop(bag, "bg", "border2")
    S:Decorate(bag)
    local head = bag:CreateTexture(nil, "BORDER")
    head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(28)
    head:SetTexture(S.WHITE)
    local A = S.C.accent
    if C.SetGradient then C.SetGradient(head, "VERTICAL", A[1], A[2], A[3], 0.02, A[1], A[2], A[3], 0.2)
    else head:SetVertexColor(A[1], A[2], A[3], 0.1) end
    S:AccentLine(bag, "TOP", 2)
    bag.title = bag:CreateFontString(nil, "OVERLAY")
    S:Font(bag.title, 12, "OUTLINE", S.theme and S.theme.titleFont)
    bag.title:SetPoint("TOPLEFT", 12, -9)
    bag.title:SetTextColor(S.C.text[1], S.C.text[2], S.C.text[3])
    local close = CreateFrame("Button", nil, bag, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 3, 3)
    bag.empty = bag:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    bag.empty:SetPoint("TOPLEFT", 12, -40)
    bag.empty:SetText(L.BB_EMPTY)
    bag.head, bag.close = head, close
    content = CreateFrame("Frame", nil, bag)
    content:SetAllPoints(bag)
    bag:Hide()
    tinsert(UISpecialFrames, "CentinelaButtonBag")
end

-------------------------------------------------------------------------------
-- Icono grande
-------------------------------------------------------------------------------
local function BuildLauncher()
    local f = CreateFrame("Button", "CentinelaButtonBagLauncher", C:Holder("buttonbag"))
    f:SetFrameStrata("MEDIUM"); f:SetFrameLevel(10)
    f:SetMovable(true); f:SetClampedToScreen(true)
    f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    f:RegisterForDrag("LeftButton")
    f.glow = f:CreateTexture(nil, "BACKGROUND")
    f.glow:SetTexture(C.Media.ADDON_PATH .. "glow"); f.glow:SetBlendMode("ADD"); f.glow:SetPoint("CENTER")
    f.back = f:CreateTexture(nil, "BORDER")
    f.back:SetTexture(C.Media.ADDON_PATH .. "circle"); f.back:SetAllPoints()
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("CENTER")
    f.ring = f:CreateTexture(nil, "OVERLAY")
    f.ring:SetTexture(C.Media.ADDON_PATH .. "ring"); f.ring:SetPoint("CENTER")
    f.badge = f:CreateTexture(nil, "OVERLAY")
    f.count = f:CreateFontString(nil, "OVERLAY")
    f.count:SetPoint("BOTTOMRIGHT", 2, -2)
    f:SetScript("OnClick", function(_, button)
        if button == "RightButton" then C.Options:Open("buttonbag") else BB:Toggle() end
    end)
    f:SetScript("OnDragStart", function(self) if not db().locked or C.unlocked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); C:SavePoint(self, db().point) end)
    f:SetScript("OnEnter", function(self)
        self.hover = true; BB:StyleLauncher()
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(L.BB_TITLE, S.C.accent[1], S.C.accent[2], S.C.accent[3])
        GameTooltip:AddLine(L.BB_TIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function(self) self.hover = nil; BB:StyleLauncher(); GameTooltip:Hide() end)
    launcher = f
    if C.EditMode and C.EditMode.RegisterMover then C.EditMode:RegisterMover(f, "buttonbag") end
end

function BB:StyleLauncher()
    if not launcher then return end
    local d = db()
    local s = d.size
    local A = S.C.accent
    launcher:SetWidth(s); launcher:SetHeight(s)
    launcher.back:SetVertexColor(0, 0, 0, 0.85)
    launcher.icon:SetWidth(s * 0.8); launcher.icon:SetHeight(s * 0.8)
    local tex = "Interface\\Icons\\" .. (d.icon or "INV_Misc_Bag_EnchantedMageweave")
    if SetPortraitToTexture and pcall(SetPortraitToTexture, launcher.icon, tex) then
        launcher.icon:SetTexCoord(0, 1, 0, 1)
    else
        launcher.icon:SetTexture(tex); launcher.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    launcher.ring:SetWidth(s * 1.12); launcher.ring:SetHeight(s * 1.12)
    launcher.ring:SetVertexColor(A[1], A[2], A[3], 1)
    launcher.glow:SetWidth(s * 1.9); launcher.glow:SetHeight(s * 1.9)
    launcher.glow:SetVertexColor(A[1], A[2], A[3], launcher.hover and 0.8 or 0.35)
    S:Font(launcher.count, math.max(9, math.floor(s * 0.26)), "THICKOUTLINE")
    launcher.count:SetTextColor(1, 0.9, 0.5)
    launcher:SetAlpha(d.alpha or 1)
    C:ApplyPoint(launcher, d.point)
    if d.enabled and C.db.enabled then launcher:Show() else launcher:Hide() end
end

-------------------------------------------------------------------------------
-- API
-------------------------------------------------------------------------------
function BB:ApplySettings()
    if not launcher then return end
    BB:StyleLauncher()
    if db().enabled then BB:Scan(); BB:Layout() else BB:Toggle(false); BB:ReleaseAll() end
end

function BB:SetEnabled(v)
    db().enabled = v
    BB:ApplySettings()
end

function BB:ResetPosition()
    db().point = { unpack(C.defaults.buttonbag.point) }
    if launcher then C:ApplyPoint(launcher, db().point) end
end

function BB:Init()
    BuildBag()
    BuildLauncher()
    BB:StyleLauncher()
    -- los accesorios crean sus botones tarde: se busca al entrar y unos segundos despues
    C:RegisterEvent("PLAYER_ENTERING_WORLD", function()
        for _, t in ipairs({ 1, 4, 10 }) do C:Schedule(t, function() BB:Scan() end, BB) end
    end)
    C:RegisterEvent("ADDON_LOADED", function() if db().enabled then C:Schedule(1, function() BB:Scan() end, BB) end end)
    C.Media:OnChanged(function() BB:StyleLauncher() end)
end
