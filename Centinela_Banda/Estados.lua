--[[
    Centinela Marcos de Banda - estados
    Cada estado mira la «foto» de la unidad (s) y dice si está activo y qué da: color, texto, icono, alfa o lista.
      E:Foto(marco)      toma la foto de la unidad real (el modo de prueba rellena la suya)
      E:Calcular(marco)  calcula los estados que usa algún indicador
    Estados: vida y colores, muerte y conexión, amenaza, objetivo, ratón, rango, pase de lista, marca, rol, líder,
    maná bajo, perjuicios por tipo y disipables, debuffs de banda, defensivos, HoTs y bufos de cada clase,
    «falta tu bufo» y los estados propios del usuario.
]]
local _, NS = ...
local B = NS.B
local L = NS.L

local E = { lista = {}, porKey = {}, usados = {}, nombres = {} }
B.Estados = E

local UnitHealth, UnitHealthMax, UnitPower, UnitPowerMax, UnitPowerType = UnitHealth, UnitHealthMax, UnitPower, UnitPowerMax, UnitPowerType
local UnitIsConnected, UnitIsDeadOrGhost, UnitIsGhost, UnitIsAFK = UnitIsConnected, UnitIsDeadOrGhost, UnitIsGhost, UnitIsAFK
local UnitBuff, UnitDebuff, UnitGUID, UnitName, UnitClass, UnitIsPlayer = UnitBuff, UnitDebuff, UnitGUID, UnitName, UnitClass, UnitIsPlayer
local GetTime, floor, format = GetTime, math.floor, string.format

