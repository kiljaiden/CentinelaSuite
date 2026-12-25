--[[
    Centinela - Rastreador de errores (3.4)
    Va en su propia carpeta y con "!" en el nombre para cargarse antes que los demas addons: asi ve tambien los errores de arranque.
    Es silencioso: solo apunta. La ventana, el sobre y las opciones estan en Centinela\UI\Errors.lua, que consulta E.version.
    No depende de nada; si Centinela no llega a cargar, /cenerr escribe los ultimos errores en el chat.

    Cada error: { m = mensaje, s = pila, l = variables, k = "error"|"blocked"|"warning", a = addon, n = veces en total,
                  sn = veces en su ultima sesion, ses = sesion, t = hora, z = zona, c = en combate }
]]
local E = { list = {}, version = 0, unread = 0, session = 0, skipped = 0 }
CentinelaErrores = E

local GetTime, time, debugstack, debuglocals, tostring, type = GetTime, time, debugstack, debuglocals, tostring, type
local MAX_STACK, MAX_LOCALS, PER_SECOND = 4000, 4000, 10

E.defaults = { enabled = true, blocked = true, warnings = false, hidePopups = true, max = 100, sessions = 10 }
E.opt = E.defaults                  -- hasta que se leen los datos guardados

local index = {}                    -- [tipo .. mensaje] = error
local second, newInSecond = 0, 0
local busy, loaded = false, false
local previous = geterrorhandler()

-- Addon culpable: el primero que aparece en el mensaje y, si no, en la pila
local function AddonOf(text)
    for name in text:gmatch("[Aa]dd[Oo]ns[\\/]([^\\/%s]+)[\\/]") do
        if name ~= "!Centinela_Errores" then return name end
    end
end

-- Las direcciones de memoria cambian en cada error: sin ellas, el mismo fallo se cuenta como uno solo
local function KeyOf(kind, msg) return kind .. "|" .. msg:gsub("0?x?%x%x%x%x%x%x%x%x+", "#") end

local function RemoveAt(i)
    local e = table.remove(E.list, i)
    if e then index[KeyOf(e.k, e.m)] = nil end
end

local function Trim()
    while #E.list > (E.opt.max or 100) do RemoveAt(1) end
end

