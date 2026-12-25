--[[
    Centinela Damage Meter - arranque, variables guardadas, comandos y convivencia.

    Convive con Details y Skada: tiene su propio marco de eventos, su global (CentinelaMeter) y sus variables
    (CentinelaMeterDB). Con Wargames Medidor cargado se aparta (M:CededToWargames).
]]
local ADDON, NS = ...
local M = NS.M
local L = NS.L

-------------------------------------------------------------------------------
-- Ventanas emergentes
-------------------------------------------------------------------------------
StaticPopupDialogs["CENTINELA_DM_RESET"] = {
    text = "|cffc8a45aCentinela|r Damage Meter\n\n" .. L["Reset all meter data?"],
    button1 = YES, button2 = NO, timeout = 0, whileDead = 1, hideOnEscape = 1,
    OnAccept = function() M:Reset(); M:Print(L["Data reset."]) end,
}
StaticPopupDialogs["CENTINELA_DM_RESET_INSTANCE"] = {
    text = "|cffc8a45aCentinela|r Damage Meter\n\n" .. L["You entered a new instance. Reset meter data?"],
    button1 = YES, button2 = NO, timeout = 30, whileDead = 1, hideOnEscape = 1,
    OnAccept = function() M:Reset(); M:Print(L["Data reset."]) end,
}

function M:AskReset() StaticPopup_Show("CENTINELA_DM_RESET") end

function M:ApplySettings()
    if M.Windows then M.Windows:ApplySettings() end
    if M.Detail and M.Detail.frame and M.Detail.frame:IsShown() then M.Detail:Refresh() end
end

