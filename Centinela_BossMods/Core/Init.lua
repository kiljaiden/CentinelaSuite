--[[
    Centinela Boss Mods 6 - arranque
      ADDON_LOADED  : base de datos (C:NewDB + C:BindDB "bossmods") y aviso de cambio de perfil
      PLAYER_LOGIN  : (o el onInit de la Suite, lo que llegue antes) registro de combate, fallos, voces, barras,
                      avisos, circulos, ventana de banda/mazmorra, /pull y /descanso, y los ajustes aplicados.
      Los modulos de jefe se construyen solos al entrar en su instancia (Core\Module.lua: PLAYER_ENTERING_WORLD /
      ZONE_CHANGED_NEW_AREA -> BM:BuildInstance -> BM:RunDeclared); aqui se comprueba tambien al arrancar.
    Creado por Don Arequipa - Lider de la Comunidad Wargames
]]
local ADDON, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

BM.VERSION = (GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version")) or "6.0.0"
BM.ICON = "Interface\\Icons\\Achievement_Boss_LichKing"

local function Safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
end

-------------------------------------------------------------------------------
-- Modo edicion de la Suite: se ven las anclas de las barras y de los circulos
-------------------------------------------------------------------------------
local function OnEditMode(active)
    BM.unlocked = active and true or false
    if BM.Bars and BM.Bars.ShowAnchors then BM.Bars:ShowAnchors(BM.unlocked) end
    if BM.HeadMarks and BM.HeadMarks.ShowAnchor then BM.HeadMarks:ShowAnchor(BM.unlocked) end
end

-------------------------------------------------------------------------------
-- Pruebas (todo a la vez)
-------------------------------------------------------------------------------
function BM:TestAll()
    if BM.Bars then BM.Bars:Test() end
    if BM.Warnings then BM.Warnings:Test() end
    if BM.HeadMarks then BM.HeadMarks:Test() end
    if BM.Panels then BM.Panels:Test() end
    if BM.Adds then BM.Adds:Test() end
    if BM.Central then BM.Central:Test() end
    if BM.Encounter then BM.Encounter:Test() end
    if BM.Ventana then BM.Ventana:Test() end
end

-- Detiene todo: encuentros (sin apuntar), barras, avisos y circulos
function BM:StopAll()
    if BM.Combat then
        for i = #C.activeMods, 1, -1 do BM.Combat:End(C.activeMods[i], true, true, true) end
    end
    if BM.Bars then BM.Bars:StopAll() end
    if BM.Warnings then BM.Warnings:StopCount() end
    if BM.HeadMarks then BM.HeadMarks:Clear(nil) end
end

-------------------------------------------------------------------------------
-- Comandos: /cen jefes, /cen pull, /cen descanso, /cen prueba, /cen parar
-------------------------------------------------------------------------------
local function RegisterCommands()
    if not C.RegisterSlash then return end
    C:RegisterSlash({ "jefes", "bm", "bossmods" }, function(rest)
        rest = strtrim(rest or "")
        if rest ~= "" and C.DB.bosses[rest] and BM.OpenBoss then BM:OpenBoss(rest) return end
        if C.Open then C:Open("bossmods") end
    end, L.OPC_HELP_BOSSMODS)
    C:RegisterSlash({ "pull" }, function(rest) BM.Sync:StartPull(tonumber(strtrim(rest or "")) or 10) end, L.OPC_HELP_PULL)
    C:RegisterSlash({ "descanso", "break" }, function(rest) BM.Sync:StartBreak(tonumber(strtrim(rest or "")) or 5) end, L.OPC_HELP_BREAK)
    C:RegisterSlash({ "prueba", "test" }, function() BM:TestAll() end, L.OPC_HELP_TEST)
    C:RegisterSlash({ "circulos", "círculos", "circles" }, function() BM.HeadMarks:Report() end, L.OPC_HELP_CIRCLES)
    C:RegisterSlash({ "informe", "fallos", "report", "fails" }, function() BM.Fails:ToggleWindow() end, L.OPC_HELP_FAILS)
    C:RegisterSlash({ "parar", "stop" }, function() BM:StopAll() end, L.OPC_HELP_STOP)
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local started = false
function BM:Start()
    if started then return end
    started = true
    if not BM.db then BM:InitDB() end
    for _, step in ipairs({
        function() BM.Combat:Init() end,          -- registro de combate (despachador de la Suite), gritos, deteccion
        function() BM.Fails:Init() end,           -- registro de fallos y muertes
        function() BM.Voice:Init() end,           -- paquetes de voces
        function() BM.Bars:Init() end,            -- anclas de las barras
        function() BM.Warnings:Init() end,        -- texto central, aviso especial, cuenta atras
        function() BM.HeadMarks:Init() end,       -- circulos sobre la cabeza
        function() BM.Central:Init() end,         -- barra central (corporalidad, maná, poder de sangre, espada)
        function() BM.Adds:Init() end,            -- adds del encuentro bajo el marco del jefe
        function() BM.Ventana:Init() end,         -- ventana de banda / mazmorra
        function() BM.Sync:RegisterSlash() end,   -- /pull y /descanso (o /cpull y /cdescanso)
        RegisterCommands,
        function() BM:ApplyAll() end,
    }) do Safe(step) end
    if C.Listen then
        C:Listen("CENTINELA_EDITMODE", OnEditMode, ADDON)
        if C.EditMode and C.EditMode.IsActive and C.EditMode:IsActive() then OnEditMode(true) end
    end
    -- si ya estamos dentro de una instancia (recarga), se construyen sus jefes
    local key = BM:CurrentInstanceKey()
    if key then Safe(BM.BuildInstance, BM, key) end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        self:UnregisterEvent("ADDON_LOADED")
        Safe(BM.InitDB, BM)
        if BM.dbo then
            BM.dbo.OnProfileChanged = function() BM:ProfileChanged() end
        end
        return
    end
    self:UnregisterEvent("PLAYER_LOGIN")
    BM:Start()
end)

-------------------------------------------------------------------------------
-- Registro en el centro de control de la Suite
-------------------------------------------------------------------------------
if C.RegisterAddon then
    C:RegisterAddon({
        key = "bossmods", addon = ADDON, title = "Boss Mods", version = BM.VERSION,
        desc = L.OPC_DESC, icon = BM.ICON, order = 20,
        pages = function(O) if BM.Options then BM.Options:Pages(O) end end,
        onInit = function() BM:Start() end,
        onChange = function() BM:ApplyAll() end,
    })
end