local function Store(kind, msg, stack, locals, times, addon)
    local key = KeyOf(kind, msg)
    local e = index[key]
    if e then
        e.n, e.t = e.n + (times or 1), time()
        if e.ses ~= E.session then
            e.ses, e.sn = E.session, 0
            e.s, e.l = stack or e.s, locals or e.l
            for i = 1, #E.list do if E.list[i] == e then table.remove(E.list, i) break end end
            E.list[#E.list + 1] = e
            E.unread = E.unread + 1
        end
        e.sn = e.sn + (times or 1)
    else
        e = { m = msg, s = stack and stack:sub(1, MAX_STACK) or "", l = locals and locals:sub(1, MAX_LOCALS) or nil, k = kind,
              n = times or 1, sn = times or 1, ses = E.session, t = time(), a = addon or AddonOf(msg) or AddonOf(stack or "") or "?",
              z = GetRealZoneText and GetRealZoneText() or nil, c = InCombatLockdown and InCombatLockdown() and true or nil }
        index[key] = e
        E.list[#E.list + 1] = e
        E.unread = E.unread + 1
        Trim()
    end
    E.version = E.version + 1
end

-- true si cabe uno nuevo en este segundo (un error en OnUpdate no puede costar fotogramas)
local function Room()
    local now = GetTime()
    if now - second >= 1 then second, newInSecond = now, 0 end
    newInSecond = newInSecond + 1
    if newInSecond > PER_SECOND then E.skipped = E.skipped + 1 return false end
    return true
end

local function Handler(msg)
    if busy then return msg end
    if not E.opt.enabled then
        if previous then return previous(msg) end
        return msg
    end
    if canaccessvalue and not canaccessvalue(msg) then return msg end   -- retail: valores secretos del combate
    busy = true
    msg = tostring(msg)
    local known = index[KeyOf("error", msg)]
    if known and known.ses == E.session then
        pcall(Store, "error", msg)
    elseif Room() then
        -- nivel 1 = esta funcion, 2 = el motor, 3 = donde ha fallado
        local level = 3
        if GetCallstackHeight and GetErrorCallstackHeight then
            local at = GetErrorCallstackHeight()
            if at then level = math.max(2, GetCallstackHeight() - (at - 1)) end
        end
        local stack = debugstack(level) or ""
        if stack == "" then stack = debugstack(2) or "" end
        local locals = debuglocals and debuglocals(level) or nil
        if locals == "" then locals = nil end
        pcall(Store, "error", msg, stack, locals)
    end
    busy = false
    return msg
end

seterrorhandler(Handler)

-------------------------------------------------------------------------------
-- Para la ventana
-------------------------------------------------------------------------------
function E:MarkRead() E.unread = 0; E.version = E.version + 1 end
function E:Delete(e)
    for i = 1, #E.list do if E.list[i] == e then RemoveAt(i) break end end
    E.version = E.version + 1
end
function E:Clear()
    for i = #E.list, 1, -1 do RemoveAt(i) end
    E.unread, E.skipped = 0, 0
    E.version = E.version + 1
end
function E:Trim() Trim(); E.version = E.version + 1 end

-- "centinela" (somos el manejador), "buggrabber" (lo tiene el otro y leemos de el) u "otro"
function E:Source()
    if BugGrabber then return "buggrabber" end
    return geterrorhandler() == Handler and "centinela" or "otro"
end

-------------------------------------------------------------------------------
-- !BugGrabber se carga antes y no suelta el manejador: si esta, se copia lo que el apunta
-------------------------------------------------------------------------------
local seen = {}
local function ReadBugGrabber()
    local bg = BugGrabber
    if not (bg and bg.GetDB) or not E.opt.enabled then return end
    local ok, db = pcall(bg.GetDB, bg)
    if not ok or type(db) ~= "table" then return end
    local ses = bg.GetSessionId and bg:GetSessionId()
    for i = math.max(1, #db - 30), #db do
        local x = db[i]
        if type(x) == "table" and type(x.message) == "string" and (not ses or x.session == ses) then
            local n = tonumber(x.counter) or 1
            local more = n - (seen[x] or 0)
            if more > 0 then
                seen[x] = n
                pcall(Store, "error", x.message, type(x.stack) == "string" and x.stack or nil, type(x.locals) == "string" and x.locals or nil, more)
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Datos guardados y acciones bloqueadas
-------------------------------------------------------------------------------
local function Load()
    local db = type(CentinelaErroresDB) == "table" and CentinelaErroresDB or {}
    CentinelaErroresDB = db
    db.opt = type(db.opt) == "table" and db.opt or {}
    for k, v in pairs(E.defaults) do if db.opt[k] == nil then db.opt[k] = v end end
    db.session = (tonumber(db.session) or 0) + 1
    local early, old = E.list, type(db.list) == "table" and db.list or {}
    E.opt, E.session, E.list, E.unread = db.opt, db.session, {}, 0
    for k in pairs(index) do index[k] = nil end
    for _, e in ipairs(old) do
        if type(e) == "table" and type(e.m) == "string" and e.k and (e.ses or 0) > E.session - 1 - (E.opt.sessions or 10) then
            e.n, e.sn, e.s, e.a = e.n or 1, e.sn or 1, e.s or "", e.a or "?"
            E.list[#E.list + 1] = e
            index[KeyOf(e.k, e.m)] = e
        end
    end
    db.list = E.list
    for _, e in ipairs(early) do Store(e.k, e.m, e.s, e.l, e.n, e.a) end
    Trim()
    loaded = true
end

-- Los avisos de Blizzard ("... ha sido bloqueado") se callan si nosotros los apuntamos
function E:ApplyPopups()
    if not UIParent then return end
    local f = (E.opt.enabled and E.opt.blocked and E.opt.hidePopups) and "UnregisterEvent" or "RegisterEvent"
    if f == "RegisterEvent" and not E.popupsHidden then return end
    E.popupsHidden = f == "UnregisterEvent"
    UIParent[f](UIParent, "ADDON_ACTION_FORBIDDEN")
    UIParent[f](UIParent, "ADDON_ACTION_BLOCKED")
end

local frame = CreateFrame("Frame")
for _, ev in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "LUA_WARNING" }) do
    pcall(frame.RegisterEvent, frame, ev)
end
frame:SetScript("OnEvent", function(_, event, a, b)
    if event == "ADDON_LOADED" then
        if a == "!Centinela_Errores" and not loaded then Load() end
    elseif event == "PLAYER_LOGIN" then
        E:ApplyPopups()
    elseif not E.opt.enabled or busy then
        return
    elseif event == "LUA_WARNING" then
        local text = type(b) == "string" and b or a
        if E.opt.warnings and Room() then Store("warning", tostring(text), debugstack(2)) end
    elseif E.opt.blocked and Room() then
        Store("blocked", "[" .. tostring(a) .. "] " .. event .. ": " .. tostring(b), debugstack(2), nil, nil, tostring(a))
    end
end)

-- Cada segundo: leer de BugGrabber o recuperar el manejador si otro addon lo ha cambiado
local acc = 0
frame:SetScript("OnUpdate", function(_, el)
    acc = acc + el
    if acc < 1 then return end
    acc = 0
    if BugGrabber then ReadBugGrabber() return end
    local now = geterrorhandler()
    if now ~= Handler and not E.takenBack then
        E.takenBack = true              -- una sola vez: no nos peleamos con el otro
        previous = now
        seterrorhandler(Handler)
    end
end)

SLASH_CENTINELAERR1 = "/cenerr"
SlashCmdList["CENTINELAERR"] = function()
    if Centinela and Centinela.Errors and Centinela.Errors.ready then Centinela.Errors:Toggle() return end
    local out = DEFAULT_CHAT_FRAME
    out:AddMessage("|cfff6862eCentinela|r Suite: " .. #E.list)
    for i = math.max(1, #E.list - 4), #E.list do
        local e = E.list[i]
        out:AddMessage("|cffff5555" .. e.sn .. "x|r " .. e.m:gsub("|", "||"))
    end
end
