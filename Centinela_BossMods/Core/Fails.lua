--[[
    Centinela Boss Mods - registro de fallos por encuentro
    * Fallos evitables declarados por el jefe (mod:AddFail): zonas, explosiones, acumulaciones, golpes de esbirros.
    * Muertes del grupo en orden, con el ultimo golpe recibido.
    * Notas propias del jefe (mod:OnFailReport(add, esWipe)).
    Cada fallo emite CENTINELA_FAILS(modId, jugador, fallo); al terminar, CENTINELA_FAILS_REPORT(modId, informe).
    Eternal Reapers sigue siendo el dueno del recuento de hermandad: aqui solo se apunta y se avisa.
    Los hechizos se comparan por NOMBRE: un fallo vale para todas las dificultades.
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L
local band = bit.band

local F = { sessions = {} }
BM.Fails = F
C.Fails = C.Fails or F

local AFFILIATION_GROUP, TYPE_PLAYER = 0x00000007, 0x00000400
local lastHit = {}
local function db() return BM.db.fails end
local function IsGroupPlayer(flags) return flags and band(flags, AFFILIATION_GROUP) ~= 0 and band(flags, TYPE_PLAYER) ~= 0 end

local function BuildLookup(mod)
    local look = { name = {}, cid = {} }
    for _, def in ipairs(mod.failDefs or {}) do
        if def.kind == "swing" then
            if def.cid then look.cid[def.cid] = def end
        else
            local n = def.spell and GetSpellInfo(def.spell)
            if n then look.name[n] = def end
            for _, id in ipairs(def.extraIds or {}) do
                local n2 = GetSpellInfo(id)
                if n2 then look.name[n2] = def end
            end
        end
    end
    mod.failLookup = look
    return look
end

local function DefLabel(mod, def)
    if def.text then return type(def.text) == "function" and def.text(mod) or def.text end
    return C.SpellName(def.spell)
end

function F:Begin(mod)
    if not db().enabled then F.sessions[mod] = nil return end
    if mod.failDefs and not mod.failLookup then BuildLookup(mod) end
    F.sessions[mod] = { start = GetTime(), fails = {}, order = {}, deaths = {}, notes = {}, total = 0 }
    wipe(lastHit)
end
function F:Discard(mod) F.sessions[mod] = nil end
function F:GetSession(mod) return F.sessions[mod] end
function F:Count(mod) local s = F.sessions[mod]; return s and s.total or 0 end

-- Apunta un fallo. key = clave estable; label/icon solo hacen falta la primera vez
function F:Add(mod, player, key, amount, label, icon, stacks)
    if not player then return end
    BM:Fire("CENTINELA_FAILS", mod and mod.id, player, label or key)
    local s = mod and F.sessions[mod]
    if not s then return end
    local e = s.fails[key]
    if not e then
        e = { label = label or key, icon = icon, players = {}, count = 0 }
        s.fails[key] = e
        s.order[#s.order + 1] = key
    end
    local p = e.players[player]
    if not p then p = { count = 0, damage = 0 }; e.players[player] = p end
    p.count = p.count + 1
    p.damage = p.damage + (amount or 0)
    if stacks and (not p.max or stacks > p.max) then p.max = stacks end
    e.count = e.count + 1
    s.total = s.total + 1
end

function F:Note(mod, text)
    local s = F.sessions[mod]
    if s and text then s.notes[#s.notes + 1] = text end
end

local DAMAGE_EVENTS = { SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true, RANGE_DAMAGE = true }

local function OnCombatLog(_, sub, srcGUID, srcName, srcFlags, _, dstName, dstFlags, a1, a2, _, a4, a5)
    if not next(F.sessions) or not dstName or not IsGroupPlayer(dstFlags) then return end
    local spellName, amount
    if sub == "SWING_DAMAGE" then spellName, amount = L.FAIL_MELEE, a1
    elseif DAMAGE_EVENTS[sub] then spellName, amount = a2, a4
    elseif sub == "ENVIRONMENTAL_DAMAGE" then spellName, amount = tostring(a1), a2 end
    if amount then
        local h = lastHit[dstName]
        if not h then h = {}; lastHit[dstName] = h end
        h.spell, h.amount, h.source, h.at = spellName, amount, srcName, GetTime()
    end
    local hostile = band(srcFlags or 0, AFFILIATION_GROUP) == 0
    for mod, s in pairs(F.sessions) do
        local look = mod.failLookup
        if look then
            local def
            if sub == "SWING_DAMAGE" then
                def = hostile and look.cid[C.GetCID(srcGUID)]
                if def and mod:GetOption(def.optKey) then F:Add(mod, dstName, def.key, amount, DefLabel(mod, def), def.icon) end
            elseif DAMAGE_EVENTS[sub] then
                def = hostile and look.name[a2]
                if def and def.kind == "damage" and mod:GetOption(def.optKey) then
                    F:Add(mod, dstName, def.key, amount, DefLabel(mod, def), C.SpellIcon(a1))
                end
            elseif sub == "SPELL_AURA_APPLIED" then
                def = look.name[a2]
                if def and mod:GetOption(def.optKey) and (def.kind == "aura" or (def.kind == "stack" and (def.min or 1) <= 1)) then
                    F:Add(mod, dstName, def.key, 0, DefLabel(mod, def), C.SpellIcon(a1), def.kind == "stack" and 1 or nil)
                end
            elseif sub == "SPELL_AURA_APPLIED_DOSE" then
                def = look.name[a2]
                if def and def.kind == "stack" and mod:GetOption(def.optKey) then
                    local n, min = a5 or 0, def.min or 1
                    local e = s.fails[def.key]
                    local p = e and e.players[dstName]
                    if n == min or (n > min and not p) then
                        F:Add(mod, dstName, def.key, 0, DefLabel(mod, def), C.SpellIcon(a1), n)
                    elseif n > min and p and (not p.max or n > p.max) then
                        p.max = n
                    end
                end
            end
        end
    end
end

local function SortedPlayers(players)
    local list = {}
    for name, p in pairs(players) do list[#list + 1] = { name = name, count = p.count, damage = p.damage, max = p.max } end
    table.sort(list, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        if a.damage ~= b.damage then return a.damage > b.damage end
        return a.name < b.name
    end)
    return list
end

function F:Finish(mod, isWipe, duration, hp)
    local s = F.sessions[mod]
    F.sessions[mod] = nil
    if not s then return end
    local d = db()
    if d.notes and mod.OnFailReport then
        local ok, err = pcall(mod.OnFailReport, mod, function(text) if text then s.notes[#s.notes + 1] = text end end, isWipe)
        if not ok then geterrorhandler()(err) end
    end
    local entry = {
        modId = mod.id, boss = mod:GetName(), diff = C:DifficultyLabel(mod.difficulty),
        result = isWipe and "wipe" or "kill", duration = duration, hp = isWipe and hp or nil,
        date = date("%d/%m %H:%M"), fails = {}, deaths = s.deaths, notes = d.notes and s.notes or {}, total = s.total,
    }
    for _, key in ipairs(s.order) do
        local e = s.fails[key]
        entry.fails[#entry.fails + 1] = { label = e.label, icon = e.icon, count = e.count, players = SortedPlayers(e.players) }
    end
    table.sort(entry.fails, function(a, b) return a.count > b.count end)
    local hist = BM.global.fails
    table.insert(hist, 1, entry)
    for i = #hist, math.max(1, d.maxHistory) + 1, -1 do hist[i] = nil end
    BM:Fire("CENTINELA_FAILS_REPORT", entry.modId, entry)
    if (not isWipe and d.printKill) or (isWipe and d.printWipe) then
        F:Print(entry)
        if d.announce ~= "none" then F:Announce(entry, d.announce) end
    end
    if (not isWipe and d.window) or (isWipe and d.windowWipe) then F:ShowWindow(1) end
end

local function Clock(sec)
    sec = math.max(0, sec or 0)
    return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
end

function F:Header(entry)
    local res
    if entry.result == "kill" then res = "|cff66ff66" .. string.format(L.FAIL_KILL_IN, Clock(entry.duration)) .. "|r"
    elseif entry.hp then res = "|cffff6666" .. string.format(L.FAIL_WIPE_HP, Clock(entry.duration), entry.hp) .. "|r"
    else res = "|cffff6666" .. string.format(L.FAIL_WIPE_IN, Clock(entry.duration)) .. "|r" end
    return string.format("|cffffd100%s|r (%s) · %s · %s", entry.boss or "?", entry.diff or "?", res, entry.date or "")
end

function F:BuildLines(entry, plain)
    local lines = {}
    local function Name(n) return plain and n or C.ColorName(n) end
    if #entry.fails == 0 then lines[#lines + 1] = "|cff66ff66" .. L.FAIL_NONE .. "|r" end
    local totals = {}
    for _, f in ipairs(entry.fails) do
        local parts = {}
        for _, p in ipairs(f.players) do
            local extra = ""
            if p.damage and p.damage > 0 then extra = " (" .. C.ShortNumber(p.damage) .. ")"
            elseif p.max then extra = " (" .. string.format(L.FAIL_MAX, p.max) .. ")" end
            parts[#parts + 1] = Name(p.name) .. (p.count > 1 and (" x" .. p.count) or "") .. extra
            totals[p.name] = (totals[p.name] or 0) + p.count
        end
        local icon = (not plain and f.icon) and ("|T" .. f.icon .. ":0|t ") or ""
        lines[#lines + 1] = icon .. "|cffffcc66" .. f.label .. "|r [" .. f.count .. "]: " .. table.concat(parts, ", ")
    end
    if entry.deaths and #entry.deaths > 0 then
        lines[#lines + 1] = "|cffff7777" .. string.format(L.FAIL_DEATHS, #entry.deaths) .. "|r"
        for i, dth in ipairs(entry.deaths) do
            local cause = ""
            if dth.spell then
                cause = " - " .. tostring(dth.spell) .. (dth.amount and (" " .. C.ShortNumber(dth.amount)) or "")
                    .. (dth.source and (" (" .. dth.source .. ")") or "")
            end
            lines[#lines + 1] = "  " .. i .. ". " .. Name(dth.name) .. " " .. Clock(dth.t) .. cause
        end
    end
    for _, note in ipairs(entry.notes or {}) do lines[#lines + 1] = note end
    if plain then for i, l in ipairs(lines) do lines[i] = C.StripCodes(l) end end
    return lines
end

function F:Print(entry)
    local lines = F:BuildLines(entry)
    BM:Print(L.FAIL_TITLE .. ": " .. F:Header(entry))
    local max = db().maxPrint
    for i = 1, math.min(#lines, max) do DEFAULT_CHAT_FRAME:AddMessage("  " .. lines[i]) end
    if #lines > max then DEFAULT_CHAT_FRAME:AddMessage("  |cff999999" .. string.format(L.FAIL_MORE, #lines - max) .. "|r") end
end

-- Envia texto largo al chat partido en trozos de 240 caracteres
function BM:SendLong(text, chan)
    while #text > 0 do
        local cut = text
        if #cut > 240 then
            cut = text:sub(1, 240):gsub("[\192-\255][\128-\191]*$", "")
            local sp = cut:match("^.*(), ")
            if sp and sp > 60 then cut = cut:sub(1, sp) end
        end
        SendChatMessage(cut, chan)
        text = text:sub(#cut + 1):gsub("^[%s,]+", "")
    end
end

function F:Announce(entry, channel)
    if not entry then return end
    local chan = string.upper(channel or "group")
    if chan == "GROUP" or chan == "RAID" or chan == "PARTY" then
        chan = C:GetGroupChannel()
        if not chan then return end
    end
    BM:SendLong("Centinela - " .. L.FAIL_TITLE .. ": " .. C.StripCodes(F:Header(entry)), chan)
    local lines = F:BuildLines(entry, true)
    for i = 1, math.min(#lines, db().maxPrint) do BM:SendLong(lines[i], chan) end
end

function F:GetHistory() return BM.global.fails end
function F:ClearHistory() wipe(BM.global.fails) end


-------------------------------------------------------------------------------
-- Ventana del informe: se abre sola al acabar el jefe; /cen informe la vuelve a abrir
-------------------------------------------------------------------------------
local W, pos = nil, 1
local function Crear()
    local K = C.Kit
    W = K:Window("CentinelaInformeJefe", 560, 440, L.FAIL_TITLE)
    local c = W.content
    W.cab = K:Text(c, 13); W.cab:SetPoint("TOPLEFT", 4, -4); W.cab:SetPoint("TOPRIGHT", -8, -4)
    W.sf = K:Scroll(c); W.sf:SetPoint("TOPLEFT", 4, -28); W.sf:SetPoint("BOTTOMRIGHT", -4, 36)
    W.txt = K:Text(W.sf.child, 12); W.txt:SetPoint("TOPLEFT", 2, -2); W.txt:SetJustifyV("TOP"); W.txt:SetSpacing(4)
    W.ant = K:Button(c, "<", 28, 24); W.ant:SetPoint("BOTTOMLEFT", 4, 4)
    W.ant:SetScript("OnClick", function() F:ShowWindow(pos + 1) end)
    W.sig = K:Button(c, ">", 28, 24); W.sig:SetPoint("LEFT", W.ant, "RIGHT", 4, 0)
    W.sig:SetScript("OnClick", function() F:ShowWindow(pos - 1) end)
    W.num = K:Text(c, 11, BM.COLORS.dim); W.num:SetPoint("LEFT", W.sig, "RIGHT", 8, 0)
    local borra = K:Button(c, L.FAIL_BTN_CLEAR, 130, 24, "red"); borra:SetPoint("BOTTOMRIGHT", -4, 4)
    borra:SetScript("OnClick", function() F:ClearHistory(); F:ShowWindow(1) end)
    local di = K:Button(c, L.FAIL_BTN_ANNOUNCE, 140, 24); di:SetPoint("RIGHT", borra, "LEFT", -6, 0)
    di:SetScript("OnClick", function() local e = F:GetHistory()[pos]; if e then F:Announce(e, "group") end end)
end
function F:ShowWindow(i)
    if not C.Kit then return end
    if not W then Crear() end
    local h = F:GetHistory()
    pos = math.max(1, math.min(math.max(1, #h), i or 1))
    local e = h[pos]
    W.cab:SetText(e and F:Header(e) or "")
    W.txt:SetWidth(510)
    W.txt:SetText(e and table.concat(F:BuildLines(e), "\n") or ("|cff999999" .. L.FAIL_EMPTY .. "|r"))
    W.num:SetText(#h > 0 and string.format(L.FAIL_POS, pos, #h) or "")
    if pos < #h then W.ant:Enable() else W.ant:Disable() end
    if pos > 1 then W.sig:Enable() else W.sig:Disable() end
    W:Show()
    W.sf:SetChildHeight((W.txt:GetStringHeight() or 10) + 8); W.sf:ScrollToTop()
end
function F:ToggleWindow() if W and W:IsShown() then W:Hide() else F:ShowWindow(1) end end

function F:Init()
    BM:OnGroupDeath(function(name)
        if not next(F.sessions) or not db().deaths then return end
        local hit, now = lastHit[name], GetTime()
        for _, s in pairs(F.sessions) do
            local d = { name = name, t = now - s.start }
            if hit and now - hit.at < 6 then d.spell, d.amount, d.source = hit.spell, hit.amount, hit.source end
            s.deaths[#s.deaths + 1] = d
        end
    end)
    BM:OnLog({ "SWING_DAMAGE", "SPELL_DAMAGE", "SPELL_PERIODIC_DAMAGE", "RANGE_DAMAGE", "ENVIRONMENTAL_DAMAGE",
               "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, OnCombatLog)
end
