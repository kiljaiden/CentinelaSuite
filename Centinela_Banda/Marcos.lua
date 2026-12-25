--[[
    Centinela Marcos de Banda - marcos y disposición
    Cabeceras seguras del juego (SecureGroupHeaderTemplate): se crean y se cambian SOLO fuera de combate.
    Los botones se crean todos de golpe al iniciar (startingIndex negativo) para que en combate no haga falta crear nada.
      Disposiciones: por grupo (una columna por grupo), por clase, por rol (tanques / sanadores / daño), por nombre, todos juntos.
      Tamaños: solo, grupo, banda de 10, 25 y 40, cada uno con su disposición, su tamaño de marco y sus grupos.
]]
local _, NS = ...
local B = NS.B
local E = B.Estados
local I = B.Indicadores
local C = Centinela

local M = { botones = {}, porGUID = {}, sucios = {}, cabeceras = {} }
B.Marcos = M

local InCombatLockdown = InCombatLockdown

-------------------------------------------------------------------------------
-- Botones (los llama la plantilla XML)
-------------------------------------------------------------------------------
local dropdown
local function MenuInit(self)
    local unit = self.unidad
    if not unit then return end
    local menu, name, id
    if UnitIsUnit(unit, "player") then
        menu = "SELF"
    elseif UnitIsUnit(unit, "pet") then
        menu = "PET"
    elseif UnitIsPlayer(unit) then
        id = tonumber(unit:match("^raid(%d+)$"))
        if id then
            menu = "RAID_PLAYER"; name = GetRaidRosterInfo(id)
        elseif UnitInParty(unit) then
            menu = "PARTY"
        else
            menu = "PLAYER"
        end
    else
        menu = "RAID_TARGET_ICON"; name = RAID_TARGET_ICON
    end
    if menu then UnitPopup_ShowMenu(self, menu, unit, name, id) end
end

local function AbrirMenu(boton, unit)
    if not dropdown then
        dropdown = CreateFrame("Frame", "CentinelaBandaMenu", UIParent, "UIDropDownMenuTemplate")
        UIDropDownMenu_Initialize(dropdown, MenuInit, "MENU")
    end
    dropdown.unidad = unit or boton.unidad
    HideDropDownMenu(1)
    ToggleDropDownMenu(1, nil, dropdown, "cursor", 0, 0)
end
M.AbrirMenu = AbrirMenu

