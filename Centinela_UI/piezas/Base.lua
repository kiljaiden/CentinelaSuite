--[[
    Centinela UI - Piezas propias: base común
    Las piezas que la interfaz Forever no tiene (chat Glass, bolsa de botones, gestor de reutilizaciones, golpes,
    calidad de vida, información) vienen de la Centinela UI anterior. Aquí está todo lo que necesitan, con el aspecto
    Forever (bronce y oscuro) y sobre el núcleo nuevo de Centinela cuando lo hay:
      P.API, P.Media, P.Skin, P.CreateBorder, P.SetGradient, P.SetColor, P.SetReverseFill, P.hider
      P:RegisterEvent, P:OnCombatLog, P:OnGroupDeath, P:Schedule / Unschedule / UnscheduleOwner
      P:Holder, P:ApplyPoint, P:SavePoint, P.unlocked, P:SetUnlocked, P:AddMover
      P:Print, P:AskReload, P.Options (abre su página del centro de control), P.EditMode
    Las variables de las piezas (P.db) las crea piezas/Arranque.lua.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
if not addon then return end
local Cen = Centinela

-- piezas/Locales.lua carga antes y ya dejó aquí los textos (P.L)
local P = addon.Piezas or {}
P.version, P.modules = "6.2.0", P.modules or {}
addon.Piezas = P

P.FONT = "Fonts\\FRIZQT__.TTF"
P.WHITE = "Interface\\Buttons\\WHITE8X8"
local WHITE = P.WHITE

-------------------------------------------------------------------------------
-- API del juego (solo 3.3.5): el mismo nombre que la función global
-------------------------------------------------------------------------------
P.API = setmetatable({
    toc = 30300, engine = 30300, legacy = true, classic = false, modern = false, restricted = false,
    IsSecret = function() return false end,
    MouseIsOver = function(f, ...) return MouseIsOver(f, ...) end,
}, { __index = _G })

function P.IconPath(icon)
    if not icon then return "Interface\\AddOns\\Centinela\\Media\\logo_round" end
    if type(icon) ~= "string" then return icon end
    if icon:find("\\", 1, true) then return icon end
    return "Interface\\Icons\\" .. icon
end

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end
P.CopyDefaults = CopyDefaults

-------------------------------------------------------------------------------
-- Dibujo
-------------------------------------------------------------------------------
function P.SetColor(tex, ...) tex:SetTexture(...) end
function P.SetGradient(tex, ...) tex:SetGradientAlpha(...) end

-- Relleno de derecha a izquierda (3.3.5 no tiene SetReverseFill)
local function ReverseUpdate(sb)
    local t = sb.cenRev
    if not t or not sb.cenRevOn then return end
    local lo, hi = sb:GetMinMaxValues()
    local v = sb:GetValue() or 0
    local p = (hi and lo and hi > lo) and (v - lo) / (hi - lo) or 0
    if p < 0 then p = 0 elseif p > 1 then p = 1 end
    local w = (sb:GetWidth() or 0) * p
    if w < 0.5 then t:Hide() return end
    t:ClearAllPoints()
    t:SetPoint("TOPRIGHT", sb, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", sb, "BOTTOMRIGHT")
    t:SetWidth(w)
    t:SetTexCoord(1 - p, 1, 0, 1)
    t:Show()
end
function P.SetReverseFill(sb, on)
    if not sb then return end
    on = on and true or false
    if on and not sb.cenRev then
        local t = sb:CreateTexture(nil, "ARTWORK")
        sb.cenRev = t
        local cur = sb:GetStatusBarTexture()
        if cur and cur.GetTexture then t:SetTexture(cur:GetTexture()) end
        local r, g, b, a = sb:GetStatusBarColor()
        t:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
        sb:HookScript("OnValueChanged", ReverseUpdate)
        sb:HookScript("OnSizeChanged", ReverseUpdate)
        hooksecurefunc(sb, "SetStatusBarColor", function(self, cr, cg, cb, ca)
            if self.cenRev then self.cenRev:SetVertexColor(cr or 1, cg or 1, cb or 1, ca or 1) end
        end)
        hooksecurefunc(sb, "SetStatusBarTexture", function(self, tex)
            if self.cenRev and type(tex) == "string" then self.cenRev:SetTexture(tex) end
            local bt = self:GetStatusBarTexture()
            if bt then bt:SetAlpha(self.cenRevOn and 0 or 1) end
        end)
        hooksecurefunc(sb, "SetMinMaxValues", ReverseUpdate)
    end
    if not sb.cenRev then return end
    sb.cenRevOn = on
    local bt = sb:GetStatusBarTexture()
    if bt then bt:SetAlpha(on and 0 or 1) end
    if on then ReverseUpdate(sb) else sb.cenRev:Hide() end
end

-- Fondo y borde plano de 1 px. Devuelve un objeto con :SetColors(bg, bgAlpha, border, borderAlpha)
local BorderMT = {}
BorderMT.__index = BorderMT
function BorderMT:SetColors(bg, bgA, border, borderA)
    if bg then self.bg:SetVertexColor(bg[1], bg[2], bg[3], bgA or 1) end
    if border then for _, e in ipairs(self.edges) do e:SetVertexColor(border[1], border[2], border[3], borderA or 1) end end
end
function BorderMT:Display(on)
    if on then self.bg:Show() else self.bg:Hide() end
    for _, e in ipairs(self.edges) do if on then e:Show() else e:Hide() end end
end
function BorderMT:SetSize(px)
    for i, e in ipairs(self.edges) do if i <= 2 then e:SetHeight(px) else e:SetWidth(px) end end
end
function P.CreateBorder(f, layer, outside)
    local o = outside or 0
    local b = setmetatable({ edges = {} }, BorderMT)
    b.bg = f:CreateTexture(nil, layer or "BACKGROUND")
    b.bg:SetTexture(WHITE)
    b.bg:SetPoint("TOPLEFT", -o, o); b.bg:SetPoint("BOTTOMRIGHT", o, -o)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                            { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
        local t = f:CreateTexture(nil, "OVERLAY")
        t:SetTexture(WHITE)
        local sx = side[1]:find("LEFT") and -o or o
        local sy = side[1]:find("TOP") and o or -o
        local ex = side[2]:find("LEFT") and -o or o
        local ey = side[2]:find("TOP") and o or -o
        t:SetPoint(side[1], sx, sy); t:SetPoint(side[2], ex, ey)
        if side[3] then t:SetHeight(1) else t:SetWidth(1) end
        b.edges[#b.edges + 1] = t
    end
    b:SetColors({ 0, 0, 0 }, 0.6, { 0, 0, 0 }, 1)
    return b
end

P.hider = CreateFrame("Frame", "CentinelaUIHider", UIParent)
P.hider:Hide()

-------------------------------------------------------------------------------
-- Eventos (cada manejador recibe (evento, ...))
-------------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
local handlers = {}
function P:RegisterEvent(event, func)
    local list = handlers[event]
    if not list then
        list = {}
        handlers[event] = list
        eventFrame:RegisterEvent(event)
    end
    for i = 1, #list do if list[i] == func then return end end
    list[#list + 1] = func
end
eventFrame:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if list then for i = 1, #list do list[i](event, ...) end end
end)

-------------------------------------------------------------------------------
-- Registro de combate: el despachador único del núcleo (si no está, uno propio)
-- func recibe (evento, momento, subevento, ...) como en la Centinela UI anterior
-------------------------------------------------------------------------------
local ownClog
function P:OnCombatLog(subs, func, active)
    if type(subs) == "string" then subs = { subs } end
    local function call(...)
        if active and not active() then return end
        func("COMBAT_LOG_EVENT_UNFILTERED", ...)
    end
    if Cen and Cen.OnCombatLog then
        for _, sub in ipairs(subs) do Cen:OnCombatLog(sub, call) end
        return
    end
    if not ownClog then
        ownClog = {}
        P:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED", function(_, ts, sub, ...)
            local list = ownClog[sub]
            if list then for i = 1, #list do list[i](ts, sub, ...) end end
        end)
    end
    for _, sub in ipairs(subs) do
        ownClog[sub] = ownClog[sub] or {}
        table.insert(ownClog[sub], call)
    end
end

-- Muertes del grupo confirmadas (UNIT_DIED también salta con Fingir muerte)
local deathListeners = {}
local TYPE_PLAYER_FLAG, AFF_GROUP_FLAG = 0x00000400, 0x00000007
local function ConfirmDeath(name, guid, at)
    if not UnitIsDeadOrGhost(name) or (UnitIsFeignDeath and UnitIsFeignDeath(name)) then return end
    for i = 1, #deathListeners do deathListeners[i](name, guid, at) end
end
function P:OnGroupDeath(func)
    if not deathListeners[1] then
        P:OnCombatLog("UNIT_DIED", function(_, _, _, _, _, _, dstGUID, dstName, dstFlags)
            if not dstName or not dstFlags then return end
            if bit.band(dstFlags, AFF_GROUP_FLAG) == 0 or bit.band(dstFlags, TYPE_PLAYER_FLAG) == 0 then return end
            P:Schedule(0.4, ConfirmDeath, P, dstName, dstGUID, GetTime())
        end)
    end
    deathListeners[#deathListeners + 1] = func
end

-------------------------------------------------------------------------------
-- Programador de tareas: P:Schedule(segundos, funcion, propietario, ...)
-------------------------------------------------------------------------------
local tasks = {}
local schedFrame = CreateFrame("Frame")
schedFrame:Hide()
function P:Schedule(delay, func, owner, ...)
    local t = { ... }
    t.n = select("#", ...)
    t.at = GetTime() + (delay or 0)
    t.func, t.owner = func, owner
    tasks[#tasks + 1] = t
    schedFrame:Show()
    return t
end
function P:Unschedule(task)
    if not task then return end
    for i = #tasks, 1, -1 do if tasks[i] == task then table.remove(tasks, i) end end
end
function P:UnscheduleOwner(owner, func)
    for i = #tasks, 1, -1 do
        local t = tasks[i]
        if t.owner == owner and (not func or t.func == func) then table.remove(tasks, i) end
    end
end
local throttle = 0
schedFrame:SetScript("OnUpdate", function(self, elapsed)
    throttle = throttle + elapsed
    if throttle < 0.03 then return end
    throttle = 0
    local now, i = GetTime(), 1
    while i <= #tasks do
        local t = tasks[i]
        if t.at <= now then
            table.remove(tasks, i)
            local ok, err = pcall(t.func, unpack(t, 1, t.n))
            if not ok then geterrorhandler()(err) end
        else
            i = i + 1
        end
    end
    if #tasks == 0 then self:Hide() end
end)

-------------------------------------------------------------------------------
-- Mensajes y recarga
-------------------------------------------------------------------------------
function P:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc8a45aCentinela|r UI: " .. tostring(msg))
end

StaticPopupDialogs["CENTINELAUI_RELOAD"] = {
    text = "%s", button1 = RELOADUI or "Recargar", button2 = LATER or "Más tarde",
    OnAccept = function() if not InCombatLockdown() then ReloadUI() end end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
function P:AskReload(text)
    StaticPopup_Show("CENTINELAUI_RELOAD", text or (P.L and P.L.MSG_RELOAD_NEEDED) or "Recarga la interfaz para aplicar el cambio.")
end

-------------------------------------------------------------------------------
-- Contenedores y posiciones
-------------------------------------------------------------------------------
local holders = {}
function P:Holder(key)
    if holders[key] then return holders[key] end
    local h
    if Cen and Cen.Holder then
        local ok, res = pcall(Cen.Holder, Cen, "ui_" .. key)
        if ok then h = res end
    end
    if not h then
        h = CreateFrame("Frame", "CentinelaUIHolder_" .. key, UIParent)
        h:SetAllPoints(UIParent)
    end
    holders[key] = h
    return h
end

function P:SavePoint(frame, tbl)
    local point, _, relPoint, x, y = frame:GetPoint(1)
    if not point then return end
    tbl[1], tbl[2], tbl[3], tbl[4] = point, relPoint, math.floor((x or 0) + 0.5), math.floor((y or 0) + 0.5)
end

function P:ApplyPoint(frame, tbl)
    if not tbl then return end
    frame:ClearAllPoints()
    frame:SetPoint(tbl[1], UIParent, tbl[2], tbl[3], tbl[4])
end

-------------------------------------------------------------------------------
-- Modo edición: los marcos de las piezas se mueven dentro del modo edición común
-------------------------------------------------------------------------------
P.unlocked = false
local movers = {}

-- frame: el marco; label: texto; getPoint(): la tabla donde se guarda su posición
function P:AddMover(frame, label, getPoint)
    if not frame then return end
    local m = { frame = frame, label = label, getPoint = getPoint }
    movers[#movers + 1] = m
    if P.unlocked then P:UpdateMovers() end
    return m
end

local function Overlay(m)
    if m.ov then return m.ov end
    local f = m.frame
    local ov = CreateFrame("Frame", nil, f)
    ov:SetAllPoints(f)
    ov:SetFrameLevel(f:GetFrameLevel() + 40)
    ov:EnableMouse(false)
    if addon.AddNineslice then
        pcall(addon.AddNineslice, ov)
        if ov.NineSlice and addon.SetNinesliceState then pcall(addon.SetNinesliceState, ov, false) end
        if ov.NineSlice and addon.ShowNineslice then pcall(addon.ShowNineslice, ov) end
    end
    if not ov.NineSlice then
        local b = P.CreateBorder(ov, "BACKGROUND")
        b:SetColors({ 0.06, 0.05, 0.04 }, 0.55, { 0.78, 0.64, 0.35 }, 0.9)
    end
    ov.fs = ov:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ov.fs:SetPoint("CENTER")
    ov.fs:SetText(m.label or "")
    m.ov = ov
    return ov
end

local function Draggable(m, on)
    local f = m.frame
    if on then
        if m.mouse == nil then m.mouse = f:IsMouseEnabled() and true or false end
        f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
        if not m.hooked then
            m.hooked = true
            m.oldStart, m.oldStop = f:GetScript("OnDragStart"), f:GetScript("OnDragStop")
        end
        f:SetScript("OnDragStart", function(self) self:StartMoving() end)
        f:SetScript("OnDragStop", function(self)
            self:StopMovingOrSizing()
            local t = m.getPoint and m.getPoint()
            if t then P:SavePoint(self, t) end
        end)
    elseif m.hooked then
        f:SetScript("OnDragStart", m.oldStart); f:SetScript("OnDragStop", m.oldStop)
        if m.mouse == false and not InCombatLockdown() then f:EnableMouse(false) end
        m.mouse = nil
    end
end

function P:UpdateMovers()
    for _, m in ipairs(movers) do
        local f = m.frame
        local want = P.unlocked and f:IsVisible() and (f:GetWidth() or 0) > 4
        if want then Overlay(m):Show(); Draggable(m, true)
        else
            if m.ov then m.ov:Hide() end
            if not P.unlocked then Draggable(m, false) end
        end
    end
end

-- Cada pieza con :SetUnlocked(estado) enseña sus marcos con datos de ejemplo mientras dura el modo edición
function P:SetUnlocked(state)
    state = state and true or false
    if P.unlocked == state then return end
    P.unlocked = state
    for _, mod in pairs(P.modules) do
        if mod.SetUnlocked and (mod.ready or mod.ready == nil) then pcall(mod.SetUnlocked, mod, state) end
    end
    P:UpdateMovers()
    if state then P:Schedule(0.2, P.UpdateMovers, P) end
end

-------------------------------------------------------------------------------
-- Recursos: fuentes, texturas de barra y bordes (propios + LibSharedMedia si otro addon la trae)
-------------------------------------------------------------------------------
local Media = { callbacks = {} }
P.Media = Media
local ADDON_PATH = "Interface\\AddOns\\Centinela_UI\\Media\\"
Media.ADDON_PATH = ADDON_PATH
Media.builtin = {
    font = {
        ["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF",
        ["Arial Narrow"]     = "Fonts\\ARIALN.TTF",
        ["Skurri"]           = "Fonts\\skurri.ttf",
        ["Morpheus"]         = "Fonts\\MORPHEUS.ttf",
    },
    statusbar = {
        ["Blizzard"]   = "Interface\\TargetingFrame\\UI-StatusBar",
        ["Raid"]       = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill",
        ["Skills"]     = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar",
        ["Flat"]       = "Interface\\Buttons\\WHITE8X8",
        ["Centinela"]  = ADDON_PATH .. "bar",
    },
    border = {
        ["None"]    = "",
        ["Pixel"]   = "Interface\\Buttons\\WHITE8X8",
        ["Tooltip"] = "Interface\\Tooltips\\UI-Tooltip-Border",
        ["Dialog"]  = "Interface\\DialogFrame\\UI-DialogBox-Border",
    },
    sound = {},
}
Media.defaults = { font = "Friz Quadrata TT", statusbar = "Centinela", border = "Pixel" }

local LSM
function Media:GetLSM()
    if LSM then return LSM end
    if LibStub then
        local ok, lib = pcall(LibStub, "LibSharedMedia-3.0", true)
        if ok and lib then
            LSM = lib
            if lib.RegisterCallback then
                lib.RegisterCallback(Media, "LibSharedMedia_Registered", function() Media:Changed() end)
            end
        end
    end
    return LSM
end
function Media:HasLSM() return self:GetLSM() ~= nil end

function Media:Fetch(kind, name)
    if not name or name == "" then name = Media.defaults[kind] end
    local own = Media.builtin[kind] and Media.builtin[kind][name]
    if own then return own end
    local lsm = self:GetLSM()
    if lsm and lsm.IsValid and lsm:IsValid(kind, name) then return lsm:Fetch(kind, name, true) end
    if type(name) == "string" and name:find("\\", 1, true) then return name end
    return Media.builtin[kind] and Media.builtin[kind][Media.defaults[kind] or ""] or nil
end

function Media:List(kind)
    local seen, out = {}, {}
    for name in pairs(Media.builtin[kind] or {}) do seen[name] = true; out[#out + 1] = name end
    local lsm = self:GetLSM()
    if lsm and lsm.List then
        for _, name in ipairs(lsm:List(kind) or {}) do
            if not seen[name] then seen[name] = true; out[#out + 1] = name end
        end
    end
    table.sort(out, function(a, b) return a:lower() < b:lower() end)
    return out
end

function Media.Apply(fs, path, size, outline)
    if not fs:SetFont(path, size, outline) then fs:SetFont(P.FONT, size, outline) end
end
function Media:SetFont(fs, face, size, outline, shadow)
    local path = self:Fetch("font", face) or P.FONT
    Media.Apply(fs, path, size or 12, outline or "")
    if shadow then fs:SetShadowColor(0, 0, 0, 0.9); fs:SetShadowOffset(1, -1) else fs:SetShadowOffset(0, 0) end
end
function Media:Style(fs, d, size, outline, face)
    self:SetFont(fs, face or d.font, math.max(6, (size or 12) * (d.textScale or 1)), outline or d.outline, d.shadow == true)
end
function Media:OnChanged(fn) self.callbacks[#self.callbacks + 1] = fn end
function Media:Changed() for _, fn in ipairs(self.callbacks) do pcall(fn) end end

-------------------------------------------------------------------------------
-- Aspecto Forever para las piezas: bronce, rojo y oscuro de retail (los colores del kit común de Centinela)
-------------------------------------------------------------------------------
local S = {}
P.Skin = S
S.WHITE = WHITE
S.C = {
    bg      = { 0.060, 0.050, 0.040, 0.95 },
    panel   = { 0.075, 0.062, 0.048, 0.97 },
    card    = { 0.105, 0.088, 0.066, 0.95 },
    card2   = { 0.135, 0.112, 0.082, 0.97 },
    border  = { 0.290, 0.230, 0.140, 1 },
    border2 = { 0.450, 0.370, 0.220, 1 },
    accent  = { 0.780, 0.640, 0.350 },        -- bronce
    accent2 = { 0.700, 0.160, 0.120 },        -- rojo de botón
    ok      = { 0.360, 0.850, 0.400 },
    warn    = { 1.000, 0.760, 0.250 },
    bad     = { 1.000, 0.320, 0.300 },
    text    = { 0.950, 0.900, 0.800 },
    dim     = { 0.660, 0.600, 0.500 },
    faint   = { 0.420, 0.380, 0.320 },
    gold    = { 1.000, 0.820, 0.000 },
}
S.theme = { font = "Friz Quadrata TT", titleFont = "Friz Quadrata TT" }
local FLAT = { bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } }
S.FLAT = FLAT

local function FUI() return addon.ForeverUI end

function S:Backdrop(f, kind, borderKind, alphaMul)
    local c = type(kind) == "table" and kind or S.C[kind or "card"] or S.C.card
    local b = type(borderKind) == "table" and borderKind or S.C[borderKind or "border"] or S.C.border
    f:SetBackdrop(FLAT)
    f:SetBackdropColor(c[1], c[2], c[3], (c[4] or 1) * (alphaMul or 1))
    f:SetBackdropBorderColor(b[1], b[2], b[3], (b[4] or 1) * (alphaMul or 1))
end

function S:AccentLine(f, side, height, color, alpha)
    local t = f:CreateTexture(nil, "ARTWORK")
    local c = color or S.C.accent
    t:SetTexture(c[1], c[2], c[3], alpha or 0.9)
    side = side or "TOP"
    if side == "TOP" or side == "BOTTOM" then
        t:SetHeight(height or 2)
        t:SetPoint(side .. "LEFT", 1, side == "TOP" and -1 or 1)
        t:SetPoint(side .. "RIGHT", -1, side == "TOP" and -1 or 1)
    else
        t:SetWidth(height or 2)
        t:SetPoint("TOP" .. side, side == "LEFT" and 1 or -1, -1)
        t:SetPoint("BOTTOM" .. side, side == "LEFT" and 1 or -1, 1)
    end
    return t
end

function S:Glow(f, color, alpha, height)
    local t = f:CreateTexture(nil, "BORDER")
    local c = color or S.C.accent
    t:SetTexture(WHITE)
    t:SetPoint("TOPLEFT", 1, -1); t:SetPoint("TOPRIGHT", -1, -1)
    t:SetHeight(height or 24)
    P.SetGradient(t, "VERTICAL", c[1], c[2], c[3], 0, c[1], c[2], c[3], alpha or 0.10)
    return t
end

function S:Hex(c) return string.format("|cff%02x%02x%02x", (c[1] or 1) * 255, (c[2] or 1) * 255, (c[3] or 1) * 255) end
function S:Color(key, text) return S:Hex(S.C[key] or S.C.text) .. tostring(text) .. "|r" end

S.F = {}
for key, def in pairs({ HighlightSmall = { 10, "text" }, DisableSmall = { 10, "faint" }, NormalSmall = { 10, "gold" }, Highlight = { 12, "text" },
                        Normal = { 12, "gold" }, NormalLarge = { 16, "gold" }, HighlightLarge = { 16, "text" },
                        Tab = { 12, "text" }, Title = { 13, "text" } }) do
    local o = CreateFont("CentinelaUIFont" .. key)
    o:SetFont(STANDARD_TEXT_FONT, def[1], "")
    local c = S.C[def[2]]
    o:SetTextColor(c[1], c[2], c[3])
    o:SetShadowColor(0, 0, 0, 1); o:SetShadowOffset(1, -1)
    S.F[key] = o
end
function S:LoadFonts() end
function S:FS(parent, layer, key)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    fs:SetFontObject(S.F[key or "HighlightSmall"])
    return fs
end
function S:Font(fs, size, flags, font)
    Media:SetFont(fs, font or S.theme.font, size or 11, flags or "")
end
function S:Text(parent, size, color, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    S:Font(fs, size or 11, "")
    local c = color or S.C.text
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH(justify or "LEFT")
    return fs
end

-- Marco Forever (riel de bronce) alrededor de un marco de las piezas
function S:Decorate(f)
    local K = FUI()
    if not f or f._cenDecorated or not (K and K.AttachBoxBorder) then return end
    f._cenDecorated = true
    pcall(K.AttachBoxBorder, f)
end
function S:ForeverStyle(f) S:Decorate(f) end

-- Ventana de gestor: cabecera con icono y título, cierre rojo Forever, arrastrable. f.head y f.body como antes.
function S:Window(name, w, h, title, icon, subtitle)
    local f = CreateFrame("Frame", name, UIParent)
    f:SetWidth(w); f:SetHeight(h)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG"); f:SetToplevel(true)
    f:SetMovable(true); f:SetClampedToScreen(true); f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    S:Backdrop(f, "bg", { 0, 0, 0, 1 })
    if name then tinsert(UISpecialFrames, name) end
    local head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(40)
    S:Backdrop(head, "panel", { 0, 0, 0, 0 })
    head.cenGlow = S:Glow(head, S.C.accent, 0.10, 38)
    S:AccentLine(head, "BOTTOM", 1)
    local ic = head:CreateTexture(nil, "ARTWORK"); ic:SetWidth(26); ic:SetHeight(26); ic:SetPoint("LEFT", 10, 0)
    ic:SetTexture(P.IconPath(icon)); if icon then ic:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    local t = head:CreateFontString(nil, "OVERLAY")
    S:Font(t, 15, "")
    t:SetPoint("LEFT", ic, "RIGHT", 10, subtitle and 6 or 0)
    t:SetText(S:Hex(S.C.accent) .. "Centinela|r " .. S:Hex(S.C.text) .. (title or "") .. "|r")
    f.title = t
    local st = head:CreateFontString(nil, "OVERLAY")
    S:Font(st, 9, "")
    st:SetTextColor(S.C.dim[1], S.C.dim[2], S.C.dim[3])
    st:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -2)
    st:SetText(subtitle or "")
    f.subtitle = st
    local close
    local K = FUI()
    if K and K.CreateCloseButton then
        close = K.CreateCloseButton(f, { onClick = function() f:Hide() end })
        close:SetPoint("TOPRIGHT", -6, -8)
        close:SetFrameLevel(f:GetFrameLevel() + 10)
    else
        close = CreateFrame("Button", nil, f, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", 2, 1)
    end
    f.close = close
    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", 8, -48); body:SetPoint("BOTTOMRIGHT", -8, 8)
    f.head, f.body = head, body
    f:Hide()
    S:Decorate(f)
    return f
end

function S:Tile(parent, w, h, def)
    local t = CreateFrame("Button", nil, parent)
    t:SetWidth(w); t:SetHeight(h)
    S:Backdrop(t, "card2", "border")
    t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local edge = t:CreateTexture(nil, "ARTWORK"); edge:SetTexture(WHITE); edge:SetWidth(2)
    edge:SetPoint("TOPLEFT", 1, -1); edge:SetPoint("BOTTOMLEFT", 1, 1)
    local isz = math.min(32, h - 10)
    local icon = t:CreateTexture(nil, "ARTWORK"); icon:SetWidth(isz); icon:SetHeight(isz); icon:SetPoint("LEFT", 8, 0)
    icon:SetTexture(def.icon and P.IconPath(def.icon) or "Interface\\Icons\\INV_Misc_QuestionMark")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local right = def.get and -44 or -6
    local title = S:Text(t, 11)
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, -1); title:SetPoint("RIGHT", t, "RIGHT", right, 0); title:SetHeight(13)
    title:SetText(def.title or "")
    local sub = S:Text(t, 9, S.C.dim)
    sub:SetPoint("BOTTOMLEFT", icon, "BOTTOMRIGHT", 8, 1); sub:SetPoint("RIGHT", t, "RIGHT", right, 0); sub:SetHeight(12)
    local hl = t:CreateTexture(nil, "HIGHLIGHT"); hl:SetPoint("TOPLEFT", 1, -1); hl:SetPoint("BOTTOMRIGHT", -1, 1)
    hl:SetTexture(S.C.accent[1], S.C.accent[2], S.C.accent[3], 0.08)
    local tg
    if def.get then
        tg = S:Toggle(t, def.get, function(v) def.set(v); t:Refresh() end, 28, 14)
        tg:SetPoint("RIGHT", -8, 0)
    end
    function t:Refresh()
        local on = (not def.get) or def.get()
        local c = on and S.C.accent or S.C.faint
        edge:SetVertexColor(c[1], c[2], c[3], 1)
        icon:SetDesaturated(not on)
        if def.sub then sub:SetText(def.sub() or "") end
        if tg then tg:Refresh() end
    end
    t:SetScript("OnClick", function(self, button) if def.onClick then def.onClick(self, button) end end)
    if def.tip then
        t:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(def.title or "", 1, 0.82, 0)
            GameTooltip:AddLine(def.tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    t:Refresh()
    return t
end

-- Marco con desplazamiento y barra fina de bronce (se usa como UIPanelScrollFrameTemplate)
function S:ScrollFrame(name, parent)
    local scroll = CreateFrame("ScrollFrame", name, parent)
    local bar = CreateFrame("Slider", nil, scroll)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(6)
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, 0)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 0)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(S.C.card2[1], S.C.card2[2], S.C.card2[3], 1)
    bar:SetThumbTexture(WHITE)
    local thumb = bar:GetThumbTexture()
    thumb:SetWidth(6); thumb:SetHeight(30)
    local function Idle() thumb:SetVertexColor(S.C.accent[1], S.C.accent[2], S.C.accent[3], 0.65) end
    Idle()
    bar:SetScript("OnEnter", function() thumb:SetVertexColor(S.C.accent[1], S.C.accent[2], S.C.accent[3], 1) end)
    bar:SetScript("OnLeave", Idle)
    bar:SetMinMaxValues(0, 0); bar:SetValueStep(1); bar:SetValue(0)
    local syncing = false
    bar:SetScript("OnValueChanged", function(_, v)
        if syncing then return end
        scroll:SetVerticalScroll(v)
    end)
    local function Update()
        local range = scroll:GetVerticalScrollRange() or 0
        syncing = true
        bar:SetMinMaxValues(0, math.max(0, range))
        if range <= 0.5 then
            bar:Hide()
        else
            bar:Show()
            local h = scroll:GetHeight() or 0
            local bh = bar:GetHeight() or h
            if h > 0 and bh > 0 then thumb:SetHeight(math.max(18, bh * h / (h + range))) end
        end
        local cur = scroll:GetVerticalScroll() or 0
        if cur > range then cur = math.max(0, range); scroll:SetVerticalScroll(cur) end
        bar:SetValue(cur)
        syncing = false
    end
    scroll:SetScript("OnScrollRangeChanged", Update)
    scroll:SetScript("OnVerticalScroll", function(_, off) syncing = true; bar:SetValue(off or 0); syncing = false end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0
        local v = math.max(0, math.min(range, (self:GetVerticalScroll() or 0) - delta * 40))
        self:SetVerticalScroll(v)
        syncing = true; bar:SetValue(v); syncing = false
    end)
    scroll:HookScript("OnShow", Update)
    scroll:HookScript("OnSizeChanged", Update)
    local uscr = scroll.UpdateScrollChildRect
    scroll.UpdateScrollChildRect = function(self) uscr(self); Update() end
    local svs = scroll.SetVerticalScroll
    scroll.SetVerticalScroll = function(self, v) svs(self, v); syncing = true; bar:SetValue(v or 0); syncing = false end
    scroll.bar, scroll.UpdateBar = bar, Update
    return scroll
end

function S:Section(parent, text, x, y, w)
    local fs = S:Text(parent, 10, S.C.accent)
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(string.upper(text or ""))
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetTexture(S.C.border2[1], S.C.border2[2], S.C.border2[3], 1); line:SetHeight(1)
    line:SetPoint("LEFT", fs, "RIGHT", 8, 0); line:SetPoint("RIGHT", parent, "LEFT", x + w, 0)
    return fs
end

function S:StyleSlider() end

function S:Toggle(parent, get, set, w, h)
    w, h = w or 30, h or 14
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(w); b:SetHeight(h)
    S:Backdrop(b, "card2", "border2")
    local knob = b:CreateTexture(nil, "ARTWORK")
    knob:SetTexture(WHITE)
    knob:SetWidth(h - 4); knob:SetHeight(h - 4)
    b.knob = knob
    function b:Refresh()
        local on = get() and true or false
        knob:ClearAllPoints()
        local c = on and S.C.accent or S.C.faint
        if on then
            knob:SetPoint("RIGHT", -2, 0)
            self:SetBackdropColor(c[1] * 0.3, c[2] * 0.3, c[3] * 0.3, 1)
            self:SetBackdropBorderColor(c[1], c[2], c[3], 0.9)
        else
            knob:SetPoint("LEFT", 2, 0)
            local k = S.C.card2
            self:SetBackdropColor(k[1], k[2], k[3], 1)
            self:SetBackdropBorderColor(S.C.border2[1], S.C.border2[2], S.C.border2[3], 1)
        end
        knob:SetVertexColor(c[1], c[2], c[3], 1)
    end
    b:SetScript("OnClick", function(self) set(not get()); self:Refresh() end)
    b:Refresh()
    return b
end

-------------------------------------------------------------------------------
-- Enlaces con el centro de control y el modo edición común
-------------------------------------------------------------------------------
-- Página de cada pieza en el centro de control (Nucleo/Paginas.lua las registra con estas claves)
local PAGE_OF = { buttonbag = "ui_buttonbag", chat = "ui_chat", qol = "ui_qol", tooltip = "ui_tooltip", swing = "ui_swing",
                  cdm = "ui_cdm", resource = "ui_cdm" }
P.Options = {
    Open = function(_, page)
        local key = type(page) == "string" and (PAGE_OF[page] or PAGE_OF[page:match("^(%a+)")] ) or "ui"
        if Cen and Cen.Open then Cen:Open("ui", key) end
    end,
    Hide = function() end,
    IsPreviewing = function() return false end,
}
P.EditMode = {
    Toggle = function(_, on) if addon.CUI and addon.CUI.SetEditMode then addon.CUI:SetEditMode(on ~= false) end end,
    RegisterMover = function() end,
    Snap = function() end,
}

-- Las piezas se apuntan aquí (P:Module(clave, tabla)) para recibir el modo edición
function P:Module(key, mod)
    P.modules[key] = mod
    return mod
end
