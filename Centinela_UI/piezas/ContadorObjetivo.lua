--[[
    Centinela UI - Contador de objetivo (de la 2.17; se perdió al rehacer la interfaz en la 6.0)
    Cuántos de tu grupo o banda tienen seleccionado a tu objetivo, a tu foco o a cada jefe. Con el ratón encima del
    número salen los nombres con su color de clase; opcionalmente, la lista fija debajo.
    Los datos los da C.Objetivos (una sola pasada por la banda para todos). Solo en grupo.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local C = Centinela
local P = Centinela_UI and Centinela_UI.Piezas
if not P or not C or not C.Objetivos then return end
local T = C.Objetivos

local M = { badges = {} }
P.ContadorObjetivo = M
local function db() return P.db.contador end

-- marco (su barra de vida es <marco>HealthBar), unidad, interruptor
local FRAMES = { { "TargetFrame", "target", "target" }, { "FocusFrame", "focus", "focus" } }
for i = 1, 4 do FRAMES[#FRAMES + 1] = { "Boss" .. i .. "TargetFrame", "boss" .. i, "boss" } end

local function Badge(spec)
    local name = spec[1]
    local parent, bar = _G[name], _G[name .. "HealthBar"]
    if not parent or not bar then return nil end
    local b = CreateFrame("Frame", nil, parent)
    b:SetFrameLevel(parent:GetFrameLevel() + 8)
    b:SetHeight(18)
    b:SetPoint("RIGHT", bar, "LEFT", -5, 0)
    b.border = P.CreateBorder(b, "BACKGROUND", 0)
    b.border:SetColors({ 0.06, 0.05, 0.04 }, 0.85, { 0.78, 0.64, 0.35 }, 0.9)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetTexture("Interface\\Icons\\Ability_Hunter_SniperShot")
    b.icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    b.icon:SetWidth(14); b.icon:SetHeight(14); b.icon:SetPoint("LEFT", 2, 0)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(P.FONT, 12, "OUTLINE")
    b.text:SetPoint("LEFT", b.icon, "RIGHT", 3, 0)
    b.names = b:CreateFontString(nil, "OVERLAY")
    b.names:SetFont(P.FONT, 10, "OUTLINE")
    b.names:SetJustifyH("RIGHT")
    b.names:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -2)
    b:EnableMouse(true)
    b:SetScript("OnEnter", function(self) T:Tooltip(self, UnitGUID(spec[2]), UnitName(spec[2])) end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    M.badges[name] = b
    return b
end

local parts = {}
local function Update()
    local d = db()
    local on = P.db.enabled ~= false and d.enabled and C.IsInGroup()
    for _, spec in ipairs(FRAMES) do
        local unit = spec[2]
        local list = on and d[spec[3]] and UnitExists(unit) and T:List(UnitGUID(unit))
        local n = list and #list or 0
        local b = M.badges[spec[1]] or (n > 0 and Badge(spec))
        if b and n == 0 then
            b:Hide()
        elseif b then
            b.text:SetText(T.Text(n))
            b:SetWidth(23 + b.text:GetStringWidth())
            if d.names then
                wipe(parts)
                for i = 1, math.min(n, d.maxNames) do parts[i] = T.ColoredName(list[i]) end
                if n > d.maxNames then parts[#parts + 1] = "+" .. (n - d.maxNames) end
                b.names:SetText(table.concat(parts, "\n"))
                b.names:Show()
            else
                b.names:Hide()
            end
            b:Show()
        end
    end
end

function M:Apply()
    if db().enabled and P.db.enabled ~= false then
        if not M.ticker then M.ticker = C:Ticker(0.25, Update) end
    elseif M.ticker then
        M.ticker:Cancel(); M.ticker = nil
    end
    Update()
end
function M:Init() M:Apply() end
