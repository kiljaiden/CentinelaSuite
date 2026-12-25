--[[
    Centinela Suite 6 - Registro ligero de errores de Centinela
    Si hay BugGrabber (o BugSack) no hace nada: ese ya los recoge. Si no, encadena el manejador de errores
    (sin quitar el que hubiera) y guarda solo los que vienen de Centinela, los últimos 30, para copiarlos.
]]
local C = Centinela
local K = C.Kit
local L = C.L

local E = { session = 0 }
C.Errors = E

local MAX = 30

local function List()
    local g = C.db and C.db.global.errors
    if not g then return {} end
    if type(g.list) ~= "table" then g.list = {} end
    return g.list
end

local function Record(msg)
    if not C.db or not C.db.global.errors.enabled then return end
    msg = tostring(msg or "")
    if not msg:find("Centinela", 1, true) then return end
    local list = List()
    local now = date("%Y-%m-%d %H:%M:%S")
    for _, e in ipairs(list) do
        if e.msg == msg then
            e.count = (e.count or 1) + 1
            e.time = now
            return
        end
    end
    local stack = debugstack and debugstack(4, 12, 0) or ""
    table.insert(list, 1, { msg = msg, stack = stack, time = now, count = 1, version = C.VERSION })
    while #list > MAX do table.remove(list) end
    E.session = E.session + 1
    if E.session == 1 then
        C:After(1, function() C:Print(L.ERR_CAUGHT) end)
    end
    if E.frame and E.frame:IsShown() then E:Fill() end
end

function E:Init()
    if self.hooked then return end
    self.hooked = true
    if _G.BugGrabber or IsAddOnLoaded("!BugGrabber") then return end
    local previous = geterrorhandler()
    local busy = false
    seterrorhandler(function(msg, ...)
        if not busy then
            busy = true
            pcall(Record, msg)
            busy = false
        end
        if previous then return previous(msg, ...) end
    end)
end

function E:Text()
    local out = {}
    for i, e in ipairs(List()) do
        out[#out + 1] = string.format("[%d] %s  (x%d, v%s)\n%s\n%s", i, e.time or "?", e.count or 1, e.version or "?",
            e.msg or "", e.stack or "")
    end
    if #out == 0 then return L.ERR_NONE end
    return table.concat(out, "\n")
end

function E:Fill()
    if self.frame then self.frame.area:SetText(self:Text()) end
end

function E:Toggle()
    if not self.frame then
        local f = K:Window("CentinelaErrorsFrame", 640, 420, L.ERR_TITLE)
        f:SetFrameStrata("DIALOG")
        local hint = K:Text(f.content, 11, K.COLORS.muted)
        hint:SetPoint("TOPLEFT", 4, -2)
        hint:SetText(L.ERR_HINT)
        local area = K:TextArea(f.content)
        area:SetPoint("TOPLEFT", 0, -22); area:SetPoint("BOTTOMRIGHT", -4, 40)
        f.area = area
        local clear = K:Button(f.content, L.ERR_CLEAR, 120, 26, "dark")
        clear:SetPoint("BOTTOMLEFT", 0, 6)
        clear:SetScript("OnClick", function() wipe(List()); E:Fill() end)
        local close = K:Button(f.content, L.CC_CLOSE, 100, 26, "red")
        close:SetPoint("BOTTOMRIGHT", -4, 6)
        close:SetScript("OnClick", function() f:Hide() end)
        self.frame = f
    end
    if self.frame:IsShown() then self.frame:Hide() return end
    self.frame:Show()
    self:Fill()
end
