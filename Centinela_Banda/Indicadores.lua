--[[
    Centinela Marcos de Banda - indicadores
      I:Construir(marco)  crea las piezas de un marco (vale para los botones seguros y los de prueba)
      I:Aplicar(marco)    coloca las piezas según el aspecto y los indicadores del perfil
      I:Pintar(marco)     pinta: en cada indicador gana el estado activo de más prioridad
    Diseño Forever: fondo oscuro, borde fino, barra de Centinela, letra con contorno, iconos con borde de color.
]]
local _, NS = ...
local B = NS.B
local E = B.Estados
local C = Centinela
local K = C.Kit

local I = { orden = {} }
B.Indicadores = I

local WHITE = B.WHITE

local TEXTURAS = {
    { value = "centinela", text = "Centinela" },
    { value = "plana", text = "Plana" },
    { value = "blizzard", text = "Blizzard" },
    { value = "suave", text = "Suave (Raid)" },
}
I.TEXTURAS = TEXTURAS
local RUTA_TEX = {
    centinela = K and K.BAR or "Interface\\TargetingFrame\\UI-StatusBar",
    plana = WHITE,
    blizzard = "Interface\\TargetingFrame\\UI-StatusBar",
    suave = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill",
}

function I:Textura(nombre)
    if nombre == "centinela" and K then return K.BAR end      -- puede cambiarla Centinela:PonerMedios
    if RUTA_TEX[nombre] then return RUTA_TEX[nombre] end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    local t = LSM and LSM:Fetch("statusbar", nombre, true)
    return t or RUTA_TEX.centinela
end

