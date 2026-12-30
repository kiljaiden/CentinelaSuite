--[[
    Centinela UI - Grupos (3.3.5): buscador de bandas con emparejamiento por GS y grupos personalizados
    El servidor 3.3.5 no tiene ni lo uno ni lo otro: lo hacen entre sí los jugadores que llevan Centinela.
      * Canal oculto "ComunidadWargames", común a los addons sin familia (SendChatMessage CHANNEL, oculto en el chat con un filtro) para anunciar:
          Q  en cola de banda        X  sale de la cola        F  banda formándose (abierta)
          C  banda cerrada (llena)   L  anuncio de grupo       D  anuncio retirado     R  pide anuncios
      * Susurros de addon (prefijo CENLFG) para solicitar, invitar, rechazar y avisar del emparejamiento.
    Emparejamiento: entre los que están en cola de una misma banda con GS suficiente organiza el de más GS (o quien
    ya esté formando). Elige a los de GS más parecido al suyo para cada rol, los avisa y los invita; la invitación
    se acepta sola porque el jugador se apuntó. La banda arranca con tanques + sanadores + la mitad del daño, sigue
    sumando de la cola y al llenarse se cierra.
    GS: cálculo propio con la fórmula pública de GearScore (por casilla, calidad y nivel de objeto).
]]
local addon = Centinela_UI
if not addon then return end

local G = { listeners = {} }
addon.Groups = G

local CHANNEL, TAG, PREFIX = "ComunidadWargames", "CNG1", "CENLFG"
local SEP = "~"
local HEARTBEAT, LIST_EVERY, STALE_Q, STALE_L, INVITE_WAIT = 25, 40, 80, 150, 70

local isES = GetLocale() == "esES" or GetLocale() == "esMX"
local function T(es, en) return isES and es or en end

