--[[
    Centinela Boss Mods - Ventana de banda / mazmorra (ideas de Angry Keystones adaptadas a 3.3.5; codigo propio)

    Mazmorra: tiempo desde la entrada; jefes con su parcial y la diferencia con tu mejor pasada (verde/rojo);
              muertes (desglose por jugador al pasar el raton); bichos eliminados.
    Banda:    secciones de C.Secciones (Data\Secciones.lua) con su jefe final. Por seccion: estado (pendiente / en
              curso / hecha), tiempo, parcial de cada jefe contra tu mejor marca, wipes por jefe. Arriba: tiempo total,
              jefes X/Y, wipes y muertes.
    Se guarda por instancia + dificultad ("ICC|h25") y por ID de banda (GetSavedInstanceInfo): si vuelves otro dia con
    el mismo bloqueo, la pasada sigue. Record con marca y sonido, anuncio opcional del resumen, historial de 10
    pasadas por instancia y modo compacto (solo la seccion actual).
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L
local band = bit.band

local V = { rows = {} }
BM.Ventana = V

local function db() return BM.db.ventana end
local function store() return BM.global.ventana end

local COL = {
    pending = { 0.55, 0.52, 0.47 }, current = { 1, 0.65, 0.2 }, done = { 0.35, 0.9, 0.4 },
    good = "|cff55ff55", bad = "|cffff5544", dim = "|cff8c857a", gold = "|cffffd100",
}

local function Clock(sec, hours)
    sec = math.max(0, math.floor(sec or 0))
    if hours or sec >= 3600 then return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60) end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
local function Delta(sec)
    if not sec then return "" end
    local s = math.floor(math.abs(sec) + 0.5)
    local txt = (sec < 0 and "-" or "+") .. (s >= 60 and string.format("%d:%02d", math.floor(s / 60), s % 60) or (s .. "s"))
    return (sec <= 0 and COL.good or COL.bad) .. txt .. "|r"
end
V.Clock, V.Delta = Clock, Delta

-------------------------------------------------------------------------------
-- Secciones de una instancia (o una sola con todos sus jefes, si faltan datos)
-------------------------------------------------------------------------------
function V:Layout(instKey)
    local data = C.Secciones and C.Secciones[instKey]
    local inst = C.DB.instances[instKey]
    if data and data.secciones and #data.secciones > 0 then
        return data.secciones, data.tipo or (inst and inst.type) or "raid", data.name
    end
    if not inst then return {}, "party" end
    local jefes = {}
    for _, b in ipairs(inst.bosses) do if not b.trash then jefes[#jefes + 1] = b.id end end
    return { { key = "all", name = C:Loc(inst.name), jefes = jefes, final = jefes[#jefes] } }, inst.type, nil
end

local function SectionOf(instKey, bossId, mod)
    local secs = V:Layout(instKey)
    if mod and mod.sectionKey then
        for _, s in ipairs(secs) do if s.key == mod.sectionKey then return s end end
    end
    for _, s in ipairs(secs) do
        for _, id in ipairs(s.jefes or {}) do if id == bossId then return s end end
    end
end

-------------------------------------------------------------------------------
-- Pasada
-------------------------------------------------------------------------------
local run, segStart, base

function V:Elapsed(r)
    r = r or run
    if not r then return 0 end
    if r.total then return r.total end
    return (r.acc or 0) + ((r == run and segStart) and (GetTime() - segStart) or 0)
end

local function Commit()
    if run and segStart then
        local now = GetTime()
        run.acc = (run.acc or 0) + (now - segStart)
        segStart = now
        run.lastSeen = time()
    end
end

local function Counts(r)
    local secs = V:Layout(r.inst)
    local total, killed, wipes = 0, 0, 0
    for _, s in ipairs(secs) do
        for _, id in ipairs(s.jefes or {}) do
            total = total + 1
            if r.kills[id] then killed = killed + 1 end
        end
    end
    for _, n in pairs(r.wipes) do wipes = wipes + n end
    return killed, total, wipes
end

local function Record() return store().records[base] end

local function Archive(r)
    if not r or r.archived then return end
    local killed, total, wipes = Counts(r)
    if killed == 0 then return end
    r.archived = true
    local key = r.inst .. "|" .. r.diff
    local list = store().history[key] or {}
    store().history[key] = list
    table.insert(list, 1, { date = date("%d/%m/%Y %H:%M", r.started or time()), time = V:Elapsed(r), done = r.total ~= nil,
                            killed = killed, total = total, wipes = wipes, deaths = r.deathTotal or 0, mobs = r.mobs or 0,
                            record = r.record })
    for i = #list, 11, -1 do list[i] = nil end
end

local function NewRun(instKey, diffKey, lock)
    return { inst = instKey, diff = diffKey, lock = lock, started = time(), lastSeen = time(), acc = 0,
             kills = {}, wipes = {}, pulls = {}, deaths = {}, deathTotal = 0, mobs = 0, secStart = {} }
end

function V:Enter(instKey)
    local inst = C.DB.instances[instKey]
    if not inst then return end
    local diff = BM:GetDifficulty().key
    base = instKey .. "|" .. diff
    local runs = store().runs
    local old = runs[base]
    local lock = BM:LockoutId()
    local window = inst.type == "party" and 1800 or 6 * 3600
    local keep = false
    if old then
        local sameLock = lock and old.lock == lock
        local recent = time() - (old.lastSeen or 0) < window
        if sameLock then keep = true
        elseif not old.total and recent and not (lock and old.lock and lock ~= old.lock) then keep = true end
    end
    if keep then
        run = old
    else
        if old then Archive(old) end
        run = NewRun(instKey, diff, lock)
        runs[base] = run
    end
    segStart = (not run.total) and GetTime() or nil
    V.hidden = false
    if RequestRaidInfo then RequestRaidInfo() end
    V:Refresh(true)
end

function V:Leave()
    Commit()
    segStart = nil
    run, base = nil, nil
    if V.frame then V.frame:Hide() end
end

local function CheckZone()
    if not BM.db then return end
    local key = BM:CurrentInstanceKey()
    if not key then V:Leave() return end
    local inst = C.DB.instances[key]
    local d = db()
    local want = d.enabled and inst and ((inst.type == "raid" and d.raid) or (inst.type == "party" and d.party))
    if not want then V:Leave() return end
    local diff = BM:GetDifficulty().key
    if run and base == key .. "|" .. diff then V:Refresh(true) return end
    if run then V:Leave() end
    V:Enter(key)
end

-------------------------------------------------------------------------------
-- Encuentros
-------------------------------------------------------------------------------
local function MineMod(mod)
    return run and (mod.instKey == run.inst or mod.instance == run.inst)
end

local function LastSectionEnd()
    local last = 0
    for _, s in ipairs(V:Layout(run.inst)) do
        local t = s.final and run.kills[s.final]
        if t and t > last then last = t end
    end
    return last
end

function V:OnEncounterStart(mod)
    if not MineMod(mod) then return end
    local sec = SectionOf(run.inst, mod.id, mod)
    if sec and not run.secStart[sec.key] then run.secStart[sec.key] = LastSectionEnd() end
    if not run.pulls[mod.id] then run.pulls[mod.id] = V:Elapsed() end
    V.current = sec and sec.key or V.current
    V:Refresh(true)
end
function V:OnEncounterCancel() V:Refresh(true) end

local function Complete()
    Commit()
    run.total = V:Elapsed()
    segStart = nil
    local rec = store().records[base] or {}
    store().records[base] = rec
    local isRecord = not rec.total or run.total < rec.total
    local secs = V:Layout(run.inst)
    if isRecord then
        rec.prev = rec.total
        rec.total, rec.date, rec.run = run.total, date("%d/%m/%Y"), {}
        rec.sections = {}
        for id, t in pairs(run.kills) do rec.run[id] = t end
        for _, s in ipairs(secs) do
            local e = s.final and run.kills[s.final]
            if e then rec.sections[s.key] = e - (run.secStart[s.key] or 0) end
        end
        run.record = true
        if db().recordSound then BM:PlaySound(BM.db.bossSounds.record) end
        BM.Warnings:ShowSpecial(string.format(L.VENT_RECORD_WARN, Clock(run.total)), "Interface\\Icons\\Achievement_Dungeon_ClassicRaider", "none")
        BM:Print(string.format(L.VENT_RECORD_MSG, V:InstName(), Clock(run.total), rec.prev and Clock(rec.prev) or "-"))
    else
        BM:Print(string.format(L.VENT_DONE_MSG, V:InstName(), Clock(run.total), Delta(run.total - rec.total)))
    end
    Archive(run)
    if db().announce then V:Announce() end
end

function V:OnEncounterEnd(mod, isWipe)
    if not MineMod(mod) then return end
    if isWipe then
        run.wipes[mod.id] = (run.wipes[mod.id] or 0) + 1
    elseif not run.kills[mod.id] then
        run.kills[mod.id] = V:Elapsed()
        -- mejor parcial de cada jefe (sirve de referencia hasta tener una pasada completa)
        local rec = store().records[base] or {}
        store().records[base] = rec
        rec.best = rec.best or {}
        if not rec.best[mod.id] or run.kills[mod.id] < rec.best[mod.id] then rec.best[mod.id] = run.kills[mod.id] end
        local killed, total = Counts(run)
        if killed >= total and total > 0 then Complete() end
    end
    V:Refresh(true)
end

-- Resumen al chat del grupo
function V:Summary(r)
    r = r or run
    if not r then return nil end
    local killed, total, wipes = Counts(r)
    return string.format(L.VENT_SUMMARY, V:InstName(r), Clock(V:Elapsed(r)), r.record and (" " .. L.VENT_SUMMARY_RECORD) or "",
                         killed, total, wipes, r.deathTotal or 0)
end
function V:Announce()
    local chan = C:GetGroupChannel()
    local text = V:Summary()
    if chan and text then BM:SendLong("Centinela: " .. text, chan) end
end

function V:InstName(r)
    r = r or run
    if not r then return "" end
    local data = C.Secciones and C.Secciones[r.inst]
    local inst = C.DB.instances[r.inst]
    local name = (data and data.name) or (inst and C:Loc(inst.name)) or r.inst
    return name .. " " .. C:DifficultyLabel({ key = r.diff, heroic = r.diff:sub(1, 1) == "h", size = tonumber(r.diff:sub(2)) })
end

-------------------------------------------------------------------------------
-- Interfaz
-------------------------------------------------------------------------------
local function NewRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(16)
    r.mark = r:CreateTexture(nil, "ARTWORK")
    r.mark:SetTexture(BM.MEDIA .. "circle")
    r.mark:SetWidth(8); r.mark:SetHeight(8)
    r.left = r:CreateFontString(nil, "OVERLAY"); r.left:SetJustifyH("LEFT")
    r.right = r:CreateFontString(nil, "OVERLAY"); r.right:SetJustifyH("RIGHT")
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints(); r.hl:SetTexture(1, 1, 1, 0.06)
    r:RegisterForClicks("LeftButtonUp")
    r:SetScript("OnClick", function(self)
        if self.secKey then
            V.expanded = V.expanded or {}
            V.expanded[self.secKey] = not V:IsExpanded(self.secKey)
            V:Refresh(true)
        end
    end)
    return r
end

local function Row(i)
    local r = V.rows[i]
    if not r then r = NewRow(V.frame.body); V.rows[i] = r end
    return r
end

function V:IsExpanded(secKey)
    if V.expanded and V.expanded[secKey] ~= nil then return V.expanded[secKey] end
    return db().autoExpand and secKey == V.current
end

local function SetRow(r, y, indent, markColor, left, right, size)
    local w = db().width - 16
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", V.frame.body, "TOPLEFT", 0, y)
    r:SetWidth(w); r:SetHeight(size + 4)
    BM:SetFont(r.left, size, "OUTLINE"); BM:SetFont(r.right, size, "OUTLINE")
    r.mark:ClearAllPoints()
    if markColor then
        r.mark:SetPoint("LEFT", indent, 0); r.mark:SetVertexColor(markColor[1], markColor[2], markColor[3], 1); r.mark:Show()
        indent = indent + 12
    else r.mark:Hide() end
    r.right:ClearAllPoints(); r.right:SetPoint("RIGHT", 0, 0)
    r.left:ClearAllPoints(); r.left:SetPoint("LEFT", indent, 0); r.left:SetPoint("RIGHT", r.right, "LEFT", -4, 0)
    r.left:SetText(left or ""); r.right:SetText(right or "")
    r:Show()
    return y - (size + 4)
end

function V:SectionState(s)
    if s.final and run.kills[s.final] then return "done" end
    for _, id in ipairs(s.jefes or {}) do if run.kills[id] or run.pulls[id] then return "current" end end
    return "pending"
end

local function BossLine(id, rec)
    local boss = C.DB.bosses[id]
    local name = boss and C:Loc(boss.name) or id
    local w = run.wipes[id]
    if db().showWipes and w and w > 0 then name = name .. " " .. COL.bad .. "×" .. w .. "|r" end
    local t = run.kills[id]
    local right
    if t then
        local ref = rec and ((rec.run and rec.run[id]) or (rec.best and rec.best[id]))
        right = Clock(t) .. (ref and ("  " .. Delta(t - ref)) or "")
    else
        right = COL.dim .. "-|r"
        name = COL.dim .. name .. "|r"
    end
    return name, right
end

function V:Refresh(full)
    local f = V.frame
    if not f then return end
    local d = db()
    if not run or (V.hidden and not d.pinned) or not BM.db.enabled then f:Hide() return end
    if d.pinned then f.closeBtn:Hide() else f.closeBtn:Show() end
    f:SetScale(d.scale); f:SetAlpha(d.alpha); f:SetWidth(d.width)
    local rec = Record()
    local elapsed = V:Elapsed()
    local killed, total, wipes = Counts(run)
    -- cabecera
    f.title:SetText(V:InstName() .. (run.record and ("  " .. COL.gold .. L.VENT_RECORD .. "|r") or ""))
    local timeColor = run.total and (run.record and COL.gold or COL.good) or "|cffffffff"
    local refTotal = rec and rec.total
    f.time:SetText(timeColor .. Clock(elapsed) .. "|r" .. (refTotal and ("  " .. COL.dim .. Clock(refTotal) .. "|r") or ""))
    local stats = string.format(L.VENT_STATS, killed, total)
    if d.showWipes then stats = stats .. "   " .. string.format(L.VENT_WIPES, wipes) end
    if d.showDeaths then stats = stats .. "   " .. string.format(L.VENT_DEATHS, run.deathTotal or 0) end
    if d.showMobs then stats = stats .. "   " .. string.format(L.VENT_MOBS, run.mobs or 0) end
    f.stats:SetText(stats)
    if not full and not f.dirty then f:Show() return end
    f.dirty = false
    -- cuerpo
    local secs, tipo = V:Layout(run.inst)
    local y, i = 0, 0
    local size = 11
    -- seccion actual: la primera en curso, o la primera pendiente
    local cur
    for _, s in ipairs(secs) do
        local st = V:SectionState(s)
        if st == "current" then cur = s break end
        if st == "pending" and not cur then cur = s end
    end
    V.current = (cur and cur.key) or V.current
    if tipo == "party" and not d.compact then
        for _, s in ipairs(secs) do
            for _, id in ipairs(s.jefes or {}) do
                i = i + 1
                local name, right = BossLine(id, rec)
                local st = run.kills[id] and COL.done or ((cur and cur.key == s.key) and COL.current or COL.pending)
                y = SetRow(Row(i), y, 0, st, name, right, size)
                Row(i).secKey = nil
            end
        end
    else
        for _, s in ipairs(secs) do
            if not d.compact or (cur and s.key == cur.key) then
                local st = V:SectionState(s)
                local start = run.secStart[s.key]
                local finish = s.final and run.kills[s.final]
                local right = ""
                if start then
                    local dur = (finish or elapsed) - start
                    local ref = rec and rec.sections and rec.sections[s.key]
                    right = Clock(dur) .. ((finish and ref) and ("  " .. Delta(dur - ref)) or "")
                end
                local done, n = 0, 0
                for _, id in ipairs(s.jefes or {}) do n = n + 1; if run.kills[id] then done = done + 1 end end
                local name = s.name .. " " .. COL.dim .. done .. "/" .. n .. "|r"
                if st == "pending" then name = COL.dim .. s.name .. " " .. done .. "/" .. n .. "|r" end
                i = i + 1
                y = SetRow(Row(i), y, 0, COL[st], name, right, size + 1)
                Row(i).secKey = s.key
                if V:IsExpanded(s.key) or d.compact then
                    for _, id in ipairs(s.jefes or {}) do
                        i = i + 1
                        local bname, bright = BossLine(id, rec)
                        if id == s.final then bname = bname .. " " .. COL.gold .. "»|r" end
                        y = SetRow(Row(i), y, 14, nil, bname, bright, size)
                        Row(i).secKey = nil
                    end
                end
            end
        end
    end
    for k = i + 1, #V.rows do V.rows[k]:Hide() end
    f.body:SetHeight(math.max(1, -y))
    f:SetHeight(-y + 50)
    f:Show()
end

local function DeathsTooltip(owner)
    if not run then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(string.format(L.VENT_DEATHS, run.deathTotal or 0), 1, 0.82, 0)
    local list = {}
    for name, n in pairs(run.deaths) do list[#list + 1] = { name = name, n = n } end
    table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    if #list == 0 then GameTooltip:AddLine(L.VENT_NO_DEATHS, 0.6, 0.6, 0.6) end
    for _, e in ipairs(list) do
        local r, g, b = BM.HeadMarks.ClassRGB(e.name)
        GameTooltip:AddDoubleLine(e.name, e.n, r, g, b, 1, 1, 1)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(L.VENT_WIPES_TOTAL, select(3, Counts(run)), 0.8, 0.8, 0.8, 1, 0.4, 0.3)
    for id, n in pairs(run.wipes) do
        local boss = C.DB.bosses[id]
        GameTooltip:AddDoubleLine("  " .. (boss and C:Loc(boss.name) or id), n, 0.7, 0.7, 0.7, 1, 0.4, 0.3)
    end
    GameTooltip:Show()
end

local function HistoryTooltip(owner)
    if not run then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(V:InstName(), 1, 0.82, 0)
    local rec = Record()
    if rec and rec.total then GameTooltip:AddDoubleLine(L.VENT_BEST, Clock(rec.total) .. " (" .. (rec.date or "") .. ")", 0.8, 0.8, 0.8, 1, 0.82, 0) end
    local list = store().history[base] or {}
    if #list > 0 then GameTooltip:AddLine(" "); GameTooltip:AddLine(L.VENT_HISTORY, 0.4, 0.8, 1) end
    for _, h in ipairs(list) do
        local state = h.done and (h.record and (COL.gold .. L.VENT_RECORD .. "|r") or (COL.good .. L.VENT_DONE .. "|r")) or (COL.dim .. h.killed .. "/" .. h.total .. "|r")
        GameTooltip:AddDoubleLine(h.date .. "  " .. state, Clock(h.time) .. "  " .. string.format(L.VENT_HIST_EXTRA, h.wipes or 0, h.deaths or 0),
            0.85, 0.85, 0.85, 1, 1, 1)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.VENT_TIP_CLICK, 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

local function SmallButton(parent, text, tip, fn)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(16); b:SetHeight(16)
    b.t = b:CreateFontString(nil, "OVERLAY")
    b.t:SetFont(BM:Font(), 12, "OUTLINE"); b.t:SetPoint("CENTER"); b.t:SetText(text)
    b.t:SetTextColor(BM.COLORS.bronze[1], BM.COLORS.bronze[2], BM.COLORS.bronze[3])
    b:SetScript("OnClick", fn)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(tip, 1, 1, 1); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

function V:Build()
    local f = CreateFrame("Frame", "CentinelaBMVentana", BM:Holder("bossmods"))
    f:SetWidth(db().width); f:SetHeight(80)
    f:SetFrameStrata("LOW")
    BM:Backdrop(f, 0.9)
    local accent = f:CreateTexture(nil, "ARTWORK")
    accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    accent:SetVertexColor(BM.COLORS.red[1], BM.COLORS.red[2], BM.COLORS.red[3], 1)
    accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)
    f.titleBtn = CreateFrame("Button", nil, f)
    f.titleBtn:SetPoint("TOPLEFT", 6, -5); f.titleBtn:SetPoint("TOPRIGHT", -44, -5); f.titleBtn:SetHeight(14)
    f.title = f.titleBtn:CreateFontString(nil, "OVERLAY")
    f.title:SetFont(BM:Font(), 12, "OUTLINE"); f.title:SetAllPoints(); f.title:SetJustifyH("LEFT")
    f.title:SetTextColor(0.96, 0.82, 0.54)
    f.titleBtn:SetScript("OnEnter", HistoryTooltip)
    f.titleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.titleBtn:SetScript("OnClick", function() if IsShiftKeyDown() then V:Announce() end end)
    f.time = f:CreateFontString(nil, "OVERLAY")
    f.time:SetFont(BM:Font(), 16, "OUTLINE")
    f.time:SetPoint("TOPLEFT", 6, -21)
    f.statsBtn = CreateFrame("Button", nil, f)
    f.statsBtn:SetPoint("TOPLEFT", 6, -40); f.statsBtn:SetPoint("TOPRIGHT", -6, -40); f.statsBtn:SetHeight(12)
    f.stats = f.statsBtn:CreateFontString(nil, "OVERLAY")
    f.stats:SetFont(BM:Font(), 10, "OUTLINE"); f.stats:SetAllPoints(); f.stats:SetJustifyH("LEFT")
    f.stats:SetTextColor(0.8, 0.77, 0.7)
    f.statsBtn:SetScript("OnEnter", DeathsTooltip)
    f.statsBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.body = CreateFrame("Frame", nil, f)
    f.body:SetPoint("TOPLEFT", 8, -55); f.body:SetPoint("TOPRIGHT", -8, -55); f.body:SetHeight(1)
    local close = SmallButton(f, "x", L.VENT_HIDE, function() V.hidden = true; f:Hide() end)
    close:SetPoint("TOPRIGHT", -4, -4)
    f.closeBtn = close
    local compact = SmallButton(f, "-", L.VENT_COMPACT, function() db().compact = not db().compact; V:Refresh(true) end)
    compact:SetPoint("RIGHT", close, "LEFT", -2, 0)
    local ann = SmallButton(f, "»", L.VENT_ANNOUNCE, function() V:Announce() end)
    ann:SetPoint("RIGHT", compact, "LEFT", -2, 0)
    BM:Movable(f, L.VENT_TITLE, "ventana", { "TOPRIGHT", "TOPRIGHT", -40, -240 })
    f:Hide()
    V.frame = f
end

-- Ejemplo para colocar la ventana (modo prueba)
function V:Test()
    if not C.DB.instances.ICC then return end
    base = "ICC|test"
    run = NewRun("ICC", "h25", nil)
    run.acc = 2710
    local t = 0
    for _, id in ipairs({ "ICC_Marrowgar", "ICC_Deathwhisper", "ICC_Gunship", "ICC_Saurfang", "ICC_Festergut" }) do
        t = t + 380; run.kills[id] = t; run.pulls[id] = t - 200
    end
    run.wipes.ICC_Deathwhisper = 1; run.wipes.ICC_Rotface = 2
    run.pulls.ICC_Rotface = 2400
    run.secStart = { inferior = 0, plaga = 1520 }
    run.deaths = { [UnitName("player")] = 2, Jaina = 3 }; run.deathTotal = 5; run.mobs = 143
    segStart = GetTime()
    V.hidden = false
    V:Refresh(true)
    BM:Schedule(20, function() if base == "ICC|test" then V:Leave(); CheckZone() end end, V)
end

-- Vuelve a mostrar la ventana (tras cerrarla con la x) y comprueba la instancia
function V:ShowNow()
    V.hidden = false
    CheckZone()
    if V.frame then V.frame.dirty = true end
    V:Refresh(true)
end

-- Historial guardado: { { clave, nombre, lista }, ... } ordenado por nombre
function V:HistoryList()
    local out = {}
    for key, list in pairs(store().history) do
        local inst, diff = key:match("^(.-)|(.*)$")
        if inst and #list > 0 then
            out[#out + 1] = { key = key, list = list, name = V:InstName({ inst = inst, diff = diff }) }
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end
function V:ClearHistory()
    wipe(store().history)
    wipe(store().records)
end

function V:Init()
    V:Build()
    BM:On("PLAYER_ENTERING_WORLD", function() BM:Schedule(1, CheckZone, V) end)
    BM:On("ZONE_CHANGED_NEW_AREA", function() BM:Schedule(1, CheckZone, V) end)
    BM:On("UPDATE_INSTANCE_INFO", function()
        if run and not run.lock then run.lock = BM:LockoutId() end
    end)
    BM:On("PLAYER_LOGOUT", Commit)
    BM:OnGroupDeath(function(name)
        if not run or run.total or not segStart then return end
        run.deaths[name] = (run.deaths[name] or 0) + 1
        run.deathTotal = (run.deathTotal or 0) + 1
    end)
    BM:OnLog("UNIT_DIED", function(_, _, _, _, _, dstGUID, _, dstFlags)
        if not run or run.total or not segStart then return end
        if band(dstFlags or 0, 0x800) == 0 or band(dstFlags or 0, 0x40) == 0 then return end   -- PNJ hostil
        local cid = C.GetCID(dstGUID)
        if C.DB.byCID[cid] or C.DB.altByCID[cid] then return end
        run.mobs = (run.mobs or 0) + 1
    end)
    local acc, commitAcc = 0, 0
    V.frame:SetScript("OnUpdate", function(_, el)
        acc, commitAcc = acc + el, commitAcc + el
        if acc < 0.5 then return end
        acc = 0
        if commitAcc > 10 then commitAcc = 0; Commit() end
        V:Refresh(false)
    end)
    BM:OnApply(function() if V.frame then V.frame.dirty = true; V:Refresh(true) end end)
end