function I:ListaTexturas()
    local out = {}
    for _, t in ipairs(TEXTURAS) do out[#out + 1] = t end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        for _, n in ipairs(LSM:List("statusbar")) do
            if not RUTA_TEX[n] then out[#out + 1] = { value = n, text = n } end
        end
    end
    return out
end

-------------------------------------------------------------------------------
-- Orden de estados por indicador (de mayor a menor prioridad, solo los que sirven a ese tipo)
-------------------------------------------------------------------------------
function I:Preparar()
    wipe(self.orden)
    local p = B:P()
    if not p then return end
    for _, ind in ipairs(B.IND) do
        local c = p.indicadores[ind.key]
        local lista = {}
        if c and c.activo then
            local cap = B.ACEPTA[ind.tipo]
            for key, prio in pairs(c.estados or {}) do
                local d = E.porKey[key]
                if prio and d and d.capac and d.capac[cap] then
                    lista[#lista + 1] = { key = key, prio = tonumber(prio) or 0 }
                end
            end
            table.sort(lista, function(a, b) if a.prio ~= b.prio then return a.prio > b.prio end return a.key < b.key end)
            for i, x in ipairs(lista) do lista[i] = x.key end
        end
        self.orden[ind.key] = lista
    end
end

local function Mejor(marco, indKey)
    local lista = I.orden[indKey]
    local res = marco.res
    if not lista or not res then return nil end
    for i = 1, #lista do
        local o = res[lista[i]]
        if o and o.activo then return o, lista[i] end
    end
end
I.Mejor = Mejor

-------------------------------------------------------------------------------
-- Piezas
-------------------------------------------------------------------------------
local function Borde1(f, grosor)
    local t = {}
    for i = 1, 4 do
        t[i] = f:CreateTexture(nil, "OVERLAY")
        t[i]:SetTexture(WHITE)
        t[i]:SetVertexColor(0, 0, 0, 1)
    end
    t[1]:SetPoint("TOPLEFT"); t[1]:SetPoint("TOPRIGHT")
    t[2]:SetPoint("BOTTOMLEFT"); t[2]:SetPoint("BOTTOMRIGHT")
    t[3]:SetPoint("TOPLEFT"); t[3]:SetPoint("BOTTOMLEFT")
    t[4]:SetPoint("TOPRIGHT"); t[4]:SetPoint("BOTTOMRIGHT")
    function t:Grosor(g)
        self[1]:SetHeight(g); self[2]:SetHeight(g); self[3]:SetWidth(g); self[4]:SetWidth(g)
    end
    function t:Color(r, g, b, a)
        for i = 1, 4 do self[i]:SetVertexColor(r, g, b, a or 1) end
    end
    t:Grosor(grosor or 1)
    return t
end

local function NuevoIcono(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetWidth(16); f:SetHeight(16)
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetPoint("TOPLEFT", 1, -1); f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f.borde = Borde1(f, 1)
    f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    f.cd:SetAllPoints(f.tex)
    f.cd:SetReverse(true)
    f.pilas = f:CreateFontString(nil, "OVERLAY")
    f.pilas:SetFont(K.FONT, 9, "OUTLINE")
    f.pilas:SetPoint("BOTTOMRIGHT", 1, -1)
    f.pilas:SetJustifyH("RIGHT")
    f:Hide()
    function f:Poner(icono, exp, dur, pilas, r, g, b, tc, aspecto)
        self.tex:SetTexture(icono)
        if tc then
            self.tex:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
            self.borde:Color(0, 0, 0, 0)
        else
            self.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            self.borde:Color(r or 0, g or 0, b or 0, 1)
        end
        if aspecto.espiral and dur and dur > 0 and exp and exp > 0 then
            self.cd:SetCooldown(exp - dur, dur); self.cd:Show()
        else
            self.cd:Hide()
        end
        if aspecto.pilas and pilas and pilas > 1 then self.pilas:SetText(pilas) else self.pilas:SetText("") end
        self:Show()
    end
    return f
end

function I:Construir(m)
    if m.construido then return end
    m.construido = true
    m.fondo = m:CreateTexture(nil, "BACKGROUND")
    m.fondo:SetTexture(WHITE)

    m.vida = CreateFrame("StatusBar", nil, m)
    m.vida:SetMinMaxValues(0, 1)
    m.vida:SetValue(1)
    m.vidaFondo = m.vida:CreateTexture(nil, "BACKGROUND")
    m.vidaFondo:SetAllPoints(m.vida)
    m.vidaFondo:SetTexture(WHITE)

    m.sana = m.vida:CreateTexture(nil, "ARTWORK")
    m.sana:SetTexture(WHITE)
    m.sana:Hide()
    m.absor = m.vida:CreateTexture(nil, "ARTWORK")
    m.absor:SetTexture(WHITE)
    m.absor:Hide()

    m.poder = CreateFrame("StatusBar", nil, m)
    m.poder:SetMinMaxValues(0, 1)
    m.poderFondo = m.poder:CreateTexture(nil, "BACKGROUND")
    m.poderFondo:SetAllPoints(m.poder)
    m.poderFondo:SetTexture(WHITE)
    m.poderFondo:SetVertexColor(0, 0, 0, 0.8)
    m.poder:Hide()

    m.capa = CreateFrame("Frame", nil, m)
    m.capa:SetAllPoints(m)
    m.capa:SetFrameLevel(m:GetFrameLevel() + 4)
    m.bordes = Borde1(m.capa, 1)
    m.ind = {}
    for _, d in ipairs(B.IND) do
        local w
        if d.tipo == "texto" then
            w = m.capa:CreateFontString(nil, "OVERLAY")
            w:SetFont(K.FONT, 10, "OUTLINE")
            w:SetShadowOffset(0, 0)
        elseif d.tipo == "cuadro" then
            w = CreateFrame("Frame", nil, m.capa)
            w:SetFrameLevel(m.capa:GetFrameLevel() + 1)
            w.tex = w:CreateTexture(nil, "ARTWORK")
            w.tex:SetPoint("TOPLEFT", 1, -1); w.tex:SetPoint("BOTTOMRIGHT", -1, 1)
            w.tex:SetTexture(WHITE)
            w.fondo = w:CreateTexture(nil, "BACKGROUND")
            w.fondo:SetAllPoints(w); w.fondo:SetTexture(WHITE); w.fondo:SetVertexColor(0, 0, 0, 1)
            w.pilas = w:CreateFontString(nil, "OVERLAY")
            w.pilas:SetFont(K.FONT, 8, "OUTLINE")
            w.pilas:SetPoint("CENTER", 0, 0)
            w:Hide()
        elseif d.tipo == "icono" then
            w = NuevoIcono(m.capa)
            w:SetFrameLevel(m.capa:GetFrameLevel() + 2)
        elseif d.tipo == "iconos" then
            w = CreateFrame("Frame", nil, m.capa)
            w:SetWidth(1); w:SetHeight(1)
            w:SetFrameLevel(m.capa:GetFrameLevel() + 2)
            w.iconos = {}
        end
        m.ind[d.key] = w
    end
end

-------------------------------------------------------------------------------
-- Colocación según el perfil
-------------------------------------------------------------------------------
local function PosicionCuadro(w, punto, x, y)
    w:ClearAllPoints()
    w:SetPoint(punto, w:GetParent(), punto, x, y)
end

function I:Aplicar(m)
    local p = B:P()
    if not p or not m.construido then return end
    local a = p.aspecto
    local g = math.max(0, a.borde or 1)
    local tex = self:Textura(a.textura)

    m.fondo:ClearAllPoints(); m.fondo:SetAllPoints(m)
    m.bordes:Grosor(math.max(g, 0.01))
    if g <= 0 then m.bordes:Color(0, 0, 0, 0) end

    m.vida:SetStatusBarTexture(tex)
    m.vida:SetOrientation(a.vertical and "VERTICAL" or "HORIZONTAL")
    m.vidaFondo:SetTexture(tex)
    m.poder:SetStatusBarTexture(tex)
    m.sana:SetTexture(tex); m.absor:SetTexture(tex)
    m.g = g
    m.poderAlto = a.poderAlto or 3
    m.poderVisible = nil   -- obliga a recolocar
    self:ColocarBarras(m, false)

    local fuente = a.fuente or 10
    for _, d in ipairs(B.IND) do
        local w = m.ind[d.key]
        local c = p.indicadores[d.key]
        if w and c then
            local punto, x, y = c.punto or d.punto or "CENTER", c.x or 0, c.y or 0
            if d.tipo == "texto" then
                w:SetFont(K.FONT, fuente, a.contorno or "OUTLINE")
                w:ClearAllPoints()
                w:SetPoint(punto, m, punto, x, y)
                w:SetWidth(0)
            elseif d.tipo == "cuadro" then
                local t = (c.tam and c.tam > 0) and c.tam or a.cuadro or 6
                w:SetWidth(t); w:SetHeight(t)
                local ox = (punto:find("LEFT") and g) or (punto:find("RIGHT") and -g) or 0
                local oy = (punto:find("TOP") and -g) or (punto:find("BOTTOM") and g) or 0
                PosicionCuadro(w, punto, ox + x, oy + y)
            elseif d.tipo == "icono" then
                local t = (c.tam and c.tam > 0) and c.tam or d.tam or 16
                w:SetWidth(t); w:SetHeight(t)
                w:ClearAllPoints()
                w:SetPoint(punto, m, punto, x, y)
                w.pilas:SetFont(K.FONT, math.max(7, math.floor(t * 0.55)), "OUTLINE")
            elseif d.tipo == "iconos" then
                w:ClearAllPoints()
                w:SetPoint(punto, m, punto, x, y)
                w.tam = (c.tam and c.tam > 0) and c.tam or d.tam or 11
                w.max = c.max or d.max or 3
                w.dir = c.dir or d.dir or "RIGHT"
                w.punto = punto
                for _, ic in ipairs(w.iconos) do ic:Hide() end
            end
            if not c.activo and w.Hide then w:Hide() end
        end
    end
end

-- Coloca vida y poder (el poder solo sale si toca para esta unidad)
function I:ColocarBarras(m, conPoder)
    if m.poderVisible == conPoder then return end
    m.poderVisible = conPoder
    local g = m.g or 1
    local ph = conPoder and (m.poderAlto or 3) or 0
    m.vida:ClearAllPoints()
    m.vida:SetPoint("TOPLEFT", m, "TOPLEFT", g, -g)
    m.vida:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -g, g + (ph > 0 and ph + 1 or 0))
    if conPoder then
        m.poder:ClearAllPoints()
        m.poder:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", g, g)
        m.poder:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -g, g)
        m.poder:SetHeight(ph)
        m.poder:Show()
    else
        m.poder:Hide()
    end
end

-------------------------------------------------------------------------------
-- Pintar
-------------------------------------------------------------------------------
local function Prediccion(m, s, a)
    local tex = m.vida:GetStatusBarTexture()
    local vertical = a.vertical
    local total = vertical and m.vida:GetHeight() or m.vida:GetWidth()
    local max = s.vidaMax or 1
    local falta = math.max(0, max - (s.vida or 0))
    local usado = 0
    local function Tramo(t, cantidad, color, activo)
        if not activo or cantidad <= 0 or falta - usado <= 0 or total <= 0 or s.muerto or not s.conectado then t:Hide(); return end
        local v = math.min(cantidad, falta - usado)
        local tam = v / max * total
        if tam < 1 then t:Hide(); return end
        t:ClearAllPoints()
        if vertical then
            t:SetPoint("BOTTOMLEFT", tex, "TOPLEFT", 0, usado / max * total)
            t:SetPoint("BOTTOMRIGHT", tex, "TOPRIGHT", 0, usado / max * total)
            t:SetHeight(tam)
        else
            t:SetPoint("TOPLEFT", tex, "TOPRIGHT", usado / max * total, 0)
            t:SetPoint("BOTTOMLEFT", tex, "BOTTOMRIGHT", usado / max * total, 0)
            t:SetWidth(tam)
        end
        t:SetVertexColor(B.Color(color))
        t:Show()
        usado = usado + v
    end
    Tramo(m.sana, s.sanacion or 0, a.sanacionColor, a.sanacion)
    Tramo(m.absor, s.absorcion or 0, a.absorcionColor, a.absorcion)
end

local COLOR_PODER = {
    [0] = { 0.25, 0.5, 1 }, [1] = { 0.85, 0.15, 0.15 }, [2] = { 1, 0.5, 0.25 }, [3] = { 1, 0.9, 0.2 }, [6] = { 0, 0.8, 1 },
}

local listaIconos = {}
local nLista = 0
local function AddIcono(icono, exp, dur, pilas, r, g, b, tc)
    nLista = nLista + 1
    local e = listaIconos[nLista]
    if not e then e = {}; listaIconos[nLista] = e end
    e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8] = icono, exp, dur, pilas, r, g, b, tc
end

function I:Pintar(m)
    local p = B:P()
    if not p or not m.construido then return end
    local a = p.aspecto
    local s = m.foto
    local ind, cfgI = m.ind, p.indicadores

    if not s or not s.existe then
        m.vida:SetValue(0)
        for _, w in pairs(ind) do if w.Hide then w:Hide() end end
        return
    end

    -- colores base
    local o = Mejor(m, "colorVida")
    local vr, vg, vb = 0.5, 0.5, 0.5
    if o then vr, vg, vb = o.r, o.g, o.b end
    local fr, fg, fb, fa = B.Color(a.fondo)
    local of = Mejor(m, "colorFondo")
    if of then fr, fg, fb = of.r, of.g, of.b end
    m.fondo:SetVertexColor(fr, fg, fb, fa)
    if a.invertir then
        m.vida:SetStatusBarColor(fr, fg, fb, 0.9)
        m.vidaFondo:SetVertexColor(vr, vg, vb, 1)
    else
        m.vida:SetStatusBarColor(vr, vg, vb, 1)
        m.vidaFondo:SetVertexColor(vr * 0.18, vg * 0.18, vb * 0.18, 0.9)
    end

    -- vida
    local valor = (s.muerto or not s.conectado) and 0 or (s.vida / s.vidaMax)
    if not s.conectado then valor = 1 end
    m.vida:SetValue(valor)
    Prediccion(m, s, a)

    -- poder
    local mostrarPoder = a.poder == "todos" or (a.poder == "mana" and s.tipoPoder == 0)
    mostrarPoder = mostrarPoder and (s.poderMax or 0) > 0 and true or false
    self:ColocarBarras(m, mostrarPoder)
    if mostrarPoder then
        m.poder:SetValue(s.poder / s.poderMax)
        local c = COLOR_PODER[s.tipoPoder or 0] or COLOR_PODER[0]
        m.poder:SetStatusBarColor(c[1], c[2], c[3])
    end

    -- borde
    local ob = cfgI.borde.activo and Mejor(m, "borde")
    if ob then m.bordes:Color(ob.r, ob.g, ob.b, 1)
    elseif (m.g or 1) > 0 then m.bordes:Color(B.Color(a.bordeColor)) end

    -- nombre y estado
    local on = Mejor(m, "colorNombre")
    for _, key in ipairs({ "textoNombre", "textoEstado" }) do
        local w = ind[key]
        local ot = cfgI[key].activo and Mejor(m, key)
        if ot and ot.texto then
            w:SetText(ot.texto)
            if key == "textoNombre" and on then w:SetTextColor(on.r, on.g, on.b, 1) else w:SetTextColor(ot.r, ot.g, ot.b, 1) end
            w:Show()
        else
            w:Hide()
        end
    end

    -- cuadros, iconos y filas
    for _, d in ipairs(B.IND) do
        local w = ind[d.key]
        local c = cfgI[d.key]
        if d.tipo == "cuadro" then
            local oc = c.activo and Mejor(m, d.key)
            if oc then
                w.tex:SetVertexColor(oc.r, oc.g, oc.b, 1)
                w.pilas:SetText(oc.pilas and oc.pilas > 1 and oc.pilas or "")
                w:Show()
            else
                w:Hide()
            end
        elseif d.tipo == "icono" then
            local oi = c.activo and Mejor(m, d.key)
            if oi and oi.icono then
                w:Poner(oi.icono, oi.exp, oi.dur, oi.pilas, oi.r, oi.g, oi.b, oi.tc, a)
            else
                w:Hide()
            end
        elseif d.tipo == "iconos" then
            nLista = 0
            if c.activo then w:Show() else w:Hide() end
            if c.activo then
                for _, key in ipairs(self.orden[d.key] or {}) do
                    if nLista >= (w.max or 3) then break end
                    E:Lista(m, key, AddIcono)
                end
            end
            local tam, dir = w.tam or 11, w.dir or "RIGHT"
            for i = 1, math.max(nLista, #w.iconos) do
                local ic = w.iconos[i]
                if i <= nLista and i <= (w.max or 3) then
                    if not ic then
                        ic = NuevoIcono(w)
                        w.iconos[i] = ic
                    end
                    ic:SetWidth(tam); ic:SetHeight(tam)
                    ic:ClearAllPoints()
                    local off = (i - 1) * (tam + 1)
                    local px = (dir == "RIGHT" and off) or (dir == "LEFT" and -off) or 0
                    local py = (dir == "UP" and off) or (dir == "DOWN" and -off) or 0
                    ic:SetPoint(w.punto or "BOTTOMLEFT", w, w.punto or "BOTTOMLEFT", px, py)
                    local e = listaIconos[i]
                    ic:Poner(e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], a)
                elseif ic then
                    ic:Hide()
                end
            end
        end
    end

    -- transparencia
    local oa = cfgI.alfa.activo and Mejor(m, "alfa")
    m:SetAlpha(oa and oa.valor or 1)
end