-------------------------------------------------------------------------------
-- Actividades
-------------------------------------------------------------------------------
-- raid = sale en el buscador de bandas (emparejamiento); todas salen en grupos personalizados
local ACTS = {
    { key = "ICC10N", size = 10, gs = 5400, raid = true, es = "Ciudadela de la Corona de Hielo (10 normal)", en = "Icecrown Citadel (10 normal)" },
    { key = "ICC25N", size = 25, gs = 5600, raid = true, es = "Ciudadela de la Corona de Hielo (25 normal)", en = "Icecrown Citadel (25 normal)" },
    { key = "ICC10H", size = 10, gs = 5800, raid = true, es = "Ciudadela de la Corona de Hielo (10 heroico)", en = "Icecrown Citadel (10 heroic)" },
    { key = "ICC25H", size = 25, gs = 6000, raid = true, es = "Ciudadela de la Corona de Hielo (25 heroico)", en = "Icecrown Citadel (25 heroic)" },
    { key = "RS10N", size = 10, gs = 5500, raid = true, es = "El Sagrario Rubí (10 normal)", en = "The Ruby Sanctum (10 normal)" },
    { key = "RS25N", size = 25, gs = 5700, raid = true, es = "El Sagrario Rubí (25 normal)", en = "The Ruby Sanctum (25 normal)" },
    { key = "TOC10N", size = 10, gs = 4800, raid = true, es = "Prueba del Cruzado (10 normal)", en = "Trial of the Crusader (10 normal)" },
    { key = "TOC25N", size = 25, gs = 5000, raid = true, es = "Prueba del Cruzado (25 normal)", en = "Trial of the Crusader (25 normal)" },
    { key = "TOC10H", size = 10, gs = 5200, raid = true, es = "Prueba del Gran Cruzado (10)", en = "Trial of the Grand Crusader (10)" },
    { key = "TOC25H", size = 25, gs = 5400, raid = true, es = "Prueba del Gran Cruzado (25)", en = "Trial of the Grand Crusader (25)" },
    { key = "ULD10", size = 10, gs = 4500, raid = true, es = "Ulduar (10)", en = "Ulduar (10)" },
    { key = "ULD25", size = 25, gs = 4800, raid = true, es = "Ulduar (25)", en = "Ulduar (25)" },
    { key = "VOA10", size = 10, gs = 4600, raid = true, es = "La Cámara de Archavon (10)", en = "Vault of Archavon (10)" },
    { key = "VOA25", size = 25, gs = 5000, raid = true, es = "La Cámara de Archavon (25)", en = "Vault of Archavon (25)" },
    { key = "ONY10", size = 10, gs = 4400, raid = true, es = "Guarida de Onyxia (10)", en = "Onyxia's Lair (10)" },
    { key = "ONY25", size = 25, gs = 4800, raid = true, es = "Guarida de Onyxia (25)", en = "Onyxia's Lair (25)" },
    { key = "NAXX10", size = 10, gs = 3800, raid = true, es = "Naxxramas (10)", en = "Naxxramas (10)" },
    { key = "NAXX25", size = 25, gs = 4200, raid = true, es = "Naxxramas (25)", en = "Naxxramas (25)" },
    { key = "OS10", size = 10, gs = 3800, raid = true, es = "El Sagrario Obsidiana (10)", en = "The Obsidian Sanctum (10)" },
    { key = "OS25", size = 25, gs = 4200, raid = true, es = "El Sagrario Obsidiana (25)", en = "The Obsidian Sanctum (25)" },
    { key = "HC5", size = 5, gs = 3500, es = "Mazmorra heroica", en = "Heroic dungeon" },
    { key = "HCICC5", size = 5, gs = 4800, es = "Mazmorras de la Ciudadela (heroico)", en = "Frozen Halls (heroic)" },
    { key = "QUEST", size = 5, gs = 0, es = "Misiones", en = "Quests" },
    { key = "WG", size = 40, gs = 0, es = "Conquista del Invierno", en = "Wintergrasp" },
    { key = "PVP", size = 10, gs = 0, es = "JcJ (campos y arenas)", en = "PvP (battlegrounds, arenas)" },
    { key = "OTHER", size = 40, gs = 0, es = "Otra actividad", en = "Other activity" },
}
local BY_KEY = {}
for _, a in ipairs(ACTS) do a.name = isES and a.es or a.en; BY_KEY[a.key] = a end
G.ACTS, G.BY_KEY = ACTS, BY_KEY

-- Composición de las bandas emparejadas
function G.Comp(size)
    if size >= 25 then return { TANK = 3, HEALER = 6, DAMAGER = 16 } end
    if size >= 10 then return { TANK = 2, HEALER = 3, DAMAGER = 5 } end
    return { TANK = 1, HEALER = 1, DAMAGER = 3 }
end
-- Para arrancar: todos los tanques y sanadores y la mitad del daño
local function StartComp(size)
    local c = G.Comp(size)
    return { TANK = c.TANK, HEALER = c.HEALER, DAMAGER = math.ceil(c.DAMAGER / 2) }
end

-------------------------------------------------------------------------------
-- GearScore y nivel de objeto
-------------------------------------------------------------------------------
local SLOT_MOD = {
    INVTYPE_HEAD = 1, INVTYPE_NECK = 0.5625, INVTYPE_SHOULDER = 0.75, INVTYPE_CHEST = 1, INVTYPE_ROBE = 1,
    INVTYPE_WAIST = 0.75, INVTYPE_LEGS = 1, INVTYPE_FEET = 0.75, INVTYPE_WRIST = 0.5625, INVTYPE_HAND = 0.75,
    INVTYPE_FINGER = 0.5625, INVTYPE_TRINKET = 0.5625, INVTYPE_CLOAK = 0.5625, INVTYPE_WEAPON = 1, INVTYPE_SHIELD = 1,
    INVTYPE_2HWEAPON = 2, INVTYPE_WEAPONMAINHAND = 1, INVTYPE_WEAPONOFFHAND = 1, INVTYPE_HOLDABLE = 1,
    INVTYPE_RANGED = 0.3164, INVTYPE_THROWN = 0.3164, INVTYPE_RANGEDRIGHT = 0.3164, INVTYPE_RELIC = 0.3164,
}
local FORMULA = {
    A = { [4] = { 91.45, 0.65 }, [3] = { 81.375, 0.8125 }, [2] = { 73, 1 } },
    B = { [4] = { 26, 1.2 }, [3] = { 0.75, 1.8 }, [2] = { 8, 2 }, [1] = { 0, 2.25 } },
}
local SCALE = 1.8618

