--[[
    Centinela Marcos de Banda - núcleo
    Marcos de banda al estilo Grid2 (ideas de Grid2; todo el código es nuestro) con el diseño Forever.
      B.IND      : indicadores (dónde se pinta) en orden
      B.ESTADOS  : estados (qué se pinta), los registra Estados.lua
      Cada indicador tiene su lista de estados con prioridad: gana el estado activo con la prioridad más alta.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local ADDON, NS = ...
local C = Centinela
local L = NS.L

local B = { NS = NS, L = L, VERSION = "6.1.0", ADDON = ADDON }
NS.B = B
_G.CentinelaBanda = B

B.MEDIA = "Interface\\AddOns\\Centinela_Banda\\"
B.WHITE = "Interface\\Buttons\\WHITE8X8"

-------------------------------------------------------------------------------
-- Indicadores (tipo: color, texto, borde, cuadro, icono, iconos, alfa)
-------------------------------------------------------------------------------
B.IND = {
    { key = "colorVida",   tipo = "color",  nombre = "Color de la barra de vida" },
    { key = "colorNombre", tipo = "color",  nombre = "Color del nombre" },
    { key = "colorFondo",  tipo = "color",  nombre = "Color del fondo" },
    { key = "textoNombre", tipo = "texto",  nombre = "Texto: nombre",           punto = "CENTER", x = 0, y = 5 },
    { key = "textoEstado", tipo = "texto",  nombre = "Texto: estado y vida",    punto = "CENTER", x = 0, y = -7 },
    { key = "borde",       tipo = "borde",  nombre = "Borde" },
    { key = "esqSI",       tipo = "cuadro", nombre = "Esquina arriba izquierda",  punto = "TOPLEFT" },
    { key = "esqSD",       tipo = "cuadro", nombre = "Esquina arriba derecha",    punto = "TOPRIGHT" },
    { key = "esqII",       tipo = "cuadro", nombre = "Esquina abajo izquierda",   punto = "BOTTOMLEFT" },
    { key = "esqID",       tipo = "cuadro", nombre = "Esquina abajo derecha",     punto = "BOTTOMRIGHT" },
    { key = "ladoS",       tipo = "cuadro", nombre = "Lado de arriba",            punto = "TOP" },
    { key = "ladoI",       tipo = "cuadro", nombre = "Lado de abajo",             punto = "BOTTOM" },
    { key = "ladoIz",      tipo = "cuadro", nombre = "Lado izquierdo",            punto = "LEFT" },
    { key = "ladoD",       tipo = "cuadro", nombre = "Lado derecho",              punto = "RIGHT" },
    { key = "iconoCentro", tipo = "icono",  nombre = "Icono central",             punto = "CENTER", x = 0, y = 0, tam = 16 },
    { key = "iconoMarca",  tipo = "icono",  nombre = "Icono de marca de banda",   punto = "TOP", x = 0, y = -1, tam = 11 },
    { key = "iconoRol",    tipo = "icono",  nombre = "Icono de rol / líder",      punto = "TOPLEFT", x = 1, y = -1, tam = 10 },
    { key = "iconosAbajo", tipo = "iconos", nombre = "Fila de iconos abajo",      punto = "BOTTOMLEFT", x = 2, y = 2, tam = 11, max = 3, dir = "RIGHT" },
    { key = "iconosArriba", tipo = "iconos", nombre = "Fila de iconos arriba",    punto = "TOPRIGHT", x = -2, y = -2, tam = 11, max = 3, dir = "LEFT" },
    { key = "alfa",        tipo = "alfa",   nombre = "Transparencia" },
}
B.INDByKey = {}
for _, d in ipairs(B.IND) do B.INDByKey[d.key] = d end

-- Qué capacidad de estado acepta cada tipo de indicador
B.ACEPTA = {
    color = "color", borde = "color", cuadro = "color", texto = "texto", icono = "icono", iconos = "icono", alfa = "alfa",
}

-- Estados por defecto de cada indicador (prioridad; más alta gana)
local IND_DEF = {
    colorVida   = { controlado = 90, vehiculo = 70, clase = 10 },
    colorNombre = {},
    colorFondo  = {},
    textoNombre = { nombre = 50 },
    textoEstado = { desconectado = 100, muerto = 95, fantasma = 90, fingir = 80, afk = 70, deficit = 50 },
    borde       = { objetivo = 100, amenaza = 90, raton = 50 },
    esqSI       = {},
    esqSD       = { a_renovar = 50, a_rejuv = 50, a_mareas = 50, a_senal = 50 },
    esqID       = { a_alivio = 50, a_recrec = 50, a_esctierra = 50, a_escsagr = 50 },
    esqII       = { a_escudo = 60, a_almadebil = 50, a_flor = 50, a_vigor = 50, a_abnega = 50 },
    ladoS       = { faltabuff = 50 },
    ladoI       = { manabajo = 50 },
    ladoIz      = {},
    ladoD       = {},
    iconoCentro = { listo = 100, debuffbanda = 90, disipable = 80 },
    iconoMarca  = { marca = 50 },
    iconoRol    = { rol = 50, lider = 40 },
    iconosAbajo = { defensivos = 50 },
    iconosArriba = {},
    alfa        = { rango = 50 },
}

-------------------------------------------------------------------------------
-- Valores por defecto del perfil
-------------------------------------------------------------------------------
local function Tam(mostrar, disp, ancho, alto, grupos)
    return { mostrar = mostrar, disposicion = disp, ancho = ancho, alto = alto, grupos = grupos, mascotas = false }
end

B.DEFAULTS = {
    profile = {
        activo = true,
        bloqueado = true,
        ocultarBlizzard = true,   -- marcos de grupo del juego
        tooltip = "fuera",        -- siempre | fuera | nunca
        orientacion = "vertical", -- vertical: cada grupo es una columna | horizontal: cada grupo es una fila
        esquina = "TOPLEFT",      -- esquina desde la que crecen
        espacio = 2,              -- entre marcos
        espacioGrupos = 4,        -- entre grupos
        escala = 1,
        ordenNombre = false,      -- dentro de cada grupo, por nombre
        tamanos = {
            solo  = Tam(false, "grupo", 80, 40, 1),
            grupo = Tam(true,  "grupo", 80, 40, 1),
            b10   = Tam(true,  "grupo", 72, 38, 2),
            b25   = Tam(true,  "grupo", 64, 34, 5),
            b40   = Tam(true,  "grupo", 56, 30, 8),
        },
        aspecto = {
            textura = "centinela",
            fuente = 10, contorno = "OUTLINE", letras = 8,
            fondo = { r = 0.07, g = 0.06, b = 0.05, a = 0.92 },
            bordeColor = { r = 0, g = 0, b = 0, a = 1 },
            borde = 1,
            vertical = false,         -- barra de vida que crece hacia arriba
            invertir = false,         -- barra oscura sobre fondo de color (déficit a la vista)
            poder = "mana",           -- nunca | mana | todos
            poderAlto = 3,
            sanacion = true, sanacionColor = { r = 0.2, g = 0.95, b = 0.35, a = 0.45 },
            absorcion = true, absorcionColor = { r = 0.55, g = 0.85, b = 1, a = 0.5 },
            alfaRango = 0.4,
            cuadro = 6,
            espiral = true,           -- espiral de tiempo en los iconos
            pilas = true,             -- número de acumulaciones en los iconos
        },
        estados = {},       -- configuración de cada estado (la rellena Estados.lua)
        indicadores = {},   -- configuración de cada indicador (abajo)
        propios = {},       -- estados creados por el usuario: id -> { nombre, tipo, hechizos, mio, falta, color }
        debuffsBanda = { activo = true, extra = "", ignorar = "" },
        clics = {},         -- "mod|boton" -> { tipo = "target"|"menu"|"spell"|"macro"|"none", valor = "" }
    },
}

local indDefaults = B.DEFAULTS.profile.indicadores
for _, d in ipairs(B.IND) do
    indDefaults[d.key] = {
        activo = true, estados = IND_DEF[d.key] or {},
        punto = d.punto, x = d.x or 0, y = d.y or 0, tam = d.tam or 0, max = d.max, dir = d.dir,
    }
end

-- Clics por defecto: izquierdo = objetivo, derecho = menú
B.DEFAULTS.profile.clics["|1"] = { tipo = "target", valor = "" }
B.DEFAULTS.profile.clics["|2"] = { tipo = "menu", valor = "" }

-------------------------------------------------------------------------------
-- Utilidades
-------------------------------------------------------------------------------
function B:P() return self.db and self.db.profile end

function B:Print(msg) C:Print("|cffc8a45a" .. L.TITULO .. "|r: " .. tostring(msg)) end

-- Recorta un texto UTF-8 a n letras
function B.Utf8Sub(s, n)
    if not s or n <= 0 then return s end
    local i, count, len = 1, 0, #s
    while i <= len do
        count = count + 1
        if count > n then return s:sub(1, i - 1) end
        local c = s:byte(i)
        if c >= 240 then i = i + 4 elseif c >= 224 then i = i + 3 elseif c >= 192 then i = i + 2 else i = i + 1 end
    end
    return s
end

function B.Color(t, def)
    if type(t) ~= "table" then t = def or { 1, 1, 1, 1 } end
    if t.r then return t.r, t.g or 1, t.b or 1, t.a or 1 end
    return t[1] or 1, t[2] or 1, t[3] or 1, t[4] or 1
end

-- Cola de cosas que esperan a salir de combate
B.cola = {}
function B:FueraDeCombate(clave, fn)
    if not InCombatLockdown() then fn(); return end
    self.cola[clave] = fn
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
B.evFrame = ev
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        B.db = C:NewDB("CentinelaBandaDB", B.DEFAULTS)
        C:BindDB("banda", B.db)
        if B.Estados then B.Estados:PrepararPropios() end
    elseif event == "PLAYER_LOGIN" then
        B:Iniciar()
    elseif event == "PLAYER_REGEN_ENABLED" then
        local cola = B.cola
        B.cola = {}
        for _, fn in pairs(cola) do
            local ok, err = pcall(fn)
            if not ok then geterrorhandler()(err) end
        end
    end
end)

function B:Iniciar()
    if self.iniciado then return end
    self.iniciado = true
    local _, clase = UnitClass("player")
    self.CLASE = clase
    if self.Estados then self.Estados:Preparar() end
    if self.Marcos then self.Marcos:Iniciar() end
    if self.Clics then self.Clics:Aplicar() end
end

-- Todo vuelve a leerse (cambio de perfil u opciones grandes)
function B:Reconfigurar()
    if not self.iniciado then return end
    if self.Estados then self.Estados:PrepararPropios(); self.Estados:Preparar() end
    if self.Marcos then self.Marcos:Reconfigurar() end
    if self.Clics then self.Clics:Aplicar() end
    if self.Prueba and self.Prueba.activa then self.Prueba:Redibujar() end
end

-- Cambios de aspecto, estados o indicadores (no tocan nada seguro)
function B:Repintar()
    if not self.iniciado then return end
    if self.Estados then self.Estados:PrepararPropios(); self.Estados:Preparar() end
    if self.Marcos then self.Marcos:Repintar() end
    if self.Prueba and self.Prueba.activa then self.Prueba:Redibujar() end
end

C:Listen("CENTINELA_PROFILE_CHANGED", function() B:Reconfigurar() end)
C:Listen("CENTINELA_MEDIOS", function() B:Repintar() end)

C:RegisterSlash({ "banda", "raid" }, function(resto)
    resto = strlower(strtrim(resto or ""))
    local n = tonumber(resto:match("prueba%s*(%d+)") or resto:match("test%s*(%d+)"))
    if resto:find("^prueba") or resto:find("^test") then
        B.Prueba:Alternar(n or 25)
    elseif resto == "mover" then
        C.EditMode:Toggle(true)
    else
        C:Open("banda")
    end
end, "Marcos de banda: /cen banda [prueba 10|25|40 | mover]")

SLASH_CENTINELABANDA1 = "/cbanda"
SlashCmdList.CENTINELABANDA = function(msg)
    local n = tonumber((msg or ""):match("(%d+)"))
    if (msg or ""):find("prueba") or (msg or ""):find("test") then B.Prueba:Alternar(n or 25) else C:Open("banda") end
end
