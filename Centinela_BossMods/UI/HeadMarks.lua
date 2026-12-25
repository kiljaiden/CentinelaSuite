--[[
    Centinela Boss Mods - circulos sobre la cabeza (de la 5.0, mejorados)
    Un circulo con icono, temporizador y etiqueta encima de la placa de nombre de un jugador marcado (Baliza de
    Escarcha, Combustion, Peste necrotica...).
      * Con AwesomeWotLK (C_NamePlate) se sigue la placa por su unidad; sin el, se buscan las placas por el nombre.
      * Las placas amistosas se encienden mientras haya marcas ("autoPlates") y se dejan como estaban.
      * Jugador sin placa visible -> fila de reserva movible, con su nombre debajo.
      * Uno por hechizo y jugador: si dos fuentes marcan el mismo hechizo, gana la del modulo del jefe
        (HeadMarks:Set propio, sabe lado/color) frente a la automatica (mod:Circle) o la de otro complemento.
      * El interruptor «Circulo» de cada habilidad vive en la pagina del jefe; la pagina «Circulos» solo el aspecto.

    API (igual que la 5.0):
        C.HeadMarks:RegisterSource(clave, { label = function() end, icon = id, default = true })
        C.HeadMarks:Set(fuente, nombre, { icon =, color = {r,g,b}, duration =, expires =, keep =, label =, stacks =, sub = })
        C.HeadMarks:Remove(fuente, nombre, sub)   C.HeadMarks:Clear(fuente)
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local HM = { sources = {}, sourceList = {}, marks = {}, plates = {} }
BM.HeadMarks = HM
C.HeadMarks = HM      -- los modulos de jefe usan C.HeadMarks

local function db() return BM.db.headmarks end

-------------------------------------------------------------------------------
-- Fuentes
-------------------------------------------------------------------------------
function HM:RegisterSource(key, def)
    def.boss = def.boss or C.lastModId
    if HM.sources[key] then return HM.sources[key] end
    def.key = key
    HM.sources[key] = def
    HM.sourceList[#HM.sourceList + 1] = def
    return def
end

-- Fuente encendida: las automaticas (mod:Circle) siguen el interruptor de su habilidad; las demas su ajuste
function HM:IsSourceEnabled(key)
    if not BM.db or not BM.db.enabled or not db().enabled then return false end
    local def = HM.sources[key]
    if def and def.circle then return def.circle.mod:CircleOn(def.circle.spellId) end
    local v = db().sources[key]
    if v == nil then v = not (def and def.default == false) end
    return v and true or false
end
function HM:SetSourceEnabled(key, on) db().sources[key] = on and true or false; HM:Wake() end

-- Fuentes de un jefe cuyo icono es esa habilidad (para la ficha de la habilidad)
function HM:SourcesFor(modId, abKey)
    local list = {}
    for _, def in ipairs(HM.sourceList) do
        if def.boss == modId and def.icon and BM.SpellKey(def.icon) == abKey then list[#list + 1] = def end
    end
    return list
end

-------------------------------------------------------------------------------
-- Marcas
-------------------------------------------------------------------------------
function HM:Set(source, name, opts)
    if not name or name == "" or not HM:IsSourceEnabled(source) then return end
    if db().onlyMe and name ~= UnitName("player") then return end
    opts = opts or {}
    local byName = HM.marks[name]
    if not byName then byName = {}; HM.marks[name] = byName end
    local now = GetTime()
    local slot = opts.sub and (source .. ":" .. opts.sub) or source
    local m = byName[slot] or {}
    byName[slot] = m
    m.source, m.name = source, name
    m.icon = opts.icon or m.icon
    m.color = opts.color or m.color or { 1, 0.3, 0.3 }
    m.label, m.labelColor, m.stacks = opts.label, opts.labelColor, opts.stacks
    m.auto = opts.auto or (HM.sources[source] and HM.sources[source].auto) or false
    if opts.expires then
        m.expires, m.duration = opts.expires, opts.duration or math.max(0.1, opts.expires - now)
    elseif opts.duration then
        m.expires, m.duration = now + opts.duration, opts.duration
    else
        m.expires, m.duration = now + (opts.keep or 30), nil
    end
    m.start = m.expires - (m.duration or 0)
    HM:Wake()
    if HM.Note and not (m.noted and now - m.noted < 5) then m.noted = now; HM.Note(source, name) end
    BM:Fire("CENTINELA_HEADMARK", source, name, type(m.icon) == "number" and m.icon or nil)
end

function HM:Remove(source, name, sub)
    local byName = name and HM.marks[name]
    local slot = sub and (source .. ":" .. sub) or source
    if not byName or not byName[slot] then return end
    byName[slot] = nil
    if not next(byName) then HM.marks[name] = nil end
    BM:Fire("CENTINELA_HEADMARK", source, name, nil)
end

function HM:Clear(source)
    for name, byName in pairs(HM.marks) do
        if source then
            for slot, m in pairs(byName) do if m.source == source then byName[slot] = nil end end
        end
        if not source or not next(byName) then HM.marks[name] = nil end
    end
end

function HM:HasSpellOn(name, spellName)
    local byName = name and HM.marks[name]
    if not byName then return false end
    local now = GetTime()
    for _, m in pairs(byName) do
        if m.expires > now and (m.label == spellName or (type(m.icon) == "number" and GetSpellInfo(m.icon) == spellName)) then return true end
    end
    return false
end

-------------------------------------------------------------------------------
-- Placas
-------------------------------------------------------------------------------
local awesome = type(C_NamePlate) == "table" and C_NamePlate.GetNamePlateForUnit ~= nil

local function OnPlateAdded(_, unit)
    if not unit then return end
    local name = UnitName(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if not (name and plate) then return end
    for other, p in pairs(HM.plates) do
        if other ~= name and (p.unit == unit or p.plate == plate) then HM.plates[other] = nil end
    end
    HM.plates[name] = { plate = plate, unit = unit }
end
local function OnPlateRemoved(_, unit)
    for name, p in pairs(HM.plates) do if p.unit == unit then HM.plates[name] = nil end end
end

local classicPlates, lastChildren = {}, 0
local function IsClassicPlate(f)
    if f:GetName() or not f.GetRegions then return false end
    local r = f:GetRegions()
    local tex = r and r.GetTexture and r:GetTexture()
    return tex ~= nil and (tex:find("UI%-TargetingFrame%-Flash") ~= nil or tex:find("Nameplate") ~= nil)
end
local function PlateName(f)
    for i = 1, select("#", f:GetRegions()) do
        local r = select(i, f:GetRegions())
        if r and r.GetObjectType and r:GetObjectType() == "FontString" then
            local t = r:GetText()
            if t and t ~= "" and not t:match("^%d+$") and not t:match("^%?%?$") then return t end
        end
    end
end
local function ScanClassic()
    local n = WorldFrame:GetNumChildren()
    if n ~= lastChildren then
        lastChildren = n
        for i = 1, n do
            local f = select(i, WorldFrame:GetChildren())
            if not classicPlates[f] and IsClassicPlate(f) then classicPlates[f] = true end
        end
    end
    wipe(HM.plates)
    for f in pairs(classicPlates) do
        if f:IsShown() then
            local name = PlateName(f)
            if name then HM.plates[name] = { plate = f } end
        end
    end
end

function HM:PlateFor(name)
    if awesome then      -- la del cliente por su unidad de grupo: no depende de haber visto nacer la placa
        local unit = C.GroupUnitByName(name)
        local plate = unit and C_NamePlate.GetNamePlateForUnit(unit)
        if plate and plate:IsVisible() then return plate end
    end
    local p = HM.plates[name]
    if p and p.plate and p.plate:IsVisible() then return p.plate end
end

local platesForced = false
local function SetFriendPlates(on)
    if InCombatLockdown() and not on then return end
    if on then
        if GetCVar("nameplateShowFriends") == "1" then return end
        pcall(SetCVar, "nameplateShowFriends", "1")
        if GetCVar("nameplateShowFriends") == "1" then platesForced = true; BM.global.platesForced = true end
    elseif platesForced then
        platesForced = false; BM.global.platesForced = nil
        pcall(SetCVar, "nameplateShowFriends", "0")
    end
end
-- Con Wargames Plater las placas aliadas se encienden justo ANTES de entrar en combate (dentro puede que el juego no
-- deje) y Plater solo enseña las de quien lleva marca: ni llegan tarde ni llenan la pantalla.
local function BeforeCombat()
    if not (WargamesPlater and BM.db.enabled and db().enabled and db().autoPlates) then return end
    local _, kind = IsInInstance()
    if kind == "raid" then SetFriendPlates(true) end
end
function HM:HidesFriend(name) return platesForced and not HM.marks[name or ""] end

-- Ultimas marcas de verdad (no las de prueba): sirve para saber por que un circulo no salio. /cen circulos
local function Note(source, name)
    BM:Schedule(0.4, function()
        local log = BM.global.circulos or {}; BM.global.circulos = log
        table.insert(log, 1, { t = date("%d/%m %H:%M:%S"), fuente = source, quien = name, placa = HM:PlateFor(name) and true or false,
            aliadas = GetCVar("nameplateShowFriends"), forzadas = platesForced, combate = InCombatLockdown() and true or false })
        for i = #log, 31, -1 do log[i] = nil end
    end, HM)
end
HM.Note = Note
function HM:Report()
    local n, con = 0, 0
    for _, u in ipairs(BM.groupUnits) do n = n + 1; if HM:PlateFor(UnitName(u) or "") then con = con + 1 end end
    BM:Print(string.format("Círculos: %s · AwesomeWotlk: %s · Plater: %s · placas aliadas: %s · del grupo con placa a la vista: %d de %d",
        db().enabled and "encendidos" or "APAGADOS", awesome and "sí" or "no", WargamesPlater and "sí" or "no",
        GetCVar("nameplateShowFriends") == "1" and "encendidas" or "apagadas", con, n))
    local off = {}
    for _, def in ipairs(HM.sourceList) do
        if def.boss == "ICC_LichKing" and not def.auto and not HM:IsSourceEnabled(def.key) and def.default ~= false then
            off[#off + 1] = def.label and def.label() or def.key
        end
    end
    if db().onlyMe then BM:Print("Ojo: está puesto «solo a mí», así que no verás los círculos de los demás.") end
    if #off > 0 then BM:Print("Círculos del Rey Exánime apagados en su página: " .. table.concat(off, ", ") .. ".") end
    for i, e in ipairs(BM.global.circulos or {}) do
        if i > 8 then break end
        BM:Print(string.format("%s  %s en %s: %s", e.t, e.fuente, e.quien, e.placa and "sobre su cabeza" or "sin placa a la vista, en la fila"))
    end
    HM:Test()
end

-------------------------------------------------------------------------------
-- Estilos del circulo
-------------------------------------------------------------------------------
local M = BM.MEDIA
HM.SKINS = {
    forever = { back = M .. "circle", ring = M .. "forever_ring", ringScale = 1.22, icon = 0.8, noTint = true, tintGlow = true },
    classic = { back = M .. "circle", ring = M .. "ring", ringScale = 1, icon = 0.86 },
    hex     = { back = M .. "hex_fill", ring = M .. "hex", ringScale = 1.2, icon = 0.62 },
    diamond = { back = M .. "diamond_fill", ring = M .. "diamond_ring", ringScale = 1.15, icon = 0.5 },
    rune    = { back = M .. "circle", ring = M .. "rune_ring", ringScale = 1.3, icon = 0.78, spin = 0.9 },
    target  = { back = M .. "circle", ring = M .. "target_ring", ringScale = 1.25, icon = 0.7, beat = true },
    dragon  = { back = M .. "circle", ring = M .. "ring_dragon", ringScale = 1.35, icon = 0.84, noTint = true },
}
HM.SKIN_ORDER = { "forever", "classic", "hex", "diamond", "rune", "target", "dragon" }
HM.FONTS = {
    { key = "default", file = nil },
    { key = "friz", file = "Fonts\\FRIZQT__.TTF" },
    { key = "arial", file = "Fonts\\ARIALN.TTF" },
    { key = "morpheus", file = "Fonts\\MORPHEUS.TTF" },
    { key = "skurri", file = "Fonts\\skurri.ttf" },
}
local function FontFile()
    local k = db().font
    for _, f in ipairs(HM.FONTS) do if f.key == k and f.file then return f.file end end
    return BM:Font()
end
function HM:SkinOf() return HM.SKINS[db().skin] or HM.SKINS.forever end

-- Giro de una textura (SetTexCoord con rotacion)
local function Rotate(tex, angle)
    local s, c = math.sin(angle), math.cos(angle)
    local function P(x, y) return 0.5 + (x - 0.5) * c - (y - 0.5) * s, 0.5 + (x - 0.5) * s + (y - 0.5) * c end
    local ulx, uly = P(0, 0); local llx, lly = P(0, 1); local urx, ury = P(1, 0); local lrx, lry = P(1, 1)
    tex:SetTexCoord(ulx, uly, llx, lly, urx, ury, lrx, lry)
end

local function NewCircle()
    local f = CreateFrame("Frame", nil, BM:Holder("bossmods"))
    f:SetFrameStrata("MEDIUM")
    f.glow = f:CreateTexture(nil, "BACKGROUND")
    f.glow:SetTexture(M .. "glow"); f.glow:SetBlendMode("ADD")
    f.back = f:CreateTexture(nil, "BORDER")
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.cd = CreateFrame("Cooldown", nil, f)
    f.over = CreateFrame("Frame", nil, f)
    f.over:SetAllPoints()
    f.ring = f.over:CreateTexture(nil, "OVERLAY")
    f.timer = f.over:CreateFontString(nil, "OVERLAY")
    f.label = f.over:CreateFontString(nil, "OVERLAY")
    f.stacks = f.over:CreateFontString(nil, "OVERLAY")
    f.name = f.over:CreateFontString(nil, "OVERLAY")
    f:Hide()
    return f
end

local function StyleCircle(f, d)
    local s = d.size
    local sk = HM:SkinOf()
    f.skin = sk
    f.back:SetTexture(sk.back)
    f.ring:SetTexture(sk.ring); f.ring:SetTexCoord(0, 1, 0, 1)
    f:SetWidth(s); f:SetHeight(s)
    f:SetScale(d.scale); f:SetAlpha(d.alpha)
    f.cd:SetFrameLevel(f:GetFrameLevel() + 1)
    f.over:SetFrameLevel(f:GetFrameLevel() + 3)
    f.glow:ClearAllPoints(); f.glow:SetWidth(s * 1.6); f.glow:SetHeight(s * 1.6); f.glow:SetPoint("CENTER")
    f.back:ClearAllPoints(); f.back:SetAllPoints(); f.back:SetVertexColor(0, 0, 0, d.bgAlpha)
    f.icon:ClearAllPoints(); f.icon:SetWidth(s * sk.icon); f.icon:SetHeight(s * sk.icon); f.icon:SetPoint("CENTER")
    f.cd:ClearAllPoints(); f.cd:SetWidth(s * sk.icon * 0.8); f.cd:SetHeight(s * sk.icon * 0.8); f.cd:SetPoint("CENTER")
    f.ring:ClearAllPoints(); f.ring:SetWidth(s * sk.ringScale); f.ring:SetHeight(s * sk.ringScale); f.ring:SetPoint("CENTER")
    f.ringSize = s * sk.ringScale
    local font, ol = FontFile(), d.outline
    f.timer:SetFont(font, d.timerSize, ol); f.timer:ClearAllPoints(); f.timer:SetPoint("CENTER")
    f.label:SetFont(font, d.labelSize, ol); f.label:ClearAllPoints(); f.label:SetPoint("BOTTOM", f, "TOP", 0, 2)
    f.stacks:SetFont(font, math.max(8, math.floor(d.timerSize * 0.75)), ol)
    f.stacks:ClearAllPoints(); f.stacks:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 2, -2)
    f.name:SetFont(font, d.labelSize, ol); f.name:ClearAllPoints(); f.name:SetPoint("TOP", f, "BOTTOM", 0, -2)
    if d.showIcon then f.icon:Show() else f.icon:Hide() end
    if d.ring then f.ring:Show() else f.ring:Hide() end
    if d.glow then f.glow:Show() else f.glow:Hide() end
    if d.swirl then f.cd:Show() else f.cd:Hide() end
    if d.showTimer then f.timer:Show() else f.timer:Hide() end
    f.styledFor = HM.styleVersion
end

local function ClassRGB(name)
    local _, class = UnitClass(name)
    local c = class and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end
HM.ClassRGB = ClassRGB

local function FillCircle(f, m, d, now, showName)
    if f.mark ~= m or f.markStart ~= m.start then
        f.mark, f.markStart = m, m.start
        local icon = m.icon and (type(m.icon) == "number" and C.SpellIcon(m.icon) or m.icon) or nil
        if icon and SetPortraitToTexture and d.roundIcon then
            if not pcall(SetPortraitToTexture, f.icon, icon) then f.icon:SetTexture(icon) end
            f.icon:SetTexCoord(0, 1, 0, 1)
        else
            f.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        if m.duration and f.cd.SetCooldown then f.cd:SetCooldown(m.start, m.duration) end
        local c = d.useMarkColors and m.color or d.color
        if f.skin and f.skin.noTint then f.ring:SetVertexColor(1, 1, 1, 1) else f.ring:SetVertexColor(c[1], c[2], c[3], 1) end
        f.glow:SetVertexColor(c[1], c[2], c[3], 0.7)
        local lc = m.labelColor or c
        f.label:SetTextColor(lc[1], lc[2], lc[3])
        f.label:SetText(m.label or "")
    end
    if d.showLabel and m.label then f.label:Show() else f.label:Hide() end
    f.stacks:SetText((m.stacks and m.stacks > 1) and m.stacks or "")
    local rem = m.expires - now
    if d.showTimer and m.duration then
        f.timer:SetText(rem < 10 and string.format("%.1f", rem) or tostring(math.floor(rem + 0.5)))
    else
        f.timer:SetText("")
    end
    if showName then
        f.name:SetTextColor(ClassRGB(m.name)); f.name:SetText(m.name); f.name:Show()
    else
        f.name:Hide()
    end
    local sk = f.skin
    if sk and sk.spin then Rotate(f.ring, now * sk.spin) end
    if sk and sk.beat and f.ringSize then
        local z = f.ringSize * (1 + 0.07 * math.sin(now * 5))
        f.ring:SetWidth(z); f.ring:SetHeight(z)
    end
    if d.pulse and m.duration and rem < d.pulseTime then
        local a = 0.55 + 0.45 * math.abs(math.sin(now * 6))
        f.glow:SetAlpha(a); f.ring:SetAlpha(a)
    else
        f.glow:SetAlpha(1); f.ring:SetAlpha(1)
    end
end

local pool, used = {}, {}
local function Acquire()
    local f = table.remove(pool) or NewCircle()
    used[#used + 1] = f
    return f
end
local function ReleaseAll()
    for i = #used, 1, -1 do
        local f = used[i]
        f:Hide(); f:ClearAllPoints(); f.mark = nil
        pool[#pool + 1] = f
        used[i] = nil
    end
end

local function SpellOf(m)
    if type(m.icon) == "number" then return GetSpellInfo(m.icon) or m.label or tostring(m.icon) end
    return m.label or m.icon or m.source
end
HM.SpellOf = SpellOf
-- Gana el modulo del jefe (marca propia) a la automatica; entre iguales, la que dura mas
local function Better(a, b)
    if (a.auto and true or false) ~= (b.auto and true or false) then return not a.auto end
    return a.expires > b.expires
end
local function Sorted(byName)
    local best, list = {}, {}
    for _, m in pairs(byName) do
        local k = SpellOf(m)
        if not best[k] or Better(m, best[k]) then best[k] = m end
    end
    for _, m in pairs(best) do list[#list + 1] = m end
    table.sort(list, function(a, b) return a.expires < b.expires end)
    return list
end

local fallback
local sampleUntil = 0
local function Render()
    local d = db()
    ReleaseAll()
    local now = GetTime()
    for name, byName in pairs(HM.marks) do
        for slot, m in pairs(byName) do if now >= m.expires then byName[slot] = nil end end
        if not next(byName) then HM.marks[name] = nil end
    end
    local any = next(HM.marks) ~= nil
    if not d.enabled or not BM.db.enabled then fallback:Hide() return false end
    if d.autoPlates then SetFriendPlates(any) end
    if not awesome and any then ScanClassic() end
    local spare = {}
    for name, byName in pairs(HM.marks) do
        local plate = HM:PlateFor(name)
        local list = Sorted(byName)
        if plate then
            local n = math.min(#list, d.maxPerPlayer)
            local step = d.size * d.scale + 4
            for i = 1, n do
                local f = Acquire()
                if f.styledFor ~= HM.styleVersion then StyleCircle(f, d) end
                local x = ((i - 1) - (n - 1) / 2) * step / d.scale
                f:SetPoint("BOTTOM", plate, "TOP", x, d.yOffset / d.scale)
                FillCircle(f, list[i], d, now, false)
                f:Show()
            end
        elseif d.fallback then
            spare[#spare + 1] = list[1]
        end
    end
    local unlocked = BM.unlocked
    if #spare > 0 or unlocked then
        table.sort(spare, function(a, b) return a.expires < b.expires end)
        local step = d.size + d.spacing
        for i, m in ipairs(spare) do
            if i > d.maxFallback then break end
            local f = Acquire()
            if f.styledFor ~= HM.styleVersion then StyleCircle(f, d) end
            f:SetPoint("TOPLEFT", fallback, "TOPLEFT", (i - 1) * step, 0)
            FillCircle(f, m, d, now, true)
            f:Show()
        end
        fallback:Show()
    else
        fallback:Hide()
    end
    fallback:SetWidth(math.max(d.size, math.min(#spare, d.maxFallback) * (d.size + d.spacing)))
    fallback:SetHeight(d.size)
    fallback:SetScale(d.scale)
    return any or now < sampleUntil
end

local driver = CreateFrame("Frame")
driver:Hide()
local acc = 0
driver:SetScript("OnUpdate", function(self, el)
    acc = acc + el
    if acc < 0.05 then return end
    acc = 0
    if not BM.db then return end
    if not Render() then
        ReleaseAll()
        if not BM.unlocked then fallback:Hide(); self:Hide() end
    end
end)

function HM:Wake() if fallback then driver:Show() end end
function HM:ApplySettings() HM.styleVersion = (HM.styleVersion or 0) + 1; HM:Wake() end

function HM:Test()
    local names = { UnitName("player") }
    for _, u in ipairs(BM.groupUnits) do
        local n = UnitName(u)
        if n and n ~= names[1] and #names < 3 then names[#names + 1] = n end
    end
    if #names < 3 then names[#names + 1] = "Jaina"; names[#names + 1] = "Thrall" end
    local demo = {
        { icon = 70126, color = { 0.33, 0.67, 1 }, label = C.SpellName(70126), duration = 7 },
        { icon = 74562, color = { 1, 0.45, 0.1 }, label = C.SpellName(74562), duration = 12 },
        { icon = 70447, color = { 0.3, 1, 0.3 }, label = C.SpellName(70447), duration = 10, stacks = 3 },
    }
    local now = GetTime()
    for i, n in ipairs(names) do
        local o = demo[i]
        if o then
            local byName = HM.marks[n] or {}
            HM.marks[n] = byName
            byName.test = { source = "test", name = n, icon = o.icon, color = o.color, label = o.label, stacks = o.stacks,
                            duration = o.duration, expires = now + o.duration, start = now }
        end
    end
    sampleUntil = now + 12
    HM:Wake()
end

function HM:Init()
    fallback = CreateFrame("Frame", "CentinelaBMHeadMarks", BM:Holder("bossmods"))
    fallback:SetWidth(db().size); fallback:SetHeight(db().size)
    fallback.bg = fallback:CreateTexture(nil, "BACKGROUND")
    fallback.bg:SetAllPoints(); fallback.bg:SetTexture(0.78, 0.64, 0.35, 0.3)
    fallback.text = fallback:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fallback.text:SetPoint("BOTTOM", fallback, "TOP", 0, 2); fallback.text:SetText(L.ANCHOR_HEADMARKS)
    fallback.bg:Hide(); fallback.text:Hide()
    BM:Movable(fallback, L.ANCHOR_HEADMARKS, "headmarks", { "CENTER", "CENTER", 0, 160 })
    fallback:Hide()
    if awesome then
        BM:On("NAME_PLATE_UNIT_ADDED", OnPlateAdded)
        BM:On("NAME_PLATE_UNIT_REMOVED", OnPlateRemoved)
        if C_NamePlate.GetNamePlates then
            for _, plate in pairs(C_NamePlate.GetNamePlates() or {}) do
                local unit = plate.namePlateUnitToken or plate.unit
                if unit then OnPlateAdded(nil, unit) end
            end
        end
    end
    if BM.global.platesForced then platesForced = true; if not InCombatLockdown() then SetFriendPlates(false) end end   -- quedaron encendidas por un /reload
    if WargamesPlater then
        WargamesPlater.OcultaAliado = function(name) return HM:HidesFriend(name) end
        WargamesPlater.CirculosActivos = function()
            return BM.db.enabled and db().enabled and db().autoPlates and select(2, IsInInstance()) == "raid"
        end
    end
    BM:On("PLAYER_REGEN_DISABLED", BeforeCombat)
    BM:On("PLAYER_REGEN_ENABLED", function()
        BM:Schedule(3, function()
            if #C.activeMods == 0 and not UnitAffectingCombat("player") then
                HM:Clear(nil)
                SetFriendPlates(false)
            end
        end, HM)
    end)
    BM:OnApply(function() HM:ApplySettings() end)
    HM:ApplySettings()
end

function HM:ShowAnchor(on)
    if not fallback then return end
    if on then fallback.bg:Show(); fallback.text:Show() else fallback.bg:Hide(); fallback.text:Hide() end
    HM:Wake()
end
HM.HasAwesome = function() return awesome end