local function ItemScore(link)
    local _, _, rarity, ilvl, _, _, _, _, equip = GetItemInfo(link)
    local mod = equip and SLOT_MOD[equip]
    if not (rarity and ilvl and mod) then return 0, ilvl or 0, equip end
    local q = 1
    if rarity == 5 then q = 1.3; rarity = 4
    elseif rarity <= 1 then q = 0.005; rarity = 2
    elseif rarity == 7 then rarity = 3; ilvl = 187.05 end
    local f = (ilvl > 120 and FORMULA.A or FORMULA.B)[rarity]
    if not f then return 0, ilvl, equip end
    local s = math.floor((ilvl - f[1]) / f[2] * mod * SCALE * q)
    return math.max(0, s), ilvl, equip
end

-- GS y nivel de objeto medio de una unidad (el jugador, o alguien inspeccionado)
function G.GearScore(unit)
    unit = unit or "player"
    local total, levels, count = 0, 0, 0
    local _, class = UnitClass(unit)
    local main, off = GetInventoryItemLink(unit, 16), GetInventoryItemLink(unit, 17)
    local titan = main and off and select(9, GetItemInfo(main)) == "INVTYPE_2HWEAPON" and select(9, GetItemInfo(off)) == "INVTYPE_2HWEAPON"
    for slot = 1, 18 do
        if slot ~= 4 then
            local link = GetInventoryItemLink(unit, slot)
            if link then
                local s, ilvl, equip = ItemScore(link)
                if titan and (slot == 16 or slot == 17) then s = s * 0.5 end
                if class == "HUNTER" then
                    if slot == 16 or slot == 17 then s = s * 0.3164 elseif slot == 18 then s = s * 5.3224 end
                end
                total = total + s
                local n = (equip == "INVTYPE_2HWEAPON" and slot == 16 and not off) and 2 or 1
                levels, count = levels + (ilvl or 0) * n, count + n
            end
        end
    end
    return math.floor(total), count > 0 and math.floor(levels / 17 + 0.5) or 0
end

-------------------------------------------------------------------------------
-- Estado
-------------------------------------------------------------------------------
G.me = UnitName("player")
G.queued = {}        -- act -> name -> { roles = "THD", gs, ilvl, class, t }
G.forming = {}       -- act -> organizador que está formando (F) { name, gs, need = {T,H,D}, t }
G.listings = {}      -- gid -> anuncio
G.applicants = {}    -- name -> solicitud a mi anuncio
G.applied = {}       -- gid -> "pending" | "invited" | "declined"
G.acceptFrom = {}    -- name -> caducidad (aceptar su invitación sin preguntar)
G.myQueue = nil      -- { act, roles = {TANK=..}, since }
G.myListing = nil
G.org = nil          -- yo organizo: { act, size, members = {name = role}, invited = {name = {role, t}}, closed }
G.status = ""

