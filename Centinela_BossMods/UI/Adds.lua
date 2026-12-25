--[[
    Centinela Boss Mods - adds del encuentro bajo el marco del jefe
      * Los NPC de Data\Adds.lua (horrores, Val'kyr, bestias de sangre, mocos...) entran en cuanto actúan o reciben
        algo en el registro de combate (invocación incluida) y se quitan al morir. No hace falta que el encuentro se
        haya detectado: Valithria, por ejemplo, es amistosa y su inicio puede escaparse.
      * Automático: con un jefe en combate, también cualquier otro enemigo que alguien del grupo tenga en objetivo.
      * Vida: la real si alguien lo tiene en objetivo (o hay placa con AwesomeWotLK); si no, se descuenta el daño
        del registro desde la última lectura.
      * Enjambres (espíritus viles, ascuas...) en una sola fila con su número; Val'kyr solo mientras llevan a alguien.
      * Contador de cuántos lo tienen en objetivo (C.Objetivos); quiénes, al pasar el ratón por el número.
      * Van DENTRO de los marcos de jefe de Centinela UI: cada add es un marco igual que el del jefe y ocupa el
        siguiente hueco de la columna (el primero, si el jefe no tiene marco). Sus ajustes están con los de esos marcos.
      * Si los marcos de jefe son de otra interfaz (ElvUI...), filas compactas pegadas debajo.
    Las filas no se pueden pulsar: el juego no deja mostrar ni cambiar marcos de selección en combate.
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local A = { list = {}, order = {}, dead = {}, rows = {}, carry = {}, ended = {}, view = {} }
BM.Adds = A

local function db() return BM.db.adds end
local STALE, STALE_AUTO = 20, 8        -- segundos sin noticias (nadie lo mira ni sale en el registro) para quitarlo
local PRIO_AUTO = 9
local MAX_ROWS = 12
local ICON = "Interface\\Icons\\Ability_Creature_Cursed_02"
local cidOf, maxByCid = {}, {}
local serial = 0
local driver = CreateFrame("Frame")
driver:Hide()

-------------------------------------------------------------------------------
-- Lista
-------------------------------------------------------------------------------
local function CID(guid)
    local cid = cidOf[guid]
    if not cid then cid = C.GetCID(guid) or 0; cidOf[guid] = cid end
    return cid
end

local function Sort(a, b)
    if a.prio ~= b.prio then return a.prio < b.prio end
    return a.n < b.n
end

local function Seen(guid, name, now, auto)
    local a = A.list[guid]
    if not a then
        if A.dead[guid] then return nil end
        local cid = CID(guid)
        local info = BM.ADDS[cid]
        if not info and not auto then return nil end
        serial = serial + 1
        local isTable = type(info) == "table"
        a = { guid = guid, cid = cid, n = serial, prio = isTable and info[1] or info or PRIO_AUTO,
              stale = isTable and info[2] or (info and STALE) or STALE_AUTO }
        a.max = maxByCid[cid]
        a.hp = a.max
        A.list[guid] = a
        A.order[#A.order + 1] = a
        table.sort(A.order, Sort)
        driver:Show()
        for _, m in ipairs(C.activeMods) do if m.OnAddSeen then m:OnAddSeen(cid) end end
    end
    if name then a.name = name end
    a.last = now
    return a
end

local function Remove(guid, died)
    if died then A.dead[guid] = true end
    if not A.list[guid] then return end
    A.list[guid] = nil
    for i = #A.order, 1, -1 do if A.order[i].guid == guid then table.remove(A.order, i) end end
end

function A:Clear()
    A.carrying = false
    wipe(A.carry); wipe(A.ended); wipe(A.view)
    wipe(A.list); wipe(A.order); wipe(A.dead); wipe(cidOf); wipe(maxByCid)
end

-------------------------------------------------------------------------------
-- Val'kyr: solo las que llevan a un jugador
--   A.carry[guid] = nombre del que lleva;  A.ended[guid] = ya lo soltó (no vuelve a salir)
-------------------------------------------------------------------------------
local function UpdateCarriers()
    local any, free, hasCarrier = false, 0, false
    for _, a in ipairs(A.order) do if BM.ADDS_CARRIER[a.cid] then hasCarrier = true break end end
    if not hasCarrier then A.carrying = false return end
    local known = {}
    for guid, name in pairs(A.carry) do known[name] = guid end
    for _, u in ipairs(BM.groupUnits) do
        if UnitInVehicle(u) then
            any = true
            local name = UnitName(u)
            local pet = UnitGUID(C.PetUnit(u))
            if pet and BM.ADDS_CARRIER[CID(pet)] and name then A.carry[pet] = name; known[name] = pet end
            if not (name and known[name]) then free = free + 1 end       -- va en una Val'kyr, pero no se sabe en cuál
        end
    end
    for _, a in ipairs(A.order) do
        if BM.ADDS_CARRIER[a.cid] then
            local name = A.carry[a.guid]
            local unit = name and C.GroupUnitByName(name)
            if unit and UnitInVehicle(unit) then
                a.boarded = true
            elseif (name and a.boarded) or (A.carrying and not any) then
                A.ended[a.guid] = true                                   -- lo soltó, o acabó la oleada
            end
            -- heroico: con la mitad de la vida sueltan y se van
            if a.hp and a.max and a.max > 0 and a.hp / a.max <= 0.5 and not a.boarded
                and BM:GetDifficulty() and BM:GetDifficulty().heroic then A.ended[a.guid] = true end
            a.who = a.boarded and name or nil
            a.hidden = A.ended[a.guid] or not (a.boarded or free > 0)
        end
    end
    A.carrying = any
end

-------------------------------------------------------------------------------
-- Fuentes: registro de combate y unidades
-------------------------------------------------------------------------------
local DAMAGE = { SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true, RANGE_DAMAGE = true, DAMAGE_SHIELD = true, DAMAGE_SPLIT = true }
local HEAL = { SPELL_HEAL = true, SPELL_PERIODIC_HEAL = true }

local function OnLog(_, sub, srcGUID, srcName, _, dstGUID, dstName, _, p1, _, _, p4)
    if not A.inRaid and #C.activeMods == 0 then return end
    if not db().enabled then return end
    local now = GetTime()
    if dstGUID and (A.list[dstGUID] or BM.ADDS[CID(dstGUID)]) then
        if sub == "UNIT_DIED" or sub == "UNIT_DESTROYED" or sub == "PARTY_KILL" then Remove(dstGUID, true) return end
        local a = Seen(dstGUID, dstName, now)
        if a and a.hp and a.max then
            local amount = (sub == "SWING_DAMAGE" and p1) or (DAMAGE[sub] and p4) or (HEAL[sub] and p4 and -p4)
            if type(amount) == "number" then a.hp = math.max(1, math.min(a.max, a.hp - amount)) end
        end
    end
    if srcGUID and (A.list[srcGUID] or BM.ADDS[CID(srcGUID)]) then
        local cid = CID(srcGUID)
        if BM.ADDS_BURST[cid] and (sub == "SPELL_DAMAGE" or sub == "SPELL_MISSED") then Remove(srcGUID, true) return end
        if BM.ADDS_CARRIER[cid] then
            if sub == "SPELL_DAMAGE" or sub == "SPELL_PERIODIC_DAMAGE" or sub == "SPELL_MISSED" then
                A.ended[srcGUID] = true                  -- ataca (Succión de vida): ya está libre sobre el jefe
            elseif dstName and not (A.list[srcGUID] and A.list[srcGUID].boarded) and (sub == "SPELL_CAST_SUCCESS" or sub == "SPELL_AURA_APPLIED")
                and C.GroupUnitByName(dstName) then
                A.carry[srcGUID] = dstName               -- lo que lanza a un jugador antes de eso es el agarre
            end
        end
        Seen(srcGUID, srcName, now)
    end
end

-- Enemigo cualquiera del encuentro: criatura atacable, en combate y que no sea un jefe
local function IsAutoAdd(unit, cid)
    return cid ~= 0 and not C.DB.byCID[cid] and not C.DB.altByCID[cid]
        and not UnitPlayerControlled(unit) and UnitCanAttack("player", unit) and UnitAffectingCombat(unit)
end

local function ReadUnit(unit, now, auto)
    local guid = UnitGUID(unit)
    if not guid then return end
    local cid = CID(guid)
    local known = A.list[guid] or BM.ADDS[cid]
    if not known and not (auto and IsAutoAdd(unit, cid)) then return end
    if UnitIsDead(unit) then Remove(guid, true) return end
    -- un add de la lista que nadie ha tocado todavía (en reposo) no cuenta
    if not A.list[guid] and not UnitAffectingCombat(unit) then return end
    local a = Seen(guid, UnitName(unit), now, true)
    local max = UnitHealthMax(unit)
    if a and max and max > 0 then
        a.hp, a.max, a.unit = UnitHealth(unit), max, unit
        a.mark = GetRaidTargetIndex(unit)
        maxByCid[cid] = max
    end
end

local function Scan(now)
    local auto = db().auto and #C.activeMods > 0
    for _, u in ipairs(BM.SCAN_UNITS) do ReadUnit(u, now, auto and u ~= "mouseover") end
    for _, u in ipairs(BM.groupTargets) do ReadUnit(u, now, auto) end
    for _, u in ipairs(C.plateUnits or {}) do ReadUnit(u, now) end
    for i = #A.order, 1, -1 do
        local a = A.order[i]
        if now - a.last > a.stale then Remove(a.guid) end
    end
    UpdateCarriers()
end

-- Lo que se pinta: sin los ocultos y con los enjambres en una fila
local perCid, groups = {}, {}
local function View()
    wipe(A.view); wipe(perCid); wipe(groups)
    for _, a in ipairs(A.order) do if not a.hidden then perCid[a.cid] = (perCid[a.cid] or 0) + 1 end end
    for _, a in ipairs(A.order) do
        if not a.hidden then
            local together = perCid[a.cid] > 1 and (BM.ADDS_GROUP[a.cid] or (a.prio > 1 and perCid[a.cid] > 4))
            if not together then
                A.view[#A.view + 1] = a
            else
                local g = groups[a.cid]
                if not g then
                    g = { guid = "g" .. a.cid, cid = a.cid, guids = {}, sum = 0, known = 0 }
                    groups[a.cid] = g
                    A.view[#A.view + 1] = g
                end
                g.guids[#g.guids + 1] = a.guid
                g.base = g.base or a.name
                if a.unit and UnitGUID(a.unit) == a.guid then g.unit, g.unitGuid = a.unit, a.guid end
                if a.hp and a.max and a.max > 0 then g.sum = g.sum + a.hp / a.max; g.known = g.known + 1 end
            end
        end
    end
    for _, g in pairs(groups) do
        g.name = (g.base or "?") .. " |cffffd100x" .. #g.guids .. "|r"
        if g.known > 0 then g.hp, g.max = g.sum / g.known, 1 end          -- vida media
    end
    return A.view
end

local function CountOf(a)
    if a.fake then return a.fake end
    if not a.guids then return C.Objetivos:Count(a.guid) end
    local n = 0
    for _, g in ipairs(a.guids) do n = n + C.Objetivos:Count(g) end
    return n
end
local function IsMine(a, mine)
    if not mine then return false end
    if not a.guids then return a.guid == mine end
    for _, g in ipairs(a.guids) do if g == mine then return true end end
    return false
end

-------------------------------------------------------------------------------
-- Marco de jefe (el arte y las medidas de Centinela_UI/modules/unitframes/boss.lua)
-------------------------------------------------------------------------------
local BOSS_W, BOSS_H, BOSS_STEP = 232, 100, 70

-- La interfaz, si sus marcos de jefe están activos
function A:BossUI()
    local ui = _G.Centinela_UI
    local UF = ui and ui.UF
    if UF and UF.TEXTURES and UF.IsEnabled and UF.IsEnabled("boss") and _G.Boss1TargetFrame then return UF, ui end
end

local CounterEnter, CounterLeave

local function NewBossRow(i, UF)
    local T = UF.TEXTURES.targetStyle
    local r = CreateFrame("Frame", nil, A.frame)
    r:SetWidth(BOSS_W); r:SetHeight(BOSS_H)
    r:SetPoint("TOPRIGHT", A.frame, "TOPRIGHT", 0, -(i - 1) * BOSS_STEP)
    -- cada fila por encima de la anterior: los huecos transparentes se solapan
    local level = A.frame:GetFrameLevel() + 1 + (i - 1) * 5
    r:SetFrameLevel(level)
    local bg = r:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture(T.BACKGROUND); bg:SetPoint("TOPLEFT", 0, -8)
    r.face = r:CreateTexture(nil, "ARTWORK")
    r.face:SetWidth(56); r.face:SetHeight(56); r.face:SetPoint("TOPRIGHT", -47, -15)
    r.round = true

    r.bar = CreateFrame("StatusBar", nil, r)
    r.bar:SetFrameLevel(level + 1)
    r.bar:SetWidth(125); r.bar:SetHeight(20); r.bar:SetPoint("RIGHT", r.face, "LEFT", -1, 0)
    r.bar:SetStatusBarTexture(T.BAR_PREFIX .. "Health")
    r.bar:SetMinMaxValues(0, 1)
    r.power = CreateFrame("StatusBar", nil, r)
    r.power:SetFrameLevel(level + 1)
    r.power:SetWidth(132); r.power:SetHeight(9); r.power:SetPoint("RIGHT", r.face, "LEFT", 6.5, -16.5)
    r.power:SetStatusBarTexture(T.BAR_PREFIX .. "Mana")
    r.power:SetMinMaxValues(0, 1)

    local over = CreateFrame("Frame", nil, r)
    over:SetAllPoints(); over:SetFrameLevel(level + 2)
    r.border = over:CreateTexture(nil, "ARTWORK")
    r.border:SetTexture(T.BORDER); r.border:SetPoint("TOPLEFT", 0, -8)
    local c = UF.BOSS_COORDS and UF.BOSS_COORDS.targetStyle.elite
    if c then
        local ring = over:CreateTexture(nil, "OVERLAY")
        ring:SetTexture(T.BOSS); ring:SetTexCoord(c[1], c[2], c[3], c[4])
        ring:SetWidth(c[5]); ring:SetHeight(c[6]); ring:SetPoint("CENTER", r.face, "CENTER", c[7], c[8])
    end

    local top = CreateFrame("Frame", nil, r)
    top:SetAllPoints(); top:SetFrameLevel(level + 3)
    r.name = top:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.name:SetWidth(132); r.name:SetHeight(12); r.name:SetPoint("BOTTOM", r.bar, "TOP", 2, 3)
    r.pct = top:CreateFontString(nil, "OVERLAY")
    BM:SetFont(r.pct, 11, "OUTLINE"); r.pct:SetPoint("CENTER", r.bar, "CENTER")
    r.mark = top:CreateTexture(nil, "OVERLAY")
    r.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    r.mark:SetWidth(24); r.mark:SetHeight(24); r.mark:SetPoint("CENTER", r.face, "TOP", 0, 5)

    -- el mismo contador que llevan los marcos de jefe, a la izquierda de la vida
    r.count = CreateFrame("Frame", nil, r)
    r.count:SetFrameLevel(level + 4)
    r.count:SetWidth(40); r.count:SetHeight(18); r.count:SetPoint("RIGHT", r.bar, "LEFT", -5, 0)
    BM:Backdrop(r.count, 0.85)
    local icon = r.count:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\Ability_Hunter_SniperShot"); icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    icon:SetWidth(14); icon:SetHeight(14); icon:SetPoint("LEFT", 2, 0)
    r.count.text = r.count:CreateFontString(nil, "OVERLAY")
    BM:SetFont(r.count.text, 12, "OUTLINE"); r.count.text:SetPoint("LEFT", icon, "RIGHT", 3, 0)
    r.count:EnableMouse(true)
    r.count:SetScript("OnEnter", CounterEnter)
    r.count:SetScript("OnLeave", CounterLeave)
    r:Hide()
    A.rows[i] = r
    return r
end

local function StyleBoss(UF)
    local d = db()
    for i = 1, MAX_ROWS do
        local r = A.rows[i] or NewBossRow(i, UF)
        r.count.off = not d.counter
        if r.count.off then r.count:Hide() end
    end
end

-- Columna de jefes: detrás del último visible; si no hay ninguno, en el sitio del primero
local function PlaceBoss(UF)
    local after, slot
    for i = 4, 1, -1 do
        local f = _G["Boss" .. i .. "TargetFrame"]
        if f and f:IsVisible() then after = f break end
    end
    slot = after or _G.Boss1TargetFrame
    local rel = math.max(0.4, math.min(1.2, db().size or 0.85))
    local scale = 0.75 * ((UF.GetConfig("boss") or {}).scale or 1) * rel
    if A.placed == slot and A.placedAfter == after and A.placedScale == scale then return end
    A.placed, A.placedAfter, A.placedScale = slot, after, scale
    A.frame:SetScale(scale)
    A.frame:ClearAllPoints()
    -- centrado con el retrato del jefe (a 75 de su borde derecho), sea cual sea el tamaño
    local x = -75 * (1 - rel) / rel
    if after then A.frame:SetPoint("TOPRIGHT", slot, "BOTTOMRIGHT", x, 12)
    else A.frame:SetPoint("TOPRIGHT", slot, "TOPRIGHT", x, 0) end
end

-------------------------------------------------------------------------------
-- Filas compactas (marcos de jefe de otra interfaz)
-------------------------------------------------------------------------------
CounterEnter = function(self)
    local a = self.add
    if a and not a.fake then C.Objetivos:Tooltip(self, a.guids or a.guid, a.name) end
end
CounterLeave = function() GameTooltip:Hide() end

local function NewRow(i)
    local r = CreateFrame("Frame", nil, A.frame)
    BM:Backdrop(r, 0.85)
    r.face = r:CreateTexture(nil, "ARTWORK")
    r.face:SetPoint("TOPLEFT", 1, -1); r.face:SetPoint("BOTTOMLEFT", 1, 1)
    r.bar = CreateFrame("StatusBar", nil, r)
    r.bar:SetMinMaxValues(0, 1)
    r.name = r.bar:CreateFontString(nil, "OVERLAY")
    r.name:SetJustifyH("LEFT")
    r.pct = r.bar:CreateFontString(nil, "OVERLAY")
    r.pct:SetJustifyH("RIGHT"); r.pct:SetPoint("RIGHT", -3, 0)
    r.mark = r.bar:CreateTexture(nil, "OVERLAY")
    r.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    r.mark:SetPoint("CENTER", r.face, "TOPRIGHT", -3, -4)
    r.mark:SetWidth(13); r.mark:SetHeight(13)
    r.count = CreateFrame("Frame", nil, r)
    r.count:SetPoint("TOPRIGHT", -1, -1); r.count:SetPoint("BOTTOMRIGHT", -1, 1); r.count:SetWidth(24)
    r.count.text = r.count:CreateFontString(nil, "OVERLAY")
    r.count.text:SetPoint("CENTER")
    r.count:EnableMouse(true)
    r.count:SetScript("OnEnter", CounterEnter)
    r.count:SetScript("OnLeave", CounterLeave)
    r:Hide()
    A.rows[i] = r
    return r
end

local function Style()
    if not A.frame then return end
    if A.skin then StyleBoss(A.skin) return end
    local d = db()
    A.frame:SetScale(d.scale)
    A.frame:SetWidth(d.width); A.frame:SetHeight(d.height)
    A.anchor:SetWidth(d.width * d.scale); A.anchor:SetHeight((d.height + 2) * 4 * d.scale)
    for i = 1, MAX_ROWS do
        local r = A.rows[i] or NewRow(i)
        r:SetWidth(d.width); r:SetHeight(d.height)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", A.frame, "TOPLEFT", 0, -(i - 1) * (d.height + 2))
        r.face:SetWidth(d.height - 2)
        r.bar:ClearAllPoints()
        r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", d.height, -1)
        r.bar:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", d.counter and -26 or -1, 1)
        r.bar:SetStatusBarTexture(BM:BarTexture())
        BM:SetFont(r.name, d.fontSize, "OUTLINE"); BM:SetFont(r.pct, d.fontSize, "OUTLINE")
        BM:SetFont(r.count.text, d.fontSize + 1, "OUTLINE")
        r.name:ClearAllPoints()
        r.name:SetPoint("LEFT", 4, 0); r.name:SetPoint("RIGHT", r.pct, "LEFT", -3, 0)
        r.name:SetHeight(d.fontSize + 2)           -- un solo renglón
        r.count.off = not d.counter
        if d.counter then r.count:Show() else r.count:Hide() end
    end
end

-- Último marco de jefe visible (los del juego, que viste Centinela UI, o los de ElvUI)
local function BossFrame()
    for i = 4, 1, -1 do
        local f = _G["Boss" .. i .. "TargetFrame"]
        if f and f:IsVisible() then return f, 4 end        -- deja un hueco vacío debajo del retrato
        f = _G["ElvUF_Boss" .. i]
        if f and f:IsVisible() then return f, -6 end
    end
end

local function Place()
    if A.skin then PlaceBoss(A.skin) return end
    local boss, gap
    if db().attach and not A.sample then boss, gap = BossFrame() end
    local to = boss or A.anchor
    if A.placed == to then return end
    A.placed = to
    A.frame:ClearAllPoints()
    if boss then A.frame:SetPoint("TOPLEFT", boss, "BOTTOMLEFT", 2, gap)
    else A.frame:SetPoint("TOPLEFT", A.anchor, "TOPLEFT", 0, 0) end
end

local function Paint(list)
    local mine = UnitGUID("target")
    local shown = math.min(#list, db().max, MAX_ROWS)
    for i = 1, MAX_ROWS do
        local r, a = A.rows[i], i <= shown and list[i] or nil
        if not a then
            r:Hide(); r.faceOf = nil
        else
            if a.unit and UnitGUID(a.unit) == (a.unitGuid or a.guid) then
                SetPortraitTexture(r.face, a.unit)
                if r.round then r.face:SetTexCoord(0, 1, 0, 1) else r.face:SetTexCoord(0.12, 0.88, 0.12, 0.88) end
                r.faceOf = a.guid
            elseif r.faceOf ~= a.guid then
                if r.round then
                    SetPortraitToTexture(r.face, ICON); r.face:SetTexCoord(0, 1, 0, 1)
                else
                    r.face:SetTexture(ICON); r.face:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                end
                r.faceOf = a.guid
            end
            local p = (a.hp and a.max and a.max > 0) and a.hp / a.max or 1
            r.bar:SetValue(p)
            if r.round then
                -- su textura ya lleva el color, como en el marco del jefe
                r.bar:GetStatusBarTexture():SetTexCoord(0, p, 0, 1)
                local pw = 0
                if a.unit and UnitGUID(a.unit) == (a.unitGuid or a.guid) then
                    local most = UnitPowerMax(a.unit) or 0
                    if most > 0 then pw = UnitPower(a.unit) / most end
                end
                r.power:SetValue(pw)
                if pw > 0 then r.power:GetStatusBarTexture():SetTexCoord(0, pw, 0, 1) end
            elseif p > 0.5 then r.bar:SetStatusBarColor(0.62, 0.12, 0.08)
            elseif p > 0.25 then r.bar:SetStatusBarColor(0.8, 0.45, 0.1)
            else r.bar:SetStatusBarColor(0.9, 0.75, 0.15) end
            r.name:SetText(a.who and ((a.name or "?") .. ": |cffffd100" .. a.who .. "|r") or a.name or "?")
            r.pct:SetText(a.hp and string.format("%d%%", math.ceil(p * 100)) or "")
            if a.mark then SetRaidTargetIconTexture(r.mark, a.mark); r.mark:Show() else r.mark:Hide() end
            r.count.add = a
            r.count.text:SetText(C.Objetivos.Text(CountOf(a)))
            if r.round and not r.count.off then
                r.count:SetWidth(23 + r.count.text:GetStringWidth()); r.count:Show()
            end
            local b = BM.COLORS.bronze
            if r.round then
                if IsMine(a, mine) then r.border:SetVertexColor(1, 0.85, 0.3) else r.border:SetVertexColor(1, 1, 1) end
            elseif IsMine(a, mine) then r:SetBackdropBorderColor(1, 0.9, 0.3, 1)      -- tu objetivo
            else r:SetBackdropBorderColor(b[1], b[2], b[3], 0.7) end
            r:Show()
        end
    end
end

-------------------------------------------------------------------------------
-- Ciclo: despierta con un jefe en combate o con el primer add visto, y se duerme al acabar
-------------------------------------------------------------------------------
local acc, idle = 0, 0
local function Tick()
    if not A.frame then return end
    if A.sample then
        Place(); Paint(A.sample); A.frame:Show()
        return
    end
    local fighting = C:IsGroupInCombat()
    idle = fighting and 0 or idle + 1
    if not db().enabled or not BM.db.enabled or (idle >= 10 and #C.activeMods == 0) then     -- 2 s sin nadie en combate
        idle = 0
        A:Clear()
        A.frame:Hide(); driver:Hide()
        return
    end
    Scan(GetTime())
    local view = View()
    if #view == 0 then A.frame:Hide() return end
    Place()
    Paint(view)
    A.frame:Show()
end
driver:SetScript("OnUpdate", function(_, el)
    acc = acc + el
    if acc < 0.2 then return end
    acc = 0
    local ok, err = pcall(Tick)
    if not ok then driver:Hide(); geterrorhandler()(err) end
end)

-- Al entrar en el mundo ya se sabe de quién son los marcos de jefe
local function Build()
    if A.frame then return end
    local holder = BM:Holder("bossmods")
    A.skin = A:BossUI()
    A.frame = CreateFrame("Frame", nil, A.skin and UIParent or holder)
    if A.skin then
        A.frame:SetWidth(BOSS_W); A.frame:SetHeight(BOSS_H)
    else
        A.anchor = CreateFrame("Frame", "CentinelaBMAdds", holder)
        A.anchor:SetWidth(170); A.anchor:SetHeight(96)
        BM:Movable(A.anchor, L.ADDS_TITLE, "adds", { "TOPRIGHT", "TOPRIGHT", -320, -270 })
    end
    A.frame:Hide()
    Style()
end

local function CheckZone()
    Build()
    local inside, kind = IsInInstance()
    A.inRaid = inside and kind == "raid" or false
    A:Clear()
end

-------------------------------------------------------------------------------
-- Ejemplo (botón de prueba y modo edición)
-------------------------------------------------------------------------------
local function Sample()
    return {
        { fake = 11, guid = "s1", name = L.ADDS_SAMPLE_VALKYR, who = "Jaina", hp = 72, max = 100, mark = 8 },
        { fake = 6, guid = "s2", name = L.ADDS_SAMPLE_VALKYR, who = "Thrall", hp = 41, max = 100, mark = 7 },
        { fake = 2, guid = "s3", name = L.ADDS_SAMPLE_HORROR, hp = 18, max = 100 },
        { fake = 1, guid = "s4", name = L.ADDS_SAMPLE_SPIRIT .. " |cffffd100x8|r", hp = 90, max = 100 },
    }
end
function A:SetSample(on)
    if not A.frame then return end
    A.sample = on and Sample() or nil
    A.placed = nil
    if not on then A.frame:Hide() end
    driver:Show()
end
function A:Test()
    A:SetSample(true)
    BM:UnscheduleOwner(A)
    BM:Schedule(10, function() if not BM.unlocked then A:SetSample(false) end end, A)
end

function A:Init()
    if A.started then return end
    A.started = true
    BM:OnLog("*", OnLog)
    BM:On("PLAYER_ENTERING_WORLD", CheckZone)
    C:Listen("CENTINELA_ENCOUNTER_START", function() if db().enabled then driver:Show() end end, A)
    C:Listen("CENTINELA_EDITMODE", function(active) A:SetSample(active and db().enabled) end, A)
    BM:OnApply(function() Style(); A.placed = nil end)
end