-------------------------------------------------------------------------------
-- Comandos: /medidor, /cdmeter y /cdm (si ningún otro addon lo usa)
-------------------------------------------------------------------------------
local function Help()
    M:Print(L["Commands:"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor - " .. L["show / hide the windows"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor opciones - " .. L["options"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor reset - " .. L["reset data"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor nueva - " .. L["new window"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor grafico - " .. L["combat graph"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor yo - " .. L["your player details"])
    DEFAULT_CHAT_FRAME:AddMessage("  /medidor informe - " .. L["report the first window"])
end

local function Slash(msg)
    msg = string.lower(strtrim(msg or ""))
    if msg == "" or msg == "toggle" or msg == "mostrar" then
        local shown = M.Windows:Toggle()
        M:Print(shown and L["Windows shown."] or L["Windows hidden (data is still collected)."])
    elseif msg == "opciones" or msg == "config" or msg == "options" or msg == "opc" then
        M:OpenOptions()
    elseif msg == "reset" or msg == "borrar" then
        M:AskReset()
    elseif msg == "nueva" or msg == "new" then
        M.Windows:AddWindow()
    elseif msg == "grafico" or msg == "gráfico" or msg == "graph" then
        M:OpenGraph("current")
    elseif msg == "yo" or msg == "me" then
        M:OpenDetail("current", UnitGUID("player"), "damage")
    elseif msg == "informe" or msg == "report" then
        local w = M.Windows.wins[1]
        if w and w.view then M:OpenReport(w.view) end
    elseif msg == "posiciones" or msg == "reposition" then
        M.Windows:ResetPositions()
    else
        Help()
    end
end

local function SlashTaken(cmd)
    cmd = string.upper(cmd)
    for name in pairs(SlashCmdList) do
        for i = 1, 9 do
            local v = _G["SLASH_" .. name .. i]
            if not v then break end
            if string.upper(v) == cmd and name ~= "CENTINELADM" then return true end
        end
    end
    return false
end

local function RegisterSlash()
    SlashCmdList["CENTINELADM"] = Slash
    SLASH_CENTINELADM1 = "/medidor"
    SLASH_CENTINELADM2 = "/cdmeter"
    -- /cdm es de Wargames Cooldown Manager si está activo (carga después: SlashTaken aún no lo ve)
    local cdm, _, _, on = GetAddOnInfo("WargamesCooldownManager")
    if not (cdm and on) and not SlashTaken("/cdm") then SLASH_CENTINELADM3 = "/cdm" end
end

-------------------------------------------------------------------------------
-- Reloj del medidor: tic de datos cada 0,5 s y refresco de ventanas cada «updateInterval»
-------------------------------------------------------------------------------
local driver = CreateFrame("Frame")
local tickAcc, drawAcc = 0, 0
local lastHidden
local function OnUpdate(_, el)
    tickAcc = tickAcc + el
    drawAcc = drawAcc + el
    if tickAcc >= 0.5 then
        tickAcc = 0
        M:Tick()
    end
    if drawAcc >= (M.db.updateInterval or 0.5) then
        drawAcc = 0
        local hidden = M.Windows.Hidden()
        if M.dirty or M:IsActive() or hidden ~= lastHidden then
            M.dirty = false
            lastHidden = hidden
            M.Windows:UpdateAll()
        end
    end
end

-------------------------------------------------------------------------------
-- La Suite (opcional): eventos de jefe y modo edición
-------------------------------------------------------------------------------
local function Args(evName, ...)
    -- la Suite puede pasar o no el nombre del evento como primer argumento
    if (...) == evName then return select(2, ...) end
    return ...
end

local function HookSuite()
    local C = M:Suite()
    if not C or type(C.Listen) ~= "function" then return end
    pcall(C.Listen, C, "CENTINELA_ENCOUNTER_START", function(...)
        local _, name = Args("CENTINELA_ENCOUNTER_START", ...)
        M:EncounterStart(name)
    end, "CentinelaMeter")
    pcall(C.Listen, C, "CENTINELA_ENCOUNTER_END", function(...)
        local _, name, victory = Args("CENTINELA_ENCOUNTER_END", ...)
        M:EncounterEnd(name, victory)
    end, "CentinelaMeter")
    pcall(C.Listen, C, "CENTINELA_WIPE", function() M:EncounterEnd(nil, false) end, "CentinelaMeter")
    pcall(C.Listen, C, "CENTINELA_EDITMODE", function(...)
        local active = Args("CENTINELA_EDITMODE", ...)
        M.Windows.editMode = active and true or false
        if not active then M.Windows:SaveAllPositions() end
        M.Windows:UpdateAll()
    end, "CentinelaMeter")
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
M:On("ADDON_LOADED", function(_, name)
    if name ~= ADDON then return end
    local sv = CentinelaMeterDB
    if type(sv) ~= "table" then sv = {}; CentinelaMeterDB = sv end
    sv.profile = M.CopyDefaults(M.defaults, sv.profile)
    sv.data = type(sv.data) == "table" and sv.data or {}
    sv.version = 1
    M.sv, M.db = sv, sv.profile
    local C = M:Suite()
    if C and type(C.BindDB) == "function" then pcall(C.BindDB, C, "meter", sv) end
end)

-- (6.0.1) Wargames Medidor es el medidor principal de la comunidad: si está cargado (y su opción «Medidor
-- único» sigue encendida), este se aparta del todo: ni ventanas, ni datos, ni la orden /medidor (es de los dos).
function M:CededToWargames()
    if not IsAddOnLoaded("WargamesMedidor") then return false end
    local db = _G.WargamesMedidorDB
    return not (type(db) == "table" and db.unico == false)
end

M:On("PLAYER_LOGIN", function()
    if not M.db then return end
    if M:CededToWargames() then
        M.ceded = true
        SlashCmdList["CENTINELADM"] = function() M:Print("el medidor de daño de la comunidad es Wargames Medidor (/wmed). Este queda apagado mientras esté cargado.") end
        SLASH_CENTINELADM1 = "/cdmeter"
        return
    end
    M:BuildSpellLists()
    M:InitData(M.sv.data)
    M.Windows:Init()
    HookSuite()
    RegisterSlash()
    driver:SetScript("OnUpdate", OnUpdate)
end)

M:On("PLAYER_LOGOUT", function()
    if M.db and not M.ceded then
        M.Windows:SaveAllPositions()
        M:CompactForSave()
    end
end)

-- Al entrar en otra mazmorra o banda: preguntar (o no) si se borran los datos
M:On("PLAYER_ENTERING_WORLD", function()
    if not M.db or not M.sv or M.ceded then return end
    local inInstance, kind = IsInInstance()
    if not inInstance or (kind ~= "raid" and kind ~= "party") then return end
    local zone = GetRealZoneText() or ""
    local data = M.sv.data
    if data.lastZone == zone then return end
    data.lastZone = zone
    local mode = M.db.resetOnInstance
    local hasData = data.total ~= nil or (data.history and #data.history > 0)
    if not hasData or mode == "no" or not M.db.enabled then return end
    if mode == "yes" then M:Reset() else StaticPopup_Show("CENTINELA_DM_RESET_INSTANCE") end
end)

-- Páginas en el centro de control (la Suite carga antes: OptionalDeps)
M:RegisterSuite()