function G:On(f) self.listeners[#self.listeners + 1] = f end
function G:Fire() for _, f in ipairs(self.listeners) do pcall(f) end end

local function Clean(s, n)
    s = tostring(s or ""):gsub("[~|\n\r]", " ")
    return s:sub(1, n or 60)
end

local function RolesString(r)
    return (r.TANK and "T" or "") .. (r.HEALER and "H" or "") .. (r.DAMAGER and "D" or "")
end
local ROLE_OF = { T = "TANK", H = "HEALER", D = "DAMAGER" }

-------------------------------------------------------------------------------
-- Envío
-------------------------------------------------------------------------------
local function ChannelId()
    local id = GetChannelName(CHANNEL)
    if id and id > 0 then return id end
end

local function Broadcast(...)
    local id = ChannelId()
    if not id then return end
    local msg = table.concat({ TAG, ... }, SEP)
    local C = ComunidadWargamesCanal      -- en 3.3.5a, la cola común (Canal.lua); en las demás versiones, directo
    if C then C:Enviar(msg:sub(1, 250)) else SendChatMessage(msg:sub(1, 250), "CHANNEL", nil, id) end
end

local function Whisper(target, ...)
    if not target or target == G.me then return end
    SendAddonMessage(PREFIX, table.concat({ ... }, SEP), "WHISPER", target)
end

local function GroupSize()
    local r = GetNumRaidMembers()
    if r > 0 then return r end
    return GetNumPartyMembers() + 1
end

local function InGroupWith(name)
    for i = 1, GetNumRaidMembers() do if UnitName("raid" .. i) == name then return true end end
    for i = 1, GetNumPartyMembers() do if UnitName("party" .. i) == name then return true end end
    return false
end

-------------------------------------------------------------------------------
-- Buscador de bandas
-------------------------------------------------------------------------------
function G:Queue(act, roles)
    local a = BY_KEY[act]
    if not a then return false end
    if not (roles.TANK or roles.HEALER or roles.DAMAGER) then return false, T("Elige al menos un rol.", "Choose at least one role.") end
    local gs = G.GearScore()
    if gs < a.gs then return false, string.format(T("Tu GS (%d) no llega al mínimo de %d.", "Your GS (%d) is below the minimum of %d."), gs, a.gs) end
    if GroupSize() > 1 then return false, T("Sal de tu grupo para entrar en la cola.", "Leave your group to queue.") end
    self.myQueue = { act = act, roles = roles, since = GetTime(), sent = 0 }
    self.status = T("En cola. Esperando jugadores con un GS parecido...", "Queued. Waiting for players with a similar GS...")
    self:Tick(true)
    self:Fire()
    return true
end

function G:LeaveQueue()
    if self.myQueue then Broadcast("X", self.myQueue.act) end
    self.myQueue = nil
    self.status = ""
    self:Fire()
end

-- El organizador cierra su banda (llena, o a mano)
function G:CloseRaid()
    local o = self.org
    if not o then return end
    local names = {}
    for n in pairs(o.members) do names[#names + 1] = n end
    Broadcast("C", o.act, table.concat(names, ","))
    o.closed = true
    self.org = nil
    self.myQueue = nil
    self.status = string.format(T("Banda de %s cerrada: %d jugadores.", "%s raid closed: %d players."), BY_KEY[o.act].name, #names)
    self:Fire()
end

local function Need(o)
    local comp, have = G.Comp(o.size), { TANK = 0, HEALER = 0, DAMAGER = 0 }
    for _, role in pairs(o.members) do have[role] = have[role] + 1 end
    for _, inv in pairs(o.invited) do have[inv.role] = have[inv.role] + 1 end
    return { TANK = comp.TANK - have.TANK, HEALER = comp.HEALER - have.HEALER, DAMAGER = comp.DAMAGER - have.DAMAGER }
end

-- Elige jugadores de la cola para los huecos, los de GS más parecido al del organizador primero
local function Pick(act, need, myGs, exclude)
    local list = {}
    for name, e in pairs(G.queued[act] or {}) do
        if not exclude[name] and e.gs >= BY_KEY[act].gs then list[#list + 1] = { name = name, e = e } end
    end
    table.sort(list, function(a, b) return math.abs(a.e.gs - myGs) < math.abs(b.e.gs - myGs) end)
    local picked = {}
    for _, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
        for _, c in ipairs(list) do
            if need[role] <= 0 then break end
            if not c.used and c.e.roles:find(role:sub(1, 1)) then
                c.used = true; need[role] = need[role] - 1
                picked[#picked + 1] = { name = c.name, role = role }
            end
        end
    end
    return picked
end

local function MyRole(roles, need)
    for _, r in ipairs({ "TANK", "HEALER", "DAMAGER" }) do if roles[r] and (need[r] or 0) > 0 then return r end end
end

-- ¿Organizo yo? El que ya forma esa banda manda; si no hay, el de más GS (empate: el nombre)
local function Organizer(act, myGs)
    local f = G.forming[act]
    if f and GetTime() - f.t < STALE_Q then return f.name end
    local best, bestGs = G.me, myGs
    for name, e in pairs(G.queued[act] or {}) do
        if e.gs >= BY_KEY[act].gs and (e.gs > bestGs or (e.gs == bestGs and name < best)) then best, bestGs = name, e.gs end
    end
    return best
end

local function Invite(o, name, role)
    o.invited[name] = { role = role, t = GetTime() }
    Whisper(name, "MATCH", o.act, role)
    if GetNumRaidMembers() == 0 and GetNumPartyMembers() >= 1 then ConvertToRaid() end
    if GetNumRaidMembers() > 0 or GetNumPartyMembers() + 1 + G.PendingCount(o) < 5 then
        InviteUnit(name)
        o.invited[name].sent = true
    end
end

function G.PendingCount(o)
    local n = 0
    for _, inv in pairs(o.invited) do if inv.sent then n = n + 1 end end
    return n
end

function G:TryForm(myGs)
    local q = self.myQueue
    local a = BY_KEY[q.act]
    local o = self.org
    if not o then
        -- ¿hay bastante gente para arrancar?
        local start = StartComp(a.size)
        local myRole = MyRole(q.roles, start)
        if not myRole then return end
        local need = { TANK = start.TANK, HEALER = start.HEALER, DAMAGER = start.DAMAGER }
        need[myRole] = need[myRole] - 1
        local probe = { TANK = need.TANK, HEALER = need.HEALER, DAMAGER = need.DAMAGER }
        local picked = Pick(q.act, probe, myGs, { [self.me] = true })
        if probe.TANK > 0 or probe.HEALER > 0 or probe.DAMAGER > 0 then
            self.status = T("En cola. Aún no hay bastantes jugadores para arrancar la banda.", "Queued. Not enough players to start the raid yet.")
            return
        end
        o = { act = q.act, size = a.size, members = { [self.me] = myRole }, invited = {}, gs = myGs }
        self.org = o
        for _, p in ipairs(picked) do Invite(o, p.name, p.role) end
    else
        local need = Need(o)
        local exclude = { [self.me] = true }
        for n in pairs(o.members) do exclude[n] = true end
        for n in pairs(o.invited) do exclude[n] = true end
        for _, p in ipairs(Pick(o.act, need, myGs, exclude)) do Invite(o, p.name, p.role) end
    end
end

-- Mantenimiento del organizador: quién entró, invitaciones pendientes y caducadas, cierre al llenarse
function G:OrgTick()
    local o = self.org
    if not o then return end
    for name, inv in pairs(o.invited) do
        if InGroupWith(name) then
            o.members[name] = inv.role; o.invited[name] = nil
        elseif inv.sent and GetTime() - inv.t > INVITE_WAIT then
            o.invited[name] = nil
            if self.queued[o.act] then self.queued[o.act][name] = nil end
        elseif not inv.sent and (GetNumRaidMembers() > 0 or GetNumPartyMembers() + 1 + G.PendingCount(o) < 5) then
            if GetNumRaidMembers() == 0 and GetNumPartyMembers() >= 1 then ConvertToRaid() end
            InviteUnit(name); inv.sent = true; inv.t = GetTime()
        end
    end
    for name in pairs(o.members) do
        if name ~= self.me and not InGroupWith(name) and GroupSize() > 1 then o.members[name] = nil end
    end
    local count = 0
    for _ in pairs(o.members) do count = count + 1 end
    local need = Need(o)
    if count >= o.size or (need.TANK <= 0 and need.HEALER <= 0 and need.DAMAGER <= 0 and next(o.invited) == nil) then
        self:CloseRaid()
        return
    end
    self.status = string.format(T("Formando %s: %d/%d. Faltan %d tanques, %d sanadores y %d de daño.",
        "Forming %s: %d/%d. Missing %d tanks, %d healers, %d damage."), BY_KEY[o.act].name, count, o.size,
        math.max(0, need.TANK), math.max(0, need.HEALER), math.max(0, need.DAMAGER))
end

-------------------------------------------------------------------------------
-- Grupos personalizados
-------------------------------------------------------------------------------
function G:CreateListing(def)
    local a = BY_KEY[def.act]
    if not a then return false end
    local gs = G.GearScore()
    self.myListing = { gid = self.me .. "-" .. time(), act = def.act, title = Clean(def.title, 40), note = Clean(def.note, 70),
                       minGs = tonumber(def.minGs) or 0, need = { TANK = def.tank or 0, HEALER = def.heal or 0, DAMAGER = def.dps or 0 },
                       max = a.size, gs = gs, sent = 0 }
    wipe(self.applicants)
    self:SendListing(true)
    self:Fire()
    return true
end

function G:Delist()
    if self.myListing then Broadcast("D", self.myListing.gid) end
    self.myListing = nil
    wipe(self.applicants)
    self:Fire()
end

function G:SendListing(now)
    local l = self.myListing
    if not l then return end
    if not now and GetTime() - l.sent < LIST_EVERY then return end
    l.sent = GetTime()
    Broadcast("L", l.gid, l.act, l.minGs, l.need.TANK, l.need.HEALER, l.need.DAMAGER, GroupSize(), l.max, l.gs, l.title, l.note)
end

function G:Apply(gid, roles, comment)
    local l = self.listings[gid]
    if not l then return end
    local gs, ilvl = G.GearScore()
    local _, class = UnitClass("player")
    Whisper(l.leader, "APPLY", gid, RolesString(roles), gs, ilvl, class or "", Clean(comment, 60))
    self.applied[gid] = "pending"
    self:Fire()
end

function G:CancelApply(gid)
    local l = self.listings[gid]
    if l then Whisper(l.leader, "CANCEL", gid) end
    self.applied[gid] = nil
    self:Fire()
end

function G:InviteApplicant(name, role)
    local a = self.applicants[name]
    local l = self.myListing
    if not a or not l then return end
    Whisper(name, "INVITE", l.gid)
    if GetNumRaidMembers() == 0 and GroupSize() >= 5 then ConvertToRaid() end
    if GetNumRaidMembers() == 0 and GetNumPartyMembers() >= 1 and l.max > 5 then ConvertToRaid() end
    InviteUnit(name)
    a.status = "invited"
    role = role or (a.roles:sub(1, 1) ~= "" and ROLE_OF[a.roles:sub(1, 1)])
    if role and l.need[role] and l.need[role] > 0 then l.need[role] = l.need[role] - 1 end
    self:SendListing(true)
    self:Fire()
end

function G:DeclineApplicant(name)
    local l = self.myListing
    if not l or not self.applicants[name] then return end
    Whisper(name, "DECLINE", l.gid)
    self.applicants[name] = nil
    self:Fire()
end

function G:RequestListings()
    if (self.lastRequest or 0) > GetTime() - 10 then return end
    self.lastRequest = GetTime()
    Broadcast("R")
end

-------------------------------------------------------------------------------
-- Recepción
-------------------------------------------------------------------------------
local function Split(msg)
    local t = {}
    for part in (msg .. SEP):gmatch("(.-)" .. SEP) do t[#t + 1] = part end
    return t
end

local function OnChannel(msg, sender)
    if sender == G.me then return end
    local p = Split(msg)
    local kind = p[2]
    local now = GetTime()
    if kind == "Q" then
        local act = p[3]
        if not BY_KEY[act] then return end
        G.queued[act] = G.queued[act] or {}
        G.queued[act][sender] = { roles = p[4] or "", gs = tonumber(p[5]) or 0, ilvl = tonumber(p[6]) or 0, class = p[7], t = now }
    elseif kind == "X" then
        if G.queued[p[3]] then G.queued[p[3]][sender] = nil end
    elseif kind == "F" then
        local act = p[3]
        if not BY_KEY[act] then return end
        G.forming[act] = { name = sender, gs = tonumber(p[4]) or 0, need = { tonumber(p[5]) or 0, tonumber(p[6]) or 0, tonumber(p[7]) or 0 }, t = now }
        if G.queued[act] then G.queued[act][sender] = nil end
    elseif kind == "C" then
        local act = p[3]
        if G.forming[act] and G.forming[act].name == sender then G.forming[act] = nil end
        for name in (p[4] or ""):gmatch("[^,]+") do if G.queued[act] then G.queued[act][name] = nil end end
    elseif kind == "L" then
        local gid = p[3]
        if not gid or not BY_KEY[p[4]] then return end
        G.listings[gid] = { gid = gid, leader = sender, act = p[4], minGs = tonumber(p[5]) or 0,
            need = { TANK = tonumber(p[6]) or 0, HEALER = tonumber(p[7]) or 0, DAMAGER = tonumber(p[8]) or 0 },
            cur = tonumber(p[9]) or 1, max = tonumber(p[10]) or 5, gs = tonumber(p[11]) or 0, title = p[12] or "", note = p[13] or "", t = now }
    elseif kind == "D" then
        G.listings[p[3] or ""] = nil
    elseif kind == "R" then
        if G.myListing then
            -- respuesta escalonada para no contestar todos a la vez
            G.replyAt = now + math.random() * 3
        end
    end
    G:Fire()
end

local function OnWhisper(msg, sender)
    local p = Split(msg)
    local kind = p[1]
    if kind == "MATCH" then
        -- solo si estoy en esa cola: entonces su invitación se acepta sola
        if G.myQueue and G.myQueue.act == p[2] then
            G.acceptFrom[sender] = GetTime() + 120
            G.status = string.format(T("¡Emparejado! %s te invita a %s como %s.", "Matched! %s is inviting you to %s as %s."),
                sender, BY_KEY[p[2]].name, _G[p[3] or ""] or "")
        end
    elseif kind == "APPLY" then
        local l = G.myListing
        if not l or l.gid ~= p[2] then return end
        G.applicants[sender] = { roles = p[3] or "", gs = tonumber(p[4]) or 0, ilvl = tonumber(p[5]) or 0, class = p[6],
                                 comment = p[7] or "", t = GetTime(), status = "pending" }
        PlaySound("igPlayerInvite")
    elseif kind == "CANCEL" then
        G.applicants[sender] = nil
    elseif kind == "INVITE" then
        if G.applied[p[2]] then
            G.applied[p[2]] = "invited"
            G.acceptFrom[sender] = GetTime() + 120
        end
    elseif kind == "DECLINE" then
        if G.applied[p[2]] then G.applied[p[2]] = "declined" end
    end
    G:Fire()
end

-------------------------------------------------------------------------------
-- Bucle
-------------------------------------------------------------------------------
function G:Tick(force)
    local now = GetTime()
    for act, list in pairs(self.queued) do
        for name, e in pairs(list) do if now - e.t > STALE_Q then list[name] = nil end end
        if self.forming[act] and now - self.forming[act].t > STALE_Q then self.forming[act] = nil end
    end
    for gid, l in pairs(self.listings) do if now - l.t > STALE_L then self.listings[gid] = nil end end
    for name, t in pairs(self.acceptFrom) do if now > t then self.acceptFrom[name] = nil end end

    local q = self.myQueue
    if q then
        local myGs, myIlvl = G.GearScore()
        if self.org then
            self:OrgTick()
            if self.org and (force or now - q.sent > HEARTBEAT) then
                q.sent = now
                local n = Need(self.org)
                Broadcast("F", q.act, myGs, n.TANK, n.HEALER, n.DAMAGER)
            end
            if self.org then self:TryForm(myGs) end
        elseif GroupSize() > 1 then
            -- me invitaron y entré: fuera de la cola
            Broadcast("X", q.act)
            self.myQueue = nil
            self.status = T("Te has unido a la banda.", "You joined the raid.")
        else
            if force or now - q.sent > HEARTBEAT then
                q.sent = now
                local _, class = UnitClass("player")
                Broadcast("Q", q.act, RolesString(q.roles), myGs, myIlvl, class or "")
            end
            if Organizer(q.act, myGs) == self.me then self:TryForm(myGs) end
        end
    end
    if self.myListing then
        if self.replyAt and now >= self.replyAt then self.replyAt = nil; self:SendListing(true) else self:SendListing(false) end
        if GroupSize() >= self.myListing.max then self:Delist() end
    end
    self:Fire()
end

-------------------------------------------------------------------------------
-- Arranque, canal oculto y aceptar las invitaciones acordadas
-------------------------------------------------------------------------------
local function HideChannel()
    for i = 1, NUM_CHAT_WINDOWS or 7 do
        local cf = _G["ChatFrame" .. i]
        if cf and ChatFrame_RemoveChannel then ChatFrame_RemoveChannel(cf, CHANNEL) end
    end
end

local function OurChannel(name)
    return type(name) == "string" and name:lower():find(CHANNEL:lower(), 1, true) ~= nil
end

ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", function(_, _, msg, _, _, _, _, _, _, _, chan)
    if OurChannel(chan) or (type(msg) == "string" and msg:sub(1, #TAG + 1) == TAG .. SEP) then return true end
end)
for _, ev in ipairs({ "CHAT_MSG_CHANNEL_NOTICE", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE", "CHAT_MSG_CHANNEL_NOTICE_USER" }) do
    ChatFrame_AddMessageEventFilter(ev, function(_, _, _, _, _, chan, _, _, _, _, name)
        if OurChannel(chan) or OurChannel(name) then return true end
    end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        G.me = UnitName("player")
        self:RegisterEvent("CHAT_MSG_CHANNEL")
        self:RegisterEvent("CHAT_MSG_ADDON")
        self:RegisterEvent("PARTY_INVITE_REQUEST")
        self:RegisterEvent("PARTY_MEMBERS_CHANGED")
        self:RegisterEvent("RAID_ROSTER_UPDATE")
        -- unirse al canal un poco después: los canales generales tienen que ocupar sus números antes
        addon:After(8, function()
            local C = ComunidadWargamesCanal
            if C then C:Usar("Centinela_UI") return end
            if JoinTemporaryChannel then JoinTemporaryChannel(CHANNEL, "comunidadwg") else JoinChannelByName(CHANNEL, "comunidadwg") end
            addon:After(1, HideChannel)
        end)
        local acc = 0
        self:SetScript("OnUpdate", function(_, e)
            acc = acc + e
            if acc < 3 then return end
            acc = 0
            G:Tick(false)
        end)
        return
    end
    if event == "CHAT_MSG_CHANNEL" then
        local msg, sender, _, _, _, _, _, _, chan = ...
        if OurChannel(chan) and type(msg) == "string" and msg:sub(1, #TAG + 1) == TAG .. SEP then OnChannel(msg, sender) end
    elseif event == "CHAT_MSG_ADDON" then
        local prefix, msg, dist, sender = ...
        if prefix == PREFIX and dist == "WHISPER" then OnWhisper(msg, sender) end
    elseif event == "PARTY_INVITE_REQUEST" then
        local from = ...
        if from and G.acceptFrom[from] then
            G.acceptFrom[from] = nil
            AcceptGroup()
            StaticPopup_Hide("PARTY_INVITE")
        end
    else
        if G.org then G:OrgTick() end
        G:Fire()
    end
end)
