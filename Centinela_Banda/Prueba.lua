--[[
    Centinela Marcos de Banda - modo de prueba
    Enseña 5, 10, 25 o 40 marcos de mentira con datos que cambian (vida, sanación, perjuicios, HoTs, amenaza,
    rango, roles...) para ajustar el aspecto sin estar en banda. Se apaga solo al entrar en combate.
]]
local _, NS = ...
local B = NS.B
local E = B.Estados
local I = B.Indicadores
local C = Centinela

local P = { marcos = {}, activa = false, n = 25 }
B.Prueba = P

local CLASES = { "WARRIOR", "PALADIN", "PRIEST", "DRUID", "SHAMAN", "MAGE", "WARLOCK", "HUNTER", "ROGUE", "DEATHKNIGHT" }
local NOMBRES = {
    "Arequipa", "Tirion", "Jaina", "Thrall", "Sylvanas", "Uther", "Varian", "Malfurion", "Tyrande", "Anduin",
    "Garrosh", "Vol'jin", "Baine", "Rexxar", "Chen", "Muradin", "Brann", "Velen", "Illidan", "Maiev",
    "Khadgar", "Medivh", "Alleria", "Turalyon", "Lor'themar", "Kael'thas", "Rhonin", "Vereesa", "Magni", "Gelbin",
    "Saurfang", "Nazgrim", "Zul'jin", "Rokhan", "Darion", "Koltira", "Thassarian", "Fordring", "Aerith", "Bolvar",
}
local TIPOS = { "Magic", "Curse", "Disease", "Poison" }

local function Icono(id)
    local _, _, ic = GetSpellInfo(id)
    return ic or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function NombreH(id) return (GetSpellInfo(id)) end

local function Aura(lista, i)
    local a = lista[i]
    if not a then a = {}; lista[i] = a end
    return a
end