function CentinelaBanda_IniciarBoton(self)
    I:Construir(self)
    if B.db then I:Aplicar(self) end
    self:RegisterForClicks("AnyUp")
    self.menu = AbrirMenu
    M.botones[#M.botones + 1] = self
    if not InCombatLockdown() then
        if B.Clics then B.Clics:AplicarBoton(self) end
        if M.ancho then self:SetWidth(M.ancho); self:SetHeight(M.alto) end
    end
end

function CentinelaBanda_CambioAtributo(self, name, value)
    if name == "unit" then
        self.unidad = value
        M:MapaGUID()
        M:Sucio(self)
    end
end

function CentinelaBanda_Mostrar(self)
    M:MapaGUID()
    M:Sucio(self)
end

function CentinelaBanda_Entrar(self)
    self.encima = true
    M:Sucio(self, true)
    local p = B:P()
    local modo = p and p.tooltip or "fuera"
    if self.unidad and (modo == "siempre" or (modo == "fuera" and not InCombatLockdown())) then
        GameTooltip_SetDefaultAnchor(GameTooltip, self)
        GameTooltip:SetUnit(self.unidad)
        GameTooltip:Show()
    end
end

function CentinelaBanda_Salir(self)
    self.encima = nil
    M:Sucio(self, true)
    GameTooltip:Hide()
end

-------------------------------------------------------------------------------
-- Actualización
-------------------------------------------------------------------------------
function M:Sucio(b, ya)
    if not b then return end
    self.sucios[b] = true
    if ya then self:Procesar() end
end

function M:TodosSucios()
    for _, b in ipairs(self.botones) do self.sucios[b] = true end
end

function M:MapaGUID()
    local map = self.porGUID
    wipe(map)
    for _, b in ipairs(self.botones) do
        local u = b.unidad
        if u and b:IsVisible() then
            local g = UnitGUID(u)
            if g then
                local t = map[g]
                if not t then map[g] = b elseif type(t) == "table" and t.unidad then map[g] = { t, b } elseif type(t) == "table" then t[#t + 1] = b end
            end
        end
    end
end

local function PorGUID(guid, fn)
    local t = M.porGUID[guid]
    if not t then return end
    if t.unidad then fn(t) else for _, b in ipairs(t) do fn(b) end end
end

local function MarcarGUID(guid)
    PorGUID(guid, function(b) M.sucios[b] = true end)
end
M.MarcarGUID = MarcarGUID

function M:MarcarUnidad(unit)
    local g = unit and UnitGUID(unit)
    if g then MarcarGUID(g) end
end

function M:Procesar()
    for b in pairs(self.sucios) do
        self.sucios[b] = nil
        if b:IsVisible() and b.unidad then
            E:Foto(b)
            E:Calcular(b)
            I:Pintar(b)
        end
    end
end

function M:RevisarRango()
    for _, b in ipairs(self.botones) do
        local u = b.unidad
        local s = b.foto
        if u and s and s.existe and b:IsVisible() then
            local r = E:EnRango(u)
            if r ~= s.rango then self.sucios[b] = true end
        end
    end
end

-------------------------------------------------------------------------------
-- Tamaño actual del grupo
-------------------------------------------------------------------------------
function M:TamanoActual()
    local nRaid = GetNumRaidMembers() or 0
    if nRaid > 0 then
        local _, tipo, _, _, maxJ = GetInstanceInfo()
        if (tipo == "raid" or tipo == "pvp") and maxJ and maxJ > 0 then
            if maxJ <= 10 then return "b10" elseif maxJ <= 25 then return "b25" else return "b40" end
        end
        if nRaid <= 10 then return "b10" elseif nRaid <= 25 then return "b25" end
        return "b40"
    end
    if (GetNumPartyMembers() or 0) > 0 then return "grupo" end
    return "solo"
end

-------------------------------------------------------------------------------
-- Cabeceras
-------------------------------------------------------------------------------
local function NuevaCabecera(nombre, mascotas)
    local h = CreateFrame("Frame", "CentinelaBanda" .. nombre, M.contenedor, mascotas and "SecureGroupPetHeaderTemplate" or "SecureGroupHeaderTemplate")
    h:SetAttribute("template", "CentinelaBandaBotonTemplate")
    h:SetAttribute("templateType", "Button")
    h:SetAttribute("unitsPerColumn", 5)
    h:SetAttribute("maxColumns", 1)
    h:SetAttribute("point", "TOP")
    h:SetAttribute("xOffset", 0)
    h:SetAttribute("yOffset", -2)
    -- con más de una columna el juego hace strupper(columnAnchorPoint): nunca puede faltar
    h:SetAttribute("columnAnchorPoint", "LEFT")
    h:SetAttribute("columnSpacing", 4)
    h.initialConfigFunction = function(b)
        if not InCombatLockdown() and M.ancho then b:SetWidth(M.ancho); b:SetHeight(M.alto) end
    end
    M.cabeceras[nombre] = h
    return h
end

-- Crea los botones de una cabecera de golpe (fuera de combate)
local function Precrear(h, n)
    h:SetAttribute("showRaid", true); h:SetAttribute("showParty", true); h:SetAttribute("showPlayer", true); h:SetAttribute("showSolo", true)
    -- el juego crea min(inicio - 1 + porColumna * columnas, unidades) - (inicio - 1) botones: hacen falta columnas de sobra
    h:SetAttribute("unitsPerColumn", 5)
    h:SetAttribute("maxColumns", math.ceil(n / 5))
    h:SetAttribute("startingIndex", -(n - 1))
    h:Show()
    h:SetAttribute("startingIndex", 1)
end

function M:CrearCabeceras()
    if self.creadas then return end
    self.creadas = true
    for i = 1, 8 do Precrear(NuevaCabecera("Grupo" .. i), 5) end
    Precrear(NuevaCabecera("Unico"), 40)
    for i = 1, 3 do Precrear(NuevaCabecera("Rol" .. i), 25) end
    Precrear(NuevaCabecera("Mascotas", true), 20)
    for _, h in pairs(self.cabeceras) do h:Hide() end
end

-- Atributo de tamaño para los botones que el juego cree (si los crea en combate)
local function FijarTamanoInicial(h, w, alto)
    h:SetAttribute("initialConfigFunction", string.format("self:SetWidth(%d) self:SetHeight(%d)", w, alto))
end

-------------------------------------------------------------------------------
-- Disposición
-------------------------------------------------------------------------------
local CLASES = "WARRIOR,DEATHKNIGHT,PALADIN,DRUID,PRIEST,SHAMAN,MAGE,WARLOCK,HUNTER,ROGUE"

local function Direcciones(p)
    local esq = p.esquina or "TOPLEFT"
    local vy = esq:find("TOP") and -1 or 1
    local hx = esq:find("LEFT") and 1 or -1
    return esq, vy, hx
end

local function AtributosOrientacion(h, p)
    local _, vy, hx = Direcciones(p)
    local esp = p.espacio or 2
    if p.orientacion == "horizontal" then
        h:SetAttribute("point", hx > 0 and "LEFT" or "RIGHT")
        h:SetAttribute("xOffset", hx * esp); h:SetAttribute("yOffset", 0)
        h:SetAttribute("columnAnchorPoint", vy < 0 and "TOP" or "BOTTOM")
    else
        h:SetAttribute("point", vy < 0 and "TOP" or "BOTTOM")
        h:SetAttribute("xOffset", 0); h:SetAttribute("yOffset", vy * esp)
        h:SetAttribute("columnAnchorPoint", hx > 0 and "LEFT" or "RIGHT")
    end
    h:SetAttribute("columnSpacing", p.espacioGrupos or 4)
end

-- Coloca h en la ranura i (grupos fijos) o detrás de prev (encadenado)
local function Colocar(h, p, i, prev)
    local esq, vy, hx = Direcciones(p)
    local espG = p.espacioGrupos or 4
    h:ClearAllPoints()
    if prev then
        if p.orientacion == "horizontal" then
            local rel = (vy < 0 and "BOTTOM" or "TOP") .. (hx > 0 and "LEFT" or "RIGHT")
            h:SetPoint(esq, prev, rel, 0, vy * espG)
        else
            local rel = (vy < 0 and "TOP" or "BOTTOM") .. (hx > 0 and "RIGHT" or "LEFT")
            h:SetPoint(esq, prev, rel, hx * espG, 0)
        end
    else
        if p.orientacion == "horizontal" then
            h:SetPoint(esq, M.contenedor, esq, 0, vy * (i - 1) * (M.alto + espG))
        else
            h:SetPoint(esq, M.contenedor, esq, hx * (i - 1) * (M.ancho + espG), 0)
        end
    end
end

local function Mostrar(h, raid, party, player, solo)
    h:SetAttribute("showRaid", raid and true or nil)
    h:SetAttribute("showParty", party and true or nil)
    h:SetAttribute("showPlayer", player and true or nil)
    h:SetAttribute("showSolo", solo and true or nil)
end

-- Listas de nombres por rol (tanques, sanadores, resto)
local function ListasDeRol()
    local t, s, d = {}, {}, {}
    local function Meter(unit)
        local name, realm = UnitName(unit)
        if not name then return end
        if realm and realm ~= "" then name = name .. "-" .. realm end
        local tank, heal
        if UnitGroupRolesAssigned then tank, heal = UnitGroupRolesAssigned(unit) end
        if tank or (GetPartyAssignment and GetPartyAssignment("MAINTANK", unit)) then t[#t + 1] = name
        elseif heal then s[#s + 1] = name
        else d[#d + 1] = name end
    end
    local n = GetNumRaidMembers() or 0
    if n > 0 then
        for i = 1, n do Meter("raid" .. i) end
    else
        Meter("player")
        for i = 1, GetNumPartyMembers() or 0 do Meter("party" .. i) end
    end
    return table.concat(t, ","), table.concat(s, ","), table.concat(d, ",")
end

function M:Disponer()
    if InCombatLockdown() then
        B:FueraDeCombate("disponer", function() M:Disponer() end)
        return
    end
    if not self.creadas then self:CrearCabeceras() end
    local p = B:P()
    local cont = self.contenedor
    for _, h in pairs(self.cabeceras) do h:Hide() end
    if B.Prueba and B.Prueba.activa then cont:Show(); return end
    if not p.activo then return end

    local tam = self:TamanoActual()
    local t = p.tamanos[tam]
    self.tamano = tam
    if not t or not t.mostrar then return end

    self.ancho, self.alto = t.ancho or 64, t.alto or 34
    cont:SetScale(p.escala or 1)
    -- tamaño de todos los botones
    for _, b in ipairs(self.botones) do
        b:SetWidth(self.ancho); b:SetHeight(self.alto)
        I:Aplicar(b)
    end

    local enRaid = tam ~= "solo" and tam ~= "grupo"
    local enSolo = tam == "solo"
    local grupos = math.max(1, math.min(8, t.grupos or 8))
    local filtro = {}
    for i = 1, grupos do filtro[i] = tostring(i) end
    filtro = table.concat(filtro, ",")
    local disp = t.disposicion or "grupo"
    local orden = p.ordenNombre and "NAME" or "INDEX"
    local ultimo, columnas, filas = nil, 1, 5

    local function Preparar(h)
        AtributosOrientacion(h, p)
        FijarTamanoInicial(h, self.ancho, self.alto)
        h:SetAttribute("sortMethod", orden)
        h:SetAttribute("groupBy", nil); h:SetAttribute("groupingOrder", nil)
        h:SetAttribute("nameList", nil); h:SetAttribute("groupFilter", nil)
    end

    if disp == "grupo" then
        if enRaid then
            for i = 1, grupos do
                local h = self.cabeceras["Grupo" .. i]
                Preparar(h)
                h:SetAttribute("groupFilter", tostring(i))
                h:SetAttribute("unitsPerColumn", 5); h:SetAttribute("maxColumns", 1)
                Mostrar(h, true, false, false, false)
                Colocar(h, p, i)
                h:Show()
                ultimo = h
            end
            columnas = grupos
        else
            local h = self.cabeceras.Grupo1
            Preparar(h)
            h:SetAttribute("unitsPerColumn", 5); h:SetAttribute("maxColumns", 1)
            Mostrar(h, false, true, true, enSolo)
            Colocar(h, p, 1)
            h:Show()
            ultimo = h
        end
    elseif disp == "rol" then
        local lt, ls, ld = ListasDeRol()
        local listas = { lt, ls, ld }
        local prev
        for i = 1, 3 do
            local h = self.cabeceras["Rol" .. i]
            Preparar(h)
            h:SetAttribute("nameList", listas[i])
            h:SetAttribute("unitsPerColumn", 5); h:SetAttribute("maxColumns", 8)
            Mostrar(h, true, true, true, enSolo)
            Colocar(h, p, 1, prev)
            h:Show()
            prev = h
        end
        ultimo = prev
        columnas = math.max(3, math.ceil((GetNumRaidMembers() or 0) / 5))
        self.rolPendiente = nil
    else
        local h = self.cabeceras.Unico
        Preparar(h)
        h:SetAttribute("groupFilter", filtro)
        if disp == "clase" then
            h:SetAttribute("groupBy", "CLASS"); h:SetAttribute("groupingOrder", CLASES)
        elseif disp == "nombre" then
            h:SetAttribute("sortMethod", "NAME")
        end
        h:SetAttribute("unitsPerColumn", 5); h:SetAttribute("maxColumns", 8)
        Mostrar(h, true, true, true, enSolo)
        Colocar(h, p, 1)
        h:Show()
        ultimo = h
        columnas = enRaid and grupos or 1
    end

    -- mascotas
    if t.mascotas then
        local h = self.cabeceras.Mascotas
        Preparar(h)
        h:SetAttribute("groupFilter", filtro)
        h:SetAttribute("unitsPerColumn", 5); h:SetAttribute("maxColumns", 8)
        Mostrar(h, true, true, true, enSolo)
        if disp == "grupo" and enRaid then Colocar(h, p, grupos + 1) else Colocar(h, p, 1, ultimo) end
        h:Show()
        columnas = columnas + 1
    end

    -- tamaño del contenedor (para el modo edición)
    self:TamanoContenedor(columnas, filas)
    cont:Show()
    self:MapaGUID()
    self:TodosSucios()
end

function M:TamanoContenedor(columnas, filas)
    local p = B:P()
    local w, h = self.ancho or 64, self.alto or 34
    local esp, espG = p.espacio or 2, p.espacioGrupos or 4
    local largo = filas * h + (filas - 1) * esp
    local ancho = columnas * w + (columnas - 1) * espG
    if p.orientacion == "horizontal" then
        largo = filas * w + (filas - 1) * esp
        ancho = columnas * h + (columnas - 1) * espG
        self.contenedor:SetWidth(math.max(20, largo)); self.contenedor:SetHeight(math.max(20, ancho))
    else
        self.contenedor:SetWidth(math.max(20, ancho)); self.contenedor:SetHeight(math.max(20, largo))
    end
end

-- Cambios de aspecto que no tocan nada seguro
function M:Repintar()
    if B.Indicadores then I:Preparar() end
    for _, b in ipairs(self.botones) do I:Aplicar(b) end
    self:TodosSucios()
    self:Procesar()
end

function M:Reconfigurar()
    I:Preparar()
    E:PrepararZona()
    self:Disponer()
    self:Repintar()
    self:OcultarBlizzard()
end

-------------------------------------------------------------------------------
-- Marcos de grupo del juego
-------------------------------------------------------------------------------
function M:OcultarBlizzard()
    local p = B:P()
    if not p or not p.ocultarBlizzard or not p.activo then return end
    B:FueraDeCombate("ocultarBlizzard", function()
        if not M.escondite then
            M.escondite = CreateFrame("Frame")
            M.escondite:Hide()
        end
        for i = 1, 4 do
            local f = _G["PartyMemberFrame" .. i]
            if f and f:GetParent() ~= M.escondite then
                f:UnregisterAllEvents()
                f:SetParent(M.escondite)
                local pet = _G["PartyMemberFrame" .. i .. "PetFrame"]
                if pet then pet:UnregisterAllEvents() end
            end
        end
        if PartyMemberBackground then PartyMemberBackground:SetParent(M.escondite) end
    end)
end

-------------------------------------------------------------------------------
-- Eventos
-------------------------------------------------------------------------------
local EV_UNIDAD = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_AURA", "UNIT_NAME_UPDATE", "UNIT_THREAT_SITUATION_UPDATE",
    "UNIT_MANA", "UNIT_RAGE", "UNIT_ENERGY", "UNIT_RUNIC_POWER", "UNIT_MAXMANA", "UNIT_MAXRAGE", "UNIT_MAXENERGY",
    "UNIT_MAXRUNIC_POWER", "UNIT_DISPLAYPOWER", "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE", "UNIT_FLAGS",
    "UNIT_FACTION", "UNIT_DYNAMIC_FLAGS", "PLAYER_FLAGS_CHANGED", "UNIT_CONNECTION", "UNIT_PET",
    "PARTY_MEMBER_DISCONNECTED", "PARTY_MEMBER_ENABLE", "PARTY_MEMBER_DISABLE",
}
local EV_TODOS = {
    "PLAYER_TARGET_CHANGED", "RAID_TARGET_UPDATE", "PARTY_LEADER_CHANGED", "PARTY_LOOT_METHOD_CHANGED",
    "PLAYER_ROLES_ASSIGNED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
}
local EV_GRUPO = { "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }

local function MaestroDespojador()
    local metodo, pid, rid = GetLootMethod()
    B.mlGUID = nil
    if metodo ~= "master" then return end
    if rid then B.mlGUID = UnitGUID("raid" .. rid)
    elseif pid then B.mlGUID = (pid == 0) and UnitGUID("player") or UnitGUID("party" .. pid) end
end

function M:OnEvent(event, unit)
    if event == "READY_CHECK" or event == "READY_CHECK_CONFIRM" then
        B.listoActivo = true
        if self.listoFin then self.listoFin:Cancel(); self.listoFin = nil end
        if event == "READY_CHECK_CONFIRM" and unit then self:MarcarUnidad(unit) else self:TodosSucios() end
        return
    elseif event == "READY_CHECK_FINISHED" then
        self:TodosSucios()
        self.listoFin = C:After(6, function()
            B.listoActivo = false; M.listoFin = nil; M:TodosSucios()
        end)
        return
    end
    for _, e in ipairs(EV_GRUPO) do
        if e == event then
            MaestroDespojador()
            local tam = self:TamanoActual()
            local disp = B:P().tamanos[tam] and B:P().tamanos[tam].disposicion
            if tam ~= self.tamano or disp == "rol" then
                self:Disponer()
            end
            if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then E:PrepararZona() end
            self:MapaGUID()
            self:TodosSucios()
            return
        end
    end
    if event == "PARTY_LOOT_METHOD_CHANGED" then MaestroDespojador(); self:TodosSucios(); return end
    if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_TARGET_CHANGED"
        or event == "RAID_TARGET_UPDATE" or event == "PARTY_LEADER_CHANGED" or event == "PLAYER_ROLES_ASSIGNED" then
        if event == "PLAYER_REGEN_DISABLED" and B.Prueba and B.Prueba.activa then B.Prueba:Alternar() end
        self:TodosSucios()
        return
    end
    if unit then
        self:MarcarUnidad(unit)
        if event == "UNIT_PET" then self:MapaGUID() end
    else
        self:TodosSucios()
    end
end

function M:Iniciar()
    local p = B:P()
    local cont = CreateFrame("Frame", "CentinelaBandaContenedor", UIParent)
    cont:SetWidth(300); cont:SetHeight(180)
    cont:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -260)
    cont:SetFrameStrata("LOW")
    cont:SetClampedToScreen(true)
    self.contenedor = cont
    C.EditMode:Register(cont, B.L.TITULO, "banda")

    B.healComm = LibStub and LibStub("LibHealComm-4.0", true) or nil
    B.absorbs = LibStub and LibStub("AbsorbsMonitor-1.0", true) or nil

    I:Preparar()

    local ev = CreateFrame("Frame")
    self.ev = ev
    for _, e in ipairs(EV_UNIDAD) do pcall(ev.RegisterEvent, ev, e) end
    for _, e in ipairs(EV_TODOS) do pcall(ev.RegisterEvent, ev, e) end
    for _, e in ipairs(EV_GRUPO) do pcall(ev.RegisterEvent, ev, e) end
    for _, e in ipairs({ "READY_CHECK", "READY_CHECK_CONFIRM", "READY_CHECK_FINISHED" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function(_, event, ...) M:OnEvent(event, ...) end)

    local acum, acumR = 0, 0
    ev:SetScript("OnUpdate", function(_, el)
        acum, acumR = acum + el, acumR + el
        if acum >= 0.08 then acum = 0; M:Procesar() end
        if acumR >= 0.3 then acumR = 0; M:RevisarRango() end
    end)

    -- sanación entrante y absorciones
    local hc = B.healComm
    if hc and hc.RegisterCallback then
        local function Sanacion(_, _, _, _, _, ...)
            for i = 1, select("#", ...) do
                local g = select(i, ...)
                if type(g) == "string" then MarcarGUID(g) end
            end
        end
        local function PorGuid(_, guid) if guid then MarcarGUID(guid) end end
        for _, e in ipairs({ "HealComm_HealStarted", "HealComm_HealUpdated", "HealComm_HealDelayed", "HealComm_HealStopped" }) do
            pcall(hc.RegisterCallback, M, e, Sanacion)
        end
        pcall(hc.RegisterCallback, M, "HealComm_ModifierChanged", PorGuid)
        pcall(hc.RegisterCallback, M, "HealComm_GUIDDisappeared", PorGuid)
    end
    local am = B.absorbs
    if am and am.RegisterCallback then
        pcall(am.RegisterCallback, M, "UnitUpdated", function(_, guid) if guid then MarcarGUID(guid) end end)
        pcall(am.RegisterCallback, M, "EffectApplied", function(_, _, _, guid) if guid then MarcarGUID(guid) end end)
    end

    MaestroDespojador()
    B:FueraDeCombate("crear", function()
        M:CrearCabeceras()
        M:Disponer()
        M:OcultarBlizzard()
    end)
    if not p.activo then cont:Hide() end
end