-------------------------------------------------------------------------------
-- Registro
-------------------------------------------------------------------------------
-- d = { key, nombre, grupo, capac = { color, texto, icono, alfa, lista }, cfg = {defaults}, Get = fn(s, cfg, o), Lista = fn(s, cfg, add) }
function E:Def(d)
    if self.porKey[d.key] then return end
    self.porKey[d.key] = d
    self.lista[#self.lista + 1] = d
    local def = B.DEFAULTS.profile.estados
    def[d.key] = d.cfg or {}
end

function E:Cfg(key)
    local p = B:P()
    local t = p and p.estados[key]
    if not t then
        t = {}
        if p then p.estados[key] = t end
        local d = self.porKey[key]
        if d and d.cfg then B.C_Fill(t, d.cfg) end
    end
    return t
end
B.C_Fill = Centinela.FillDefaults

local function Col(o, c, a)
    local r, g, b, aa = B.Color(c)
    o.r, o.g, o.b, o.a = r, g, b, a or aa
end

-------------------------------------------------------------------------------
-- Nombres de hechizos
-------------------------------------------------------------------------------
local function Nombre(id)
    local n = GetSpellInfo(id)
    return n
end

local function ConjuntoIds(ids)
    local set = {}
    for _, id in ipairs(ids or {}) do
        local n = Nombre(id)
        if n then set[n] = true end
    end
    return set
end

-- Texto «Renovar; 139; Escudo» -> conjunto de nombres
function E.ConjuntoTexto(txt)
    local set, n = {}, 0
    for parte in string.gmatch(txt or "", "[^;,\n]+") do
        parte = strtrim(parte)
        if parte ~= "" then
            local id = tonumber(parte)
            local nom = id and Nombre(id) or parte
            if nom then set[nom] = true; n = n + 1 end
        end
    end
    return set, n
end

-------------------------------------------------------------------------------
-- La foto de una unidad
-------------------------------------------------------------------------------
local function NuevaFoto()
    return { buffs = {}, debuffs = {}, nb = 0, nd = 0 }
end
E.NuevaFoto = NuevaFoto

local function Aura(lista, i)
    local a = lista[i]
    if not a then a = {}; lista[i] = a end
    return a
end

local MIOS = { player = true, pet = true, vehicle = true }

local function LeerAuras(s, unit)
    local nb, nd = 0, 0
    for i = 1, 40 do
        local name, _, icon, count, dtype, dur, exp, caster, _, _, spellId = UnitBuff(unit, i)
        if not name then break end
        nb = nb + 1
        local a = Aura(s.buffs, nb)
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = name, icon, count or 0, dtype, dur or 0, exp or 0, MIOS[caster or ""] or false, spellId
    end
    -- los que puedo disipar yo (el filtro RAID del juego ya tiene en cuenta clase y talentos)
    local disp = s.disp
    if not disp then disp = {}; s.disp = disp else wipe(disp) end
    for i = 1, 40 do
        local name, _, _, _, dtype = UnitDebuff(unit, i, "RAID")
        if not name then break end
        disp[name .. (dtype or "")] = true
    end
    for i = 1, 40 do
        local name, _, icon, count, dtype, dur, exp, caster, _, _, spellId = UnitDebuff(unit, i)
        if not name then break end
        nd = nd + 1
        local a = Aura(s.debuffs, nd)
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = name, icon, count or 0, dtype, dur or 0, exp or 0, MIOS[caster or ""] or false, spellId
        a.disipable = (dtype and disp[name .. dtype]) and true or false
    end
    s.nb, s.nd = nb, nd
end

function E:Foto(marco)
    local unit = marco.unidad
    local s = marco.foto
    if not s then s = NuevaFoto(); marco.foto = s end
    s.unit = unit
    if not unit or not UnitExists(unit) then s.existe = false; return s end
    s.existe = true
    s.guid = UnitGUID(unit)
    s.nombre = UnitName(unit)
    local _, clase = UnitClass(unit)
    s.clase = clase
    s.jugador = UnitIsPlayer(unit) and true or false
    s.vida, s.vidaMax = UnitHealth(unit) or 0, UnitHealthMax(unit) or 1
    if s.vidaMax <= 0 then s.vidaMax = 1 end
    s.conectado = UnitIsConnected(unit) and true or false
    s.muerto = UnitIsDeadOrGhost(unit) and true or false
    s.fantasma = s.muerto and UnitIsGhost(unit) and true or false
    s.afk = UnitIsAFK(unit) and true or false
    s.fingir = UnitIsFeignDeath and UnitIsFeignDeath(unit) and true or false
    if s.fingir then s.muerto = false end
    s.tipoPoder = UnitPowerType(unit)
    s.poder, s.poderMax = UnitPower(unit) or 0, UnitPowerMax(unit) or 0
    s.amenaza = UnitThreatSituation(unit) or 0
    s.objetivo = UnitIsUnit(unit, "target") and true or false
    s.raton = marco.encima and true or false
    s.rango = E:EnRango(unit)
    s.marca = GetRaidTargetIndex(unit)
    s.vehiculo = UnitHasVehicleUI and UnitHasVehicleUI(unit) and true or false
    s.controlado = UnitIsCharmed(unit) and s.jugador and true or false
    -- rol
    local tank, heal, dps
    if UnitGroupRolesAssigned then tank, heal, dps = UnitGroupRolesAssigned(unit) end
    s.rolTanque, s.rolSanador, s.rolDano = tank and true or false, heal and true or false, dps and true or false
    s.mt = GetPartyAssignment and GetPartyAssignment("MAINTANK", unit) and true or false
    s.ma = GetPartyAssignment and GetPartyAssignment("MAINASSIST", unit) and true or false
    s.lider = UnitIsPartyLeader and UnitIsPartyLeader(unit) and true or false
    s.ayudante = UnitIsRaidOfficer and UnitIsRaidOfficer(unit) and not s.lider and true or false
    s.ml = (B.mlGUID ~= nil and B.mlGUID == s.guid)
    s.listo = (B.listoActivo and GetReadyCheckStatus) and GetReadyCheckStatus(unit) or nil
    -- sanación entrante y absorciones
    s.sanacion, s.absorcion = 0, 0
    local hc = B.healComm
    if hc and s.guid then
        local ok, v = pcall(hc.GetHealAmount, hc, s.guid, hc.ALL_HEALS, GetTime() + 3)
        if ok and v then
            local okm, m = pcall(hc.GetHealModifier, hc, s.guid)
            s.sanacion = v * ((okm and m) or 1)
        end
    end
    local am = B.absorbs
    if am and am.Unit_Total and s.guid then
        local ok, v = pcall(am.Unit_Total, s.guid)
        if ok and v then s.absorcion = v end
    end
    LeerAuras(s, unit)
    return s
end

-- Rango: por hechizo si se eligió uno; si no, el rango de grupo del juego (~40 m)
function E:EnRango(unit)
    if UnitIsUnit(unit, "player") then return true end
    if not UnitIsVisible(unit) then return false end
    local cfg = self:Cfg("rango")
    local hz = cfg.hechizo
    if hz and hz ~= "" then
        local r = IsSpellInRange(hz, unit)
        if r ~= nil then return r == 1 end
    end
    -- en 3.3.5 UnitInRange da 1 si está cerca y nil si no (solo vale para el grupo)
    if UnitInRange and (UnitInParty(unit) or UnitInRaid(unit)) then
        return UnitInRange(unit) and true or false
    end
    return CheckInteractDistance(unit, 4) and true or false
end

-------------------------------------------------------------------------------
-- Cálculo
-------------------------------------------------------------------------------
local function Limpiar(o)
    o.activo, o.r, o.g, o.b, o.a = false, 1, 1, 1, 1
    o.texto, o.icono, o.tc, o.exp, o.dur, o.pilas, o.valor = nil, nil, nil, nil, nil, nil, nil
end

function E:Calcular(marco)
    local s = marco.foto
    local res = marco.res
    if not res then res = {}; marco.res = res end
    for key in pairs(self.usados) do
        local d = self.porKey[key]
        if d then
            local o = res[key]
            if not o then o = {}; res[key] = o end
            Limpiar(o)
            if s and s.existe and d.Get then
                local ok, act = pcall(d.Get, s, self:Cfg(key), o)
                o.activo = ok and act and true or false
            end
        end
    end
end

-- Lista de iconos de un estado (para la fila de iconos)
function E:Lista(marco, key, add)
    local d = self.porKey[key]
    local s = marco.foto
    if not d or not s or not s.existe then return end
    if d.Lista then
        d.Lista(s, self:Cfg(key), add)
    else
        local o = marco.res and marco.res[key]
        if o and o.activo and o.icono then add(o.icono, o.exp, o.dur, o.pilas, o.r, o.g, o.b, o.tc) end
    end
end

-- Qué estados hacen falta (los que tiene algún indicador encendido)
function E:Preparar()
    wipe(self.usados)
    local p = B:P()
    if not p then return end
    for _, ind in ipairs(B.IND) do
        local c = p.indicadores[ind.key]
        if c and c.activo then
            for key, prio in pairs(c.estados or {}) do
                if prio and self.porKey[key] then self.usados[key] = true end
            end
        end
    end
    self:PrepararAuras()
    self:PrepararZona()
end

-------------------------------------------------------------------------------
-- Ayudas de auras
-------------------------------------------------------------------------------
local function BuscarAura(lista, n, set, soloMio)
    for i = 1, n do
        local a = lista[i]
        if set[a.nombre] and (not soloMio or a.mio) then return a end
    end
end

local function DeAura(o, a)
    o.icono, o.exp, o.dur, o.pilas = a.icono, a.exp, a.dur, a.pilas
end

local function Pct(s) return s.vida / s.vidaMax end

local function FormatoNum(v)
    if v >= 1000000 then return format("%.1fM", v / 1000000)
    elseif v >= 10000 then return format("%.0fk", v / 1000)
    elseif v >= 1000 then return format("%.1fk", v / 1000) end
    return tostring(floor(v))
end
E.FormatoNum = FormatoNum

local function Vivo(s) return s.conectado and not s.muerto end

-------------------------------------------------------------------------------
-- Estados: vida y colores
-------------------------------------------------------------------------------
E:Def{ key = "clase", nombre = "Color de clase", grupo = "Colores", capac = { color = true },
    cfg = { mascota = { r = 0.3, g = 0.75, b = 0.3, a = 1 } },
    Get = function(s, cfg, o)
        local c = s.jugador and s.clase and RAID_CLASS_COLORS[s.clase]
        if c then o.r, o.g, o.b, o.a = c.r, c.g, c.b, 1 else Col(o, cfg.mascota) end
        return true
    end }

E:Def{ key = "oscuro", nombre = "Color fijo (oscuro)", grupo = "Colores", capac = { color = true },
    cfg = { color = { r = 0.16, g = 0.15, b = 0.14, a = 1 } },
    Get = function(s, cfg, o) Col(o, cfg.color); return true end }

E:Def{ key = "degradado", nombre = "Color por vida (verde a rojo)", grupo = "Colores", capac = { color = true },
    Get = function(s, cfg, o)
        local p = Pct(s)
        if p > 0.5 then o.r, o.g, o.b = (1 - p) * 2, 1, 0 else o.r, o.g, o.b = 1, p * 2, 0 end
        o.a = 1
        return true
    end }

E:Def{ key = "vidabaja", nombre = "Vida baja", grupo = "Vida", capac = { color = true },
    cfg = { color = { r = 1, g = 0.1, b = 0.1, a = 1 }, umbral = 0.35 },
    Get = function(s, cfg, o)
        if not Vivo(s) or Pct(s) > (cfg.umbral or 0.35) then return false end
        Col(o, cfg.color); return true
    end }

E:Def{ key = "deficit", nombre = "Vida que falta (-12k)", grupo = "Vida", capac = { texto = true },
    cfg = { umbral = 0.05, color = { r = 1, g = 1, b = 1, a = 1 } },
    Get = function(s, cfg, o)
        if not Vivo(s) then return false end
        local falta = s.vidaMax - s.vida
        if falta <= 0 or falta / s.vidaMax < (cfg.umbral or 0) then return false end
        o.texto = "-" .. FormatoNum(falta); Col(o, cfg.color)
        return true
    end }

E:Def{ key = "porcentaje", nombre = "Vida en porcentaje", grupo = "Vida", capac = { texto = true },
    cfg = { color = { r = 1, g = 1, b = 1, a = 1 }, ocultarLlena = true },
    Get = function(s, cfg, o)
        if not Vivo(s) then return false end
        local p = Pct(s)
        if cfg.ocultarLlena and p >= 1 then return false end
        o.texto = floor(p * 100 + 0.5) .. "%"; Col(o, cfg.color)
        return true
    end }

E:Def{ key = "vidaActual", nombre = "Vida actual (12.3k)", grupo = "Vida", capac = { texto = true },
    cfg = { color = { r = 1, g = 1, b = 1, a = 1 } },
    Get = function(s, cfg, o)
        if not Vivo(s) then return false end
        o.texto = FormatoNum(s.vida); Col(o, cfg.color)
        return true
    end }

E:Def{ key = "nombre", nombre = "Nombre", grupo = "Unidad", capac = { texto = true },
    cfg = { color = { r = 1, g = 1, b = 1, a = 1 } },
    Get = function(s, cfg, o)
        local n = s.nombre
        if not n then return false end
        local p = B:P()
        o.texto = B.Utf8Sub(n, p and p.aspecto.letras or 8)
        Col(o, cfg.color)
        return true
    end }

local function Simple(key, nombre, campo, texto, color, grupo)
    E:Def{ key = key, nombre = nombre, grupo = grupo or "Unidad", capac = { color = true, texto = true },
        cfg = { color = color },
        Get = function(s, cfg, o)
            if not s[campo] then return false end
            o.texto = texto; Col(o, cfg.color)
            return true
        end }
end
E:Def{ key = "muerto", nombre = "Muerto", grupo = "Unidad", capac = { color = true, texto = true },
    cfg = { color = { r = 0.6, g = 0.6, b = 0.6, a = 1 } },
    Get = function(s, cfg, o)
        if not s.muerto or s.fantasma then return false end
        o.texto = L.MUERTO; Col(o, cfg.color); return true
    end }
Simple("fantasma", "Fantasma", "fantasma", L.FANTASMA, { r = 0.6, g = 0.6, b = 0.8, a = 1 })
E:Def{ key = "desconectado", nombre = "Desconectado", grupo = "Unidad", capac = { color = true, texto = true },
    cfg = { color = { r = 0.5, g = 0.5, b = 0.5, a = 1 } },
    Get = function(s, cfg, o)
        if s.conectado then return false end
        o.texto = L.DESCONECTADO; Col(o, cfg.color); return true
    end }
Simple("afk", "Ausente (AFK)", "afk", L.AFK, { r = 1, g = 0.8, b = 0.2, a = 1 })
Simple("fingir", "Fingiendo muerte", "fingir", L.FINGIENDO, { r = 0.7, g = 0.9, b = 0.7, a = 1 })
Simple("vehiculo", "En vehículo", "vehiculo", L.VEHICULO, { r = 0.2, g = 0.7, b = 0.3, a = 1 })
Simple("controlado", "Controlado por el enemigo", "controlado", L.CONTROLADO, { r = 1, g = 0.1, b = 0.8, a = 1 })

E:Def{ key = "amenaza", nombre = "Amenaza (aggro)", grupo = "Combate", capac = { color = true, texto = true },
    cfg = { minimo = 1, color1 = { r = 1, g = 1, b = 0.3, a = 1 }, color2 = { r = 1, g = 0.55, b = 0, a = 1 },
        color3 = { r = 1, g = 0.05, b = 0.05, a = 1 } },
    Get = function(s, cfg, o)
        local t = s.amenaza or 0
        if t < (cfg.minimo or 1) or t < 1 then return false end
        Col(o, cfg["color" .. t] or cfg.color3)
        o.texto = "Aggro"
        return true
    end }

E:Def{ key = "objetivo", nombre = "Tu objetivo", grupo = "Combate", capac = { color = true },
    cfg = { color = { r = 1, g = 0.95, b = 0.8, a = 1 } },
    Get = function(s, cfg, o) if not s.objetivo then return false end Col(o, cfg.color); return true end }

E:Def{ key = "raton", nombre = "Bajo el ratón", grupo = "Combate", capac = { color = true },
    cfg = { color = { r = 0.78, g = 0.64, b = 0.35, a = 1 } },
    Get = function(s, cfg, o) if not s.raton then return false end Col(o, cfg.color); return true end }

E:Def{ key = "rango", nombre = "Fuera de alcance", grupo = "Combate", capac = { alfa = true },
    cfg = { hechizo = "" },
    Get = function(s, cfg, o)
        if s.rango then return false end
        local p = B:P()
        o.valor = p and p.aspecto.alfaRango or 0.4
        return true
    end }

E:Def{ key = "manabajo", nombre = "Maná bajo", grupo = "Vida", capac = { color = true },
    cfg = { color = { r = 0.2, g = 0.45, b = 1, a = 1 }, umbral = 0.2 },
    Get = function(s, cfg, o)
        if not Vivo(s) or s.tipoPoder ~= 0 or (s.poderMax or 0) <= 0 then return false end
        if s.poder / s.poderMax > (cfg.umbral or 0.2) then return false end
        Col(o, cfg.color); return true
    end }

-------------------------------------------------------------------------------
-- Iconos de grupo
-------------------------------------------------------------------------------
local LISTO_TEX = {
    ready = "Interface\\RaidFrame\\ReadyCheck-Ready",
    notready = "Interface\\RaidFrame\\ReadyCheck-NotReady",
    waiting = "Interface\\RaidFrame\\ReadyCheck-Waiting",
}
E:Def{ key = "listo", nombre = "Pase de lista", grupo = "Grupo", capac = { icono = true, color = true },
    Get = function(s, cfg, o)
        local tex = s.listo and LISTO_TEX[s.listo]
        if not tex then return false end
        o.icono = tex
        if s.listo == "ready" then o.r, o.g, o.b = 0.2, 1, 0.2 elseif s.listo == "notready" then o.r, o.g, o.b = 1, 0.2, 0.2 else o.r, o.g, o.b = 1, 0.85, 0.2 end
        return true
    end }

local MARCA_TC = {}
for i = 1, 8 do
    local col, fila = (i - 1) % 4, floor((i - 1) / 4)
    MARCA_TC[i] = { col * 0.25, col * 0.25 + 0.25, fila * 0.25, fila * 0.25 + 0.25 }
end
E:Def{ key = "marca", nombre = "Marca de banda", grupo = "Grupo", capac = { icono = true },
    Get = function(s, cfg, o)
        if not s.marca or not MARCA_TC[s.marca] then return false end
        o.icono = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"; o.tc = MARCA_TC[s.marca]
        return true
    end }

local ROLES = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
local TC_TANQUE, TC_SANA, TC_DANO = { 0, 19 / 64, 22 / 64, 41 / 64 }, { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, { 20 / 64, 39 / 64, 22 / 64, 41 / 64 }
E:Def{ key = "rol", nombre = "Rol (tanque, sanador, daño)", grupo = "Grupo", capac = { icono = true },
    cfg = { dano = false },
    Get = function(s, cfg, o)
        if s.rolTanque then o.icono, o.tc = ROLES, TC_TANQUE
        elseif s.rolSanador then o.icono, o.tc = ROLES, TC_SANA
        elseif s.mt then o.icono = "Interface\\GroupFrame\\UI-Group-MainTankIcon"
        elseif s.ma then o.icono = "Interface\\GroupFrame\\UI-Group-MainAssistIcon"
        elseif s.rolDano and cfg.dano then o.icono, o.tc = ROLES, TC_DANO
        else return false end
        return true
    end }

E:Def{ key = "lider", nombre = "Líder, ayudante y maestro despojador", grupo = "Grupo", capac = { icono = true },
    Get = function(s, cfg, o)
        if s.lider then o.icono = "Interface\\GroupFrame\\UI-Group-LeaderIcon"
        elseif s.ayudante then o.icono = "Interface\\GroupFrame\\UI-Group-AssistantIcon"
        elseif s.ml then o.icono = "Interface\\GroupFrame\\UI-Group-MasterLooter"
        else return false end
        return true
    end }

-------------------------------------------------------------------------------
-- Perjuicios
-------------------------------------------------------------------------------
local TIPOS = NS.COLOR_TIPO
local function ColorTipo(o, tipo, cfg)
    local c = cfg and cfg["c" .. (tipo or "none")]
    if c then Col(o, c) else local t = TIPOS[tipo or "none"] or TIPOS.none; o.r, o.g, o.b, o.a = t[1], t[2], t[3], 1 end
end

E:Def{ key = "disipable", nombre = "Perjuicio que puedes disipar", grupo = "Perjuicios", capac = { color = true, icono = true },
    Get = function(s, cfg, o)
        for i = 1, s.nd do
            local a = s.debuffs[i]
            if a.disipable then DeAura(o, a); ColorTipo(o, a.tipo); return true end
        end
        return false
    end }

local function PorTipo(key, nombre, tipo)
    E:Def{ key = key, nombre = nombre, grupo = "Perjuicios", capac = { color = true, icono = true },
        cfg = { color = { r = TIPOS[tipo][1], g = TIPOS[tipo][2], b = TIPOS[tipo][3], a = 1 } },
        Get = function(s, cfg, o)
            for i = 1, s.nd do
                local a = s.debuffs[i]
                if a.tipo == tipo then DeAura(o, a); Col(o, cfg.color); return true end
            end
            return false
        end }
end
PorTipo("magia", "Perjuicio de magia", "Magic")
PorTipo("maldicion", "Maldición", "Curse")
PorTipo("enfermedad", "Enfermedad", "Disease")
PorTipo("veneno", "Veneno", "Poison")

-- Debuffs de banda: los de la instancia actual + los añadidos a mano
E:Def{ key = "debuffbanda", nombre = "Debuff de banda (jefes)", grupo = "Perjuicios", capac = { color = true, icono = true },
    cfg = { color = { r = 1, g = 0.1, b = 0.1, a = 1 }, colorTipo = true },
    Get = function(s, cfg, o)
        local tabla = E.zonaDebuffs
        if not tabla then return false end
        local mejor, prio
        for i = 1, s.nd do
            local a = s.debuffs[i]
            local p = tabla[a.nombre]
            if p and (not prio or p > prio) then mejor, prio = a, p end
        end
        if not mejor then return false end
        DeAura(o, mejor)
        if cfg.colorTipo and mejor.tipo then ColorTipo(o, mejor.tipo) else Col(o, cfg.color) end
        return true
    end }

E:Def{ key = "debuffs", nombre = "Todos los perjuicios (iconos)", grupo = "Perjuicios", capac = { icono = true, lista = true },
    cfg = { soloDisipables = false },
    Get = function(s, cfg, o)
        for i = 1, s.nd do
            local a = s.debuffs[i]
            if not cfg.soloDisipables or a.disipable then DeAura(o, a); ColorTipo(o, a.tipo); return true end
        end
        return false
    end,
    Lista = function(s, cfg, add)
        for i = 1, s.nd do
            local a = s.debuffs[i]
            if not cfg.soloDisipables or a.disipable then
                local t = TIPOS[a.tipo or "none"] or TIPOS.none
                add(a.icono, a.exp, a.dur, a.pilas, t[1], t[2], t[3])
            end
        end
    end }

-------------------------------------------------------------------------------
-- Beneficios
-------------------------------------------------------------------------------
E:Def{ key = "defensivos", nombre = "Defensivos (supresión, espíritu guardián...)", grupo = "Beneficios", capac = { icono = true, lista = true, color = true },
    cfg = { color = { r = 1, g = 0.82, b = 0, a = 1 } },
    Get = function(s, cfg, o)
        local a = BuscarAura(s.buffs, s.nb, E.nombres.defensivos or {}, false)
        if not a then return false end
        DeAura(o, a); Col(o, cfg.color); return true
    end,
    Lista = function(s, cfg, add)
        local set = E.nombres.defensivos or {}
        local r, g, b = B.Color(cfg.color)
        for i = 1, s.nb do
            local a = s.buffs[i]
            if set[a.nombre] then add(a.icono, a.exp, a.dur, a.pilas, r, g, b) end
        end
    end }

E:Def{ key = "mishots", nombre = "Mis sanaciones en el tiempo (iconos)", grupo = "Beneficios", capac = { icono = true, lista = true },
    Get = function(s, cfg, o)
        local a = BuscarAura(s.buffs, s.nb, E.nombres.mishots or {}, true)
        if not a then return false end
        DeAura(o, a); o.r, o.g, o.b = 0.3, 1, 0.3; return true
    end,
    Lista = function(s, cfg, add)
        local set = E.nombres.mishots or {}
        for i = 1, s.nb do
            local a = s.buffs[i]
            if a.mio and set[a.nombre] then add(a.icono, a.exp, a.dur, a.pilas, 0.3, 1, 0.3) end
        end
    end }

E:Def{ key = "faltabuff", nombre = "Falta tu bufo de banda", grupo = "Beneficios", capac = { color = true, icono = true },
    cfg = { color = { r = 1, g = 0.3, b = 0.9, a = 1 }, soloFuera = true },
    Get = function(s, cfg, o)
        local set = E.nombres.faltabuff
        if not set or not next(set) or not Vivo(s) or not s.jugador then return false end
        if cfg.soloFuera and InCombatLockdown() then return false end
        if BuscarAura(s.buffs, s.nb, set, false) then return false end
        Col(o, cfg.color); o.icono = E.iconoFalta
        return true
    end }

-- Estados de aura (HoTs y escudos de cada clase, y los propios del usuario)
local function DefAura(d)
    E:Def{ key = d.key, nombre = d.nombre, grupo = d.grupo or "Beneficios", clase = d.clase, propio = d.propio,
        capac = { color = true, icono = true, texto = d.pilas and true or nil },
        cfg = { color = { r = d.color[1], g = d.color[2], b = d.color[3], a = 1 } },
        Get = function(s, cfg, o)
            local info = E.nombres[d.key]
            if not info then return false end
            local lista, n = s.buffs, s.nb
            if info.tipo == "debuff" then lista, n = s.debuffs, s.nd end
            local a = BuscarAura(lista, n, info.set, info.mio)
            if info.falta then
                if a or not Vivo(s) then return false end
                Col(o, cfg.color); return true
            end
            if not a then return false end
            DeAura(o, a); Col(o, cfg.color)
            if a.pilas and a.pilas > 1 then o.texto = tostring(a.pilas) end
            return true
        end }
end

for _, d in ipairs(NS.AURAS_CLASE) do DefAura(d) end

-- Conjuntos de nombres (se rehacen al cambiar de perfil)
function E:PrepararAuras()
    local N = self.nombres
    for _, d in ipairs(NS.AURAS_CLASE) do
        N[d.key] = { set = ConjuntoIds(d.ids), mio = d.mio, tipo = d.tipo or "buff" }
    end
    N.defensivos = ConjuntoIds(NS.DEFENSIVOS)
    local mis = {}
    for _, d in ipairs(NS.AURAS_CLASE) do
        if d.clase == B.CLASE and d.mio and (d.tipo or "buff") == "buff" then
            for n in pairs(N[d.key].set) do mis[n] = true end
        end
    end
    N.mishots = mis
    N.faltabuff = ConjuntoIds(NS.FALTA_BUFF[B.CLASE or ""] or {})
    local primero = NS.FALTA_BUFF[B.CLASE or ""] and NS.FALTA_BUFF[B.CLASE][1]
    self.iconoFalta = primero and select(3, GetSpellInfo(primero)) or nil
    -- propios
    local p = B:P()
    for id, c in pairs(p and p.propios or {}) do
        if type(c) == "table" then
            N["p_" .. id] = { set = (E.ConjuntoTexto(c.hechizos)), mio = c.mio and true or false,
                tipo = c.tipo == "debuff" and "debuff" or "buff", falta = c.falta and true or false }
        end
    end
end

-- Los estados propios del perfil se dan de alta como estados normales
function E:PrepararPropios()
    local p = B:P()
    if not p then return end
    for id, c in pairs(p.propios or {}) do
        if type(c) == "table" then
            local key = "p_" .. id
            local d = self.porKey[key]
            if not d then
                DefAura{ key = key, nombre = c.nombre or key, grupo = "Propios", propio = true,
                    color = { B.Color(c.color, { 0.3, 0.8, 1 }) } }
            else
                d.nombre = c.nombre or key
            end
        end
    end
end

function E:BorrarPropio(id)
    local key = "p_" .. id
    local d = self.porKey[key]
    if d then
        self.porKey[key] = nil
        for i, x in ipairs(self.lista) do if x == d then table.remove(self.lista, i) break end end
    end
    local p = B:P()
    if p then
        p.propios[id] = nil
        p.estados[key] = nil
        for _, c in pairs(p.indicadores) do if c.estados then c.estados[key] = nil end end
    end
end

-- Debuffs de la zona actual
function E:PrepararZona()
    local p = B:P()
    local cfg = p and p.debuffsBanda
    if not cfg or not cfg.activo then self.zonaDebuffs = nil; return end
    local t = {}
    local zona = GetRealZoneText and GetRealZoneText() or ""
    local inst = NS.DEBUFFS_POR_ZONA[zona]
    if not inst then
        local nombre = GetInstanceInfo and GetInstanceInfo()
        inst = nombre and NS.DEBUFFS_POR_ZONA[nombre]
    end
    if inst then
        local h = inst.hechizos
        for i = 1, #h, 2 do
            local n = Nombre(h[i])
            if n then t[n] = h[i + 1] or 50 end
        end
    end
    self.instancia = inst
    local extra = E.ConjuntoTexto(cfg.extra)
    for n in pairs(extra) do if not t[n] then t[n] = 75 end end
    local ign = E.ConjuntoTexto(cfg.ignorar)
    for n in pairs(ign) do t[n] = nil end
    self.zonaDebuffs = next(t) and t or nil
end