-- Rellena una foto de mentira
local function Inventar(s, i)
    local r = math.random
    s.existe = true
    s.unit = nil
    s.guid = "prueba" .. i
    s.nombre = NOMBRES[(i - 1) % #NOMBRES + 1]
    s.clase = CLASES[(i * 7) % #CLASES + 1]
    s.jugador = true
    s.vidaMax = 20000 + (i * 977) % 15000
    s.vida = math.floor(s.vidaMax * (r() < 0.25 and r() * 0.5 or 0.55 + r() * 0.45))
    s.conectado = r() > 0.04
    s.muerto = r() < 0.06
    s.fantasma = s.muerto and r() < 0.3
    s.afk = r() < 0.04
    s.fingir = false
    local mana = s.clase == "PRIEST" or s.clase == "MAGE" or s.clase == "WARLOCK" or s.clase == "PALADIN" or s.clase == "DRUID" or s.clase == "SHAMAN" or s.clase == "HUNTER"
    s.tipoPoder = mana and 0 or (s.clase == "ROGUE" and 3 or (s.clase == "DEATHKNIGHT" and 6 or 1))
    s.poderMax = 10000; s.poder = math.floor(10000 * r())
    s.amenaza = (i == 1 or i == 6) and 3 or (r() < 0.08 and 2 or 0)
    s.objetivo = (i == 3)
    s.rango = r() > 0.12
    s.marca = (i <= 8 and r() < 0.25) and i or nil
    s.vehiculo, s.controlado = false, r() < 0.02
    s.rolTanque = (i == 1 or i == 6)
    s.rolSanador = (not s.rolTanque) and (s.clase == "PRIEST" or (s.clase == "DRUID" and i % 2 == 0) or (s.clase == "SHAMAN" and i % 3 == 0))
    s.rolDano = not s.rolTanque and not s.rolSanador
    s.mt, s.ma = false, false
    s.lider = (i == 1)
    s.ayudante = (i == 2 or i == 7)
    s.ml = (i == 2)
    s.listo = nil
    s.sanacion = r() < 0.4 and math.floor(s.vidaMax * r() * 0.3) or 0
    s.absorcion = r() < 0.25 and math.floor(s.vidaMax * r() * 0.15) or 0
    local ahora = GetTime()
    -- beneficios: los HoTs de tu clase, algún defensivo y a veces tu bufo de banda
    local nb = 0
    for _, d in ipairs(NS.AURAS_CLASE) do
        if d.clase == B.CLASE and (d.tipo or "buff") == "buff" and r() < 0.45 then
            nb = nb + 1
            local a = Aura(s.buffs, nb)
            a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = NombreH(d.ids[1]) or d.nombre, Icono(d.ids[1]),
                d.pilas and r(1, 3) or 0, nil, 15, ahora + r(2, 15), true, d.ids[1]
        end
    end
    if r() < 0.12 then
        local id = NS.DEFENSIVOS[r(1, #NS.DEFENSIVOS)]
        nb = nb + 1
        local a = Aura(s.buffs, nb)
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = NombreH(id) or "?", Icono(id), 0, nil, 12, ahora + r(2, 12), false, id
    end
    local falta = NS.FALTA_BUFF[B.CLASE or ""]
    if falta and r() < 0.8 then
        nb = nb + 1
        local a = Aura(s.buffs, nb)
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = NombreH(falta[1]) or "?", Icono(falta[1]), 0, nil, 0, 0, true, falta[1]
    end
    s.nb = nb
    -- perjuicios: uno de banda y alguno disipable
    local nd = 0
    if r() < 0.15 then
        local inst = E.instancia or NS.DEBUFFS_BANDA[1]
        local h = inst.hechizos
        local k = r(1, #h / 2) * 2 - 1
        nd = nd + 1
        local a = Aura(s.debuffs, nd)
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = NombreH(h[k]) or "?", Icono(h[k]), r() < 0.3 and r(2, 5) or 0, nil, 20, ahora + r(3, 20), false, h[k]
        a.disipable = false
    end
    if r() < 0.18 then
        nd = nd + 1
        local a = Aura(s.debuffs, nd)
        local tipo = TIPOS[r(1, 4)]
        a.nombre, a.icono, a.pilas, a.tipo, a.dur, a.exp, a.mio, a.id = "Perjuicio de prueba " .. tipo, "Interface\\Icons\\Spell_Shadow_ShadowWordPain", 0, tipo, 18, ahora + r(3, 18), false, 0
        a.disipable = r() < 0.6
    end
    s.nd = nd
    return s
end

-- Para que E:Calcular use la tabla de debuffs de banda aunque no estés en la instancia
local function TablaPrueba()
    if E.zonaDebuffs then return end
    local inst = NS.DEBUFFS_BANDA[1]
    local t = {}
    for i = 1, #inst.hechizos, 2 do
        local n = NombreH(inst.hechizos[i])
        if n then t[n] = inst.hechizos[i + 1] end
    end
    E.zonaDebuffs = t
end

local function NuevoMarco(i)
    local m = CreateFrame("Button", nil, B.Marcos.contenedor)
    m:SetFrameStrata("LOW")
    I:Construir(m)
    m:SetScript("OnEnter", function(self) self.encima = true; self.foto.raton = true; E:Calcular(self); I:Pintar(self) end)
    m:SetScript("OnLeave", function(self) self.encima = nil; self.foto.raton = false; E:Calcular(self); I:Pintar(self) end)
    m.foto = E.NuevaFoto()
    m.prueba = i
    return m
end

local function TamanoPara(n)
    if n <= 5 then return "grupo" elseif n <= 10 then return "b10" elseif n <= 25 then return "b25" end
    return "b40"
end

function P:Colocar()
    local p = B:P()
    local t = p.tamanos[TamanoPara(self.n)]
    local w, h = t.ancho or 64, t.alto or 34
    local esp, espG = p.espacio or 2, p.espacioGrupos or 4
    local esq = p.esquina or "TOPLEFT"
    local vy = esq:find("TOP") and -1 or 1
    local hx = esq:find("LEFT") and 1 or -1
    local cont = B.Marcos.contenedor
    cont:SetScale(p.escala or 1)
    for i = 1, self.n do
        local m = self.marcos[i]
        local g, j = math.floor((i - 1) / 5), (i - 1) % 5
        m:SetWidth(w); m:SetHeight(h)
        m:ClearAllPoints()
        if p.orientacion == "horizontal" then
            m:SetPoint(esq, cont, esq, hx * j * (w + esp), vy * g * (h + espG))
        else
            m:SetPoint(esq, cont, esq, hx * g * (w + espG), vy * j * (h + esp))
        end
        I:Aplicar(m)
        m:Show()
    end
    for i = self.n + 1, #self.marcos do self.marcos[i]:Hide() end
    B.Marcos.ancho, B.Marcos.alto = w, h
    B.Marcos:TamanoContenedor(math.ceil(self.n / 5), math.min(5, self.n))
end

function P:Redibujar()
    if not self.activa then return end
    I:Preparar()
    TablaPrueba()
    self:Colocar()
    for i = 1, self.n do
        local m = self.marcos[i]
        Inventar(m.foto, i)
        m.foto.raton = m.encima and true or false
        E:Calcular(m)
        I:Pintar(m)
    end
end

function P:Alternar(n)
    if InCombatLockdown() and not self.activa then B:Print("No se puede en combate."); return end
    if self.activa and (not n or n == self.n) then
        self.activa = false
        for _, m in ipairs(self.marcos) do m:Hide() end
        if self.ticker then self.ticker:Cancel(); self.ticker = nil end
        E:PrepararZona()
        B.Marcos:Disponer()
        return
    end
    self.n = math.max(1, math.min(40, n or 25))
    self.activa = true
    for i = #self.marcos + 1, self.n do self.marcos[i] = NuevoMarco(i) end
    B.Marcos:Disponer()
    self:Redibujar()
    if not self.ticker then
        self.ticker = C:Ticker(2, function() P:Redibujar() end)
    end
    B:Print(string.format("Modo de prueba con %d marcos. Vuelve a pulsar para quitarlo.", self.n))
end
