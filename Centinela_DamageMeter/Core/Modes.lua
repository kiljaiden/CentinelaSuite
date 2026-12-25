--[[
    Centinela Damage Meter - modos, filas de las ventanas, desgloses, ayudas e informes.

    view = { mode = clave, segment = "current"|"total"|n, drill = nil | { kind, guid, label, enemy, death } }
    kind: "spells" (por hechizo), "targets" (por objetivo), "enemy" (quién pegó a un enemigo), "death" (registro).
    Las filas se rellenan en tablas reutilizadas (sin basura en cada refresco); el texto se arma solo para lo visible.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local pairs, ipairs, format, min, max = pairs, ipairs, string.format, math.min, math.max
local Short, Time = M.Short, M.Time
local tsort = table.sort

-------------------------------------------------------------------------------
-- Modos
-------------------------------------------------------------------------------
M.MODES = {
    { key = "damage",       group = "Damage",  field = "dmg",   sp = "sp",   tg = "tg" },
    { key = "dps",          group = "Damage",  field = "dmg",   sp = "sp",   tg = "tg", rate = true },
    { key = "enemies",      group = "Damage",  special = "enemies" },
    { key = "friendlyfire", group = "Damage",  field = "ff",    sp = "ffs",  tg = "fft" },
    { key = "healing",      group = "Healing", field = "heal",  sp = "hs",   tg = "ht", withAbs = true },
    { key = "hps",          group = "Healing", field = "heal",  sp = "hs",   tg = "ht", withAbs = true, rate = true },
    { key = "overheal",     group = "Healing", field = "over",  sp = "hs",   spField = "o" },
    { key = "absorbs",      group = "Healing", field = "abs",   sp = "as",   tg = "at" },
    { key = "taken",        group = "Taken",   field = "taken", sp = "tk",   tg = "tkf" },
    { key = "deaths",       group = "Taken",   special = "deaths" },
    { key = "interrupts",   group = "Utility", field = "intr",  sp = "ints", count = true },
    { key = "dispels",      group = "Utility", field = "disp",  sp = "dsp",  count = true },
    { key = "cds",          group = "Utility", field = "cd",    sp = "cds",  count = true },
    { key = "power",        group = "Utility", field = "pow",   sp = "pw" },
    { key = "activity",     group = "Utility", field = "act",   time = true },
}
M.MODE = {}
for _, m in ipairs(M.MODES) do M.MODE[m.key] = m end

M.MODE_NAMES = {
    damage = "Damage Done", dps = "DPS", enemies = "Damage to Targets", friendlyfire = "Friendly Fire",
    healing = "Healing", hps = "HPS", overheal = "Overhealing", absorbs = "Absorbs",
    taken = "Damage Taken", deaths = "Deaths", interrupts = "Interrupts", dispels = "Dispels",
    cds = "Cooldowns Used", power = "Mana Restored", activity = "Activity",
}
function M:ModeName(key) return L[M.MODE_NAMES[key] or key] end

-------------------------------------------------------------------------------
-- Hechizos: nombre e icono (con caché de sesión)
-------------------------------------------------------------------------------
local ENV_ICON = "Interface\\Icons\\Spell_Fire_Fire"
local spellCache = {}
function M:SpellInfo(key, rec)
    if type(key) == "string" then return L[key] or key, ENV_ICON end
    local id = key < 0 and -key or key
    local c = spellCache[id]
    if not c then
        local name, _, icon = GetSpellInfo(id)
        if id == 6603 then name, icon = L["Melee"], "Interface\\Icons\\INV_Sword_04" end
        c = { name or ("#" .. id), icon or "Interface\\Icons\\INV_Misc_QuestionMark" }
        spellCache[id] = c
    end
    if key < 0 then return c[1] .. " (" .. ((rec and rec.pet) or L["Pet"]) .. ")", c[2] end
    return c[1], c[2]
end

-------------------------------------------------------------------------------
-- Valores
-------------------------------------------------------------------------------
function M:ActorTime(seg, a)
    if M.db.activeTime then return max(1, a.act or 0) end
    return max(1, M:Duration(seg))
end

function M:ActorValue(mode, a)
    local v = a[mode.field] or 0
    if mode.withAbs and M.db.healAbsorbs then v = v + (a.abs or 0) end
    return v
end

-------------------------------------------------------------------------------
-- Filas reutilizadas
-------------------------------------------------------------------------------
local ROW_FIELDS = { "label", "value", "amount", "rate", "class", "guid", "icon", "spec", "color", "key", "rec",
                     "enemy", "death", "fixedMax", "pct", "rank", "entry" }

local function TakeRow(out, n)
    local r = out[n]
    if not r then
        local spare = out.spare
        r = spare and spare[#spare]
        if r then spare[#spare] = nil else r = {} end
        out[n] = r
    end
    for i = 1, #ROW_FIELDS do r[ROW_FIELDS[i]] = nil end
    return r
end

local function Trim(out, n)
    out.spare = out.spare or {}
    for i = #out, n + 1, -1 do
        out.spare[#out.spare + 1] = out[i]
        out[i] = nil
    end
end

local function ByValue(a, b)
    if a.value ~= b.value then return a.value > b.value end
    return (a.label or "") < (b.label or "")
end

local scratch = {}
local function ClearScratch() for k in pairs(scratch) do scratch[k] = nil end end

-- Rellena out con las filas de la vista. Devuelve n, suma, máximo, segmento.
function M:GetRows(view, out)
    local seg = M:GetSegment(view.segment)
    local n, sum = 0, 0
    if not seg then Trim(out, 0) return 0, 0, 0, nil end
    local mode = M.MODE[view.mode] or M.MODE.damage
    local drill = view.drill

    if not drill then
        if mode.special == "enemies" then
            for name, v in pairs(seg.en) do
                if v > 0 then
                    n = n + 1
                    local r = TakeRow(out, n)
                    r.label, r.value, r.amount, r.enemy = name, v, v, name
                    sum = sum + v
                end
            end
        elseif mode.special == "deaths" then
            local list = seg.deaths
            for i = #list, 1, -1 do
                local d = list[i]
                n = n + 1
                local r = TakeRow(out, n)
                r.label, r.value, r.class, r.guid, r.death, r.fixedMax = d.n, 1, d.c, d.g, d, 1
            end
            Trim(out, n)
            return n, n, 1, seg
        else
            for guid, a in pairs(seg.actors) do
                local v = M:ActorValue(mode, a)
                if v > 0 then
                    n = n + 1
                    local r = TakeRow(out, n)
                    local rate = (not mode.count and not mode.time) and v / M:ActorTime(seg, a) or nil
                    r.label, r.amount, r.rate, r.class, r.guid = a.n, v, rate, a.c, guid
                    r.value = mode.rate and rate or v
                    local spec = M.specCache[guid]
                    if spec then a.spec = spec end
                    r.spec = a.spec
                    sum = sum + v
                end
            end
        end
    elseif drill.kind == "spells" or drill.kind == "targets" then
        local a = seg.actors[drill.guid]
        if a then
            if drill.kind == "spells" then
                local function Add(tbl)
                    if not tbl then return end
                    for key, rec in pairs(tbl) do
                        local v = mode.spField and (rec[mode.spField] or 0) or rec.t
                        if v > 0 then
                            n = n + 1
                            local r = TakeRow(out, n)
                            r.key, r.rec, r.value, r.amount = key, rec, v, v
                            r.label, r.icon = M:SpellInfo(key, rec)
                            sum = sum + v
                        end
                    end
                end
                Add(a[mode.sp or "sp"])
                if mode.withAbs and M.db.healAbsorbs then Add(a.as) end
            else
                ClearScratch()
                local function Merge(tbl) if tbl then for k, v in pairs(tbl) do scratch[k] = (scratch[k] or 0) + v end end end
                Merge(a[mode.tg or "tg"])
                if mode.withAbs and M.db.healAbsorbs then Merge(a.at) end
                for name, v in pairs(scratch) do
                    if v > 0 then
                        n = n + 1
                        local r = TakeRow(out, n)
                        r.label, r.value, r.amount = name, v, v
                        sum = sum + v
                    end
                end
            end
        end
    elseif drill.kind == "enemy" then
        for guid, a in pairs(seg.actors) do
            local v = a.tg and a.tg[drill.enemy]
            if v and v > 0 then
                n = n + 1
                local r = TakeRow(out, n)
                r.label, r.value, r.amount, r.class, r.guid, r.spec = a.n, v, v, a.c, guid, a.spec
                sum = sum + v
            end
        end
    elseif drill.kind == "death" then
        local d = drill.death
        local log = d and d.log
        if log then
            for i = #log, 1, -1 do
                local e = log[i]
                n = n + 1
                local r = TakeRow(out, n)
                local name, icon = M:SpellInfo(e.k or 0)
                r.entry, r.icon, r.fixedMax = e, icon, 100
                r.value = e.hp or 0
                r.label = format("%.1fs %s", e.t or 0, name) .. (e.s and (" |cff999999(" .. e.s .. ")|r") or "")
                r.color = (e.a or 0) >= 0 and M.HEAL_COLOR or M.HIT_COLOR
            end
        end
        Trim(out, n)
        return n, 0, 100, seg
    end

    Trim(out, n)
    tsort(out, ByValue)
    for i = 1, n do
        local r = out[i]
        r.rank = i
        r.pct = sum > 0 and (r.amount or r.value) / sum * 100 or 0
    end
    return n, sum, out[1] and out[1].value or 0, seg
end

M.HEAL_COLOR = { 0.2, 0.7, 0.25 }
M.HIT_COLOR = { 0.75, 0.2, 0.2 }

-------------------------------------------------------------------------------
-- Texto de la derecha de una fila (solo para las visibles)
-------------------------------------------------------------------------------
function M:RowText(view, r, seg)
    local d = M.db
    local mode = M.MODE[view.mode] or M.MODE.damage
    local drill = view.drill
    if r.entry then
        local e = r.entry
        local amt = e.a or 0
        local s = (amt >= 0 and "|cff55ff55+" or "|cffff6666-") .. Short(amt < 0 and -amt or amt) .. "|r"
        if e.hp then s = s .. "  " .. e.hp .. "%" end
        return s
    end
    if r.death then
        local dd = r.death
        local kb = dd.kb and M:SpellInfo(dd.kb) or ""
        return format("%s  |cffaaaaaa%s|r", Time(dd.at or 0), kb)
    end
    if mode.time and not drill then
        return format("%s (%.0f%%)", Time(r.amount), min(100, r.amount / max(1, M:Duration(seg)) * 100))
    end
    if mode.count then
        if d.showPercent then return format("%d (%.0f%%)", r.amount or r.value, r.pct or 0) end
        return tostring(r.amount or r.value)
    end
    local parts, np = M._parts or {}, 0
    M._parts = parts
    local main
    if mode.rate and not drill and r.rate then
        main = Short(r.rate)
        if d.showNumber then np = np + 1; parts[np] = Short(r.amount) end
    else
        main = d.showNumber and Short(r.amount or r.value) or nil
        if d.showRate and r.rate then np = np + 1; parts[np] = Short(r.rate) end
    end
    if d.showPercent and r.pct then np = np + 1; parts[np] = format("%.1f%%", r.pct) end
    if not main then
        if np == 0 then return "" end
        main = parts[1]
        if np == 1 then return main end
        return main .. " (" .. table.concat(parts, ", ", 2, np) .. ")"
    end
    if np == 0 then return main end
    return main .. " (" .. table.concat(parts, ", ", 1, np) .. ")"
end

-------------------------------------------------------------------------------
-- Título de una vista
-------------------------------------------------------------------------------
function M:ViewTitle(view)
    local name = M:ModeName(view.mode)
    local drill = view.drill
    if not drill then return name end
    local what = drill.kind == "targets" and L["Targets"] or (drill.kind == "spells" and L["Spells"] or nil)
    if what then return format("%s: %s (%s)", name, drill.label or "?", what) end
    return name .. ": " .. (drill.label or "?")
end

-------------------------------------------------------------------------------
-- Qué abre el clic en una fila
-------------------------------------------------------------------------------
function M:DrillFor(view, r, targets)
    local mode = M.MODE[view.mode] or M.MODE.damage
    if view.drill then
        -- desde «quién pegó a este enemigo» se puede bajar al jugador
        if view.drill.kind == "enemy" and r.guid then return { kind = "spells", guid = r.guid, label = r.label, mode = "damage" } end
        return nil
    end
    if r.enemy then return { kind = "enemy", enemy = r.enemy, label = r.label } end
    if r.death then return { kind = "death", death = r.death, label = r.label } end
    if not r.guid or mode.time then return nil end
    if targets and mode.tg then return { kind = "targets", guid = r.guid, label = r.label } end
    if mode.sp then return { kind = "spells", guid = r.guid, label = r.label } end
    return nil
end

-------------------------------------------------------------------------------
-- Ayuda (tooltip) de una fila
-------------------------------------------------------------------------------
local tipList = {}
local function TopOf(tbl, count, valueOf, add, title, isCount)
    if not tbl then return end
    for i = #tipList, 1, -1 do tipList[i] = nil end
    for k, v in pairs(tbl) do
        local val = valueOf and valueOf(v) or v
        if val and val > 0 then tipList[#tipList + 1] = { k = k, v = val, rec = v } end
    end
    if #tipList == 0 then return end
    tsort(tipList, function(a, b) return a.v > b.v end)
    add(" ")
    add("|cffc8a45a" .. title .. "|r")
    for i = 1, min(count, #tipList) do
        local it = tipList[i]
        local label = (type(it.rec) == "table") and M:SpellInfo(it.k, it.rec) or it.k
        add("  " .. label, isCount and tostring(it.v) or Short(it.v))
    end
end

function M:Tooltip(view, r, add)
    local seg = M:GetSegment(view.segment)
    if not seg then return end
    local mode = M.MODE[view.mode] or M.MODE.damage
    if r.entry then
        local e = r.entry
        local name = M:SpellInfo(e.k or 0)
        add(name, (e.a or 0) >= 0 and ("+" .. Short(e.a)) or ("-" .. Short(-(e.a or 0))))
        if e.s then add(L["Source"], e.s) end
        if e.hp then add(L["Health"], e.hp .. "%") end
        add(L["Time before death"], format("%.1f s", -(e.t or 0)))
        return
    end
    if r.death then
        local d = r.death
        add(L["Died at"], Time(d.at or 0) .. "  (" .. (d.time or "") .. ")")
        if d.kb then add(L["Killing blow"], (M:SpellInfo(d.kb)) .. (d.kbs and (" - " .. d.kbs) or "")) end
        add(L["Events recorded"], tostring(d.log and #d.log or 0))
        return
    end
    if r.rec then
        local s = r.rec
        local hits = s.h or 0
        if mode.count then add(L["Count"], tostring(s.t or 0)) return end
        add(L["Total"], Short(s.t or 0))
        add(L["Hits"], tostring(hits))
        if hits > 0 then
            add(L["Average"], Short((s.t or 0) / hits))
            add(L["Critical"], format("%d (%.1f%%)", s.c or 0, (s.c or 0) / hits * 100))
            if s.mn then add(L["Minimum"], Short(s.mn)) end
            if s.mx then add(L["Maximum"], Short(s.mx)) end
        end
        if s.m and s.m > 0 then add(L["Misses"], format("%d (%.1f%%)", s.m, s.m / max(1, hits + s.m) * 100)) end
        if s.o and s.o > 0 then add(L["Overhealing"], format("%s (%.0f%%)", Short(s.o), s.o / max(1, s.o + s.t) * 100)) end
        return
    end
    local a = r.guid and seg.actors[r.guid]
    if not a then return end
    local dur = max(1, M:Duration(seg))
    add(L["Active time"], format("%s (%.0f%%)", Time(a.act or 0), min(100, (a.act or 0) / dur * 100)))
    if a.dmg then add(L["Damage Done"], format("%s (%s)", Short(a.dmg), Short(a.dmg / M:ActorTime(seg, a)))) end
    if a.heal then add(L["Healing"], format("%s (%s)", Short(a.heal), Short(a.heal / M:ActorTime(seg, a)))) end
    if a.abs then add(L["Absorbs"], Short(a.abs)) end
    if mode.key == "power" and a.pwo then
        local PN = { [1] = L["Rage"], [3] = L["Energy"], [6] = L["Runic Power"] }
        for t, v in pairs(a.pwo) do add(PN[t] or ("#" .. t), Short(v)) end
    end
    local sp, tg = mode.sp, mode.tg
    if view.drill and view.drill.kind == "enemy" then sp, tg = "sp", nil end
    if sp then
        local field = mode.spField
        TopOf(a[sp], 4, function(rec) return field and rec[field] or rec.t end, add, L["Top spells"], mode.count)
    end
    if tg then TopOf(a[tg], 3, nil, add, L["Top targets"]) end
end

-------------------------------------------------------------------------------
-- Informe al chat
-------------------------------------------------------------------------------
local reportRows = {}
function M:ReportLines(view, count)
    local n, _, _, seg = M:GetRows(view, reportRows)
    local lines = {}
    lines[1] = format("Centinela DM - %s - %s (%s)", M.Strip(M:ViewTitle(view)), M:SegmentLabel(view.segment), Time(M:Duration(seg)))
    for i = 1, min(count or 10, n) do
        local r = reportRows[i]
        local label = M.Strip(r.label or "?")
        local text = M.Strip(M:RowText(view, r, seg))
        if r.entry then
            lines[#lines + 1] = format("%s  %s", label, text)
        else
            lines[#lines + 1] = format("%d. %s  %s", i, label, text)
        end
    end
    return lines
end

-- channel: "SAY" "PARTY" "RAID" "GUILD" "OFFICER" "WHISPER" "CHANNEL" "SELF"; target: nombre o número de canal
function M:Report(view, channel, count, target)
    local lines = M:ReportLines(view, count or M.db.reportLines)
    channel = channel or "PARTY"
    if channel == "SELF" then
        for _, l in ipairs(lines) do M:Print(l) end
        return true
    end
    if channel == "RAID" and GetNumRaidMembers() == 0 then channel = "PARTY" end
    if channel == "PARTY" and GetNumPartyMembers() == 0 and GetNumRaidMembers() == 0 then
        for _, l in ipairs(lines) do M:Print(l) end
        return true
    end
    if channel == "WHISPER" then
        target = (target and target ~= "") and target or (UnitIsPlayer("target") and UnitName("target")) or nil
        if not target then M:Print(L["Choose a player to whisper."]) return false end
    elseif channel == "CHANNEL" then
        target = tonumber(target)
        if not target then M:Print(L["Write the channel number."]) return false end
    end
    for _, l in ipairs(lines) do SendChatMessage(l, channel, nil, target) end
    return true
end
