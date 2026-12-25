--[[
    Centinela Boss Mods - avisos en pantalla
    * Texto central: lineas que suben y se desvanecen (avisos normales).
    * Aviso especial: grande, con rebote, destello rojo en los bordes de la pantalla y sonido.
    * Cuenta atras: numero enorme en el centro (pull, y la que pida cualquier modulo) con voz.
    API: Show(texto, icono, color, sonido), ShowSpecial(texto, icono, sonido), Countdown(seg, desde), StopCount(),
         ShowCount(n), Test().
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local W = {}
BM.Warnings = W
if C.Warnings == nil then C.Warnings = W end

local function db() return BM.db.warn end

local frame, special, count, flash
local lines = {}

local function IconText(icon, size)
    if not icon or not db().icons then return "" end
    return "|T" .. icon .. ":" .. size .. ":" .. size .. ":0:0:64:64:5:59:5:59|t "
end

-------------------------------------------------------------------------------
-- Avisos normales
-------------------------------------------------------------------------------
function W:Show(text, icon, color, sound)
    if not frame or not BM.db.enabled or not db().enabled then return end
    local d = db()
    local fs = table.remove(lines, 1)
    lines[#lines + 1] = fs
    for i, l in ipairs(lines) do
        l:ClearAllPoints()
        l:SetPoint("TOP", frame, "TOP", 0, -(#lines - i) * (d.size + 6))
    end
    BM:SetFont(fs, d.size, "THICKOUTLINE")
    local c = color or { 1, 1, 1 }
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetText(IconText(icon, d.size) .. text .. (icon and d.icons and (" " .. IconText(icon, d.size)) or ""))
    fs.at = GetTime()
    fs:SetAlpha(1); fs:Show()
    frame:Show()
    if sound and sound ~= "none" then BM:PlaySound(sound) end
end

-------------------------------------------------------------------------------
-- Aviso especial
-------------------------------------------------------------------------------
function W:ShowSpecial(text, icon, sound)
    if not special or not BM.db.enabled or not db().enabled then return end
    local d = db()
    BM:SetFont(special.text, d.specialSize, "THICKOUTLINE")
    special.text:SetText(IconText(icon, d.specialSize) .. text)
    special.at = GetTime()
    special:SetAlpha(1)
    special:Show()
    if d.flash then flash.at = GetTime(); flash:Show() end
    BM:PlaySound(sound or "raidwarning")
end

-------------------------------------------------------------------------------
-- Cuenta atras
-------------------------------------------------------------------------------
local countTasks = {}
function W:ShowCount(n)
    if not count or not db().countdown then return end
    BM:SetFont(count.text, db().countSize, "THICKOUTLINE")
    count.text:SetText(tostring(n))
    count.at = GetTime()
    count:SetAlpha(1); count:Show()
    if BM.Voice then BM.Voice:PlayCount(n) end
end
function W:StopCount()
    for _, t in ipairs(countTasks) do BM:Unschedule(t) end
    wipe(countTasks)
    if count then count:Hide() end
end
-- Numero en pantalla (y voz) en los ultimos "from" segundos de "sec"
function W:Countdown(sec, from)
    W:StopCount()
    from = from or 5
    for i = from, 1, -1 do
        if sec > i then countTasks[#countTasks + 1] = BM:Schedule(sec - i, function() W:ShowCount(i) end, W) end
    end
end

-------------------------------------------------------------------------------
-- Animacion
-------------------------------------------------------------------------------
local function OnUpdate()
    local d = db()
    local now = GetTime()
    local any = false
    for _, fs in ipairs(lines) do
        if fs.at then
            local age = now - fs.at
            if age > d.duration then fs:Hide(); fs.at = nil
            else
                any = true
                fs:SetAlpha(age > d.duration - 1 and (d.duration - age) or 1)
            end
        end
    end
    if special:IsShown() then
        any = true
        local age = now - special.at
        local hold = d.specialHold
        if age > hold + 1 then special:Hide()
        else
            special:SetAlpha(age > hold and (hold + 1 - age) or 1)
            local s = 1
            if d.bounce and age < 0.3 then s = 1 + 0.35 * (1 - age / 0.3) end
            special:SetScale(s)
        end
    end
    if flash:IsShown() then
        any = true
        local age = now - flash.at
        if age > 0.9 then flash:Hide() else flash:SetAlpha(0.8 * math.abs(math.sin(age * 7)) * (1 - age / 0.9)) end
    end
    if count:IsShown() then
        any = true
        local age = now - count.at
        if age > 0.95 then count:Hide()
        else count:SetAlpha(1 - age); count:SetScale(1 + age * 0.4) end
    end
    if not any then frame:Hide() end
end

function W:Test()
    W:Show(string.format(L.WARN_soon or "%s", C.SpellName(69076)), C.SpellIcon(69076), { 0.4, 0.8, 1 })
    W:Show(string.format(L.WARN_target or "%s", C.SpellName(69065), UnitName("player")), C.SpellIcon(69065), { 1, 0.4, 0.4 })
    W:ShowSpecial(string.format(L.SPEC_run or "%s", C.SpellName(69076)), C.SpellIcon(69076))
    W:Countdown(4, 3)
end

function W:ApplySettings()
    if not frame then return end
    local max = math.max(1, math.floor(db().maxLines or 4))
    -- el numero de lineas puede cambiar en las opciones: se crean o se quitan las que hagan falta
    for _ = #lines + 1, max do
        local fs = frame:CreateFontString(nil, "OVERLAY")
        fs:SetFont(BM:Font(), 20, "THICKOUTLINE")
        fs:SetWidth(700)
        fs:Hide()
        table.insert(lines, 1, fs)
    end
    while #lines > max do
        local fs = table.remove(lines, 1)
        fs:Hide(); fs.at = nil
    end
    frame:SetWidth(700); frame:SetHeight(db().size * max + 20)
end

function W:Init()
    local holder = BM:Holder("bossmods")
    frame = CreateFrame("Frame", "CentinelaBMWarnings", holder)
    frame:SetWidth(700); frame:SetHeight(120)
    frame:SetFrameStrata("HIGH")
    for i = 1, db().maxLines do
        local fs = frame:CreateFontString(nil, "OVERLAY")
        fs:SetFont(BM:Font(), 20, "THICKOUTLINE")
        fs:SetWidth(700)
        fs:Hide()
        lines[i] = fs
    end
    BM:Movable(frame, L.ANCHOR_WARNINGS, "warnings", { "TOP", "TOP", 0, -180 })
    frame:SetScript("OnUpdate", OnUpdate)

    special = CreateFrame("Frame", "CentinelaBMSpecial", frame)
    special:SetWidth(800); special:SetHeight(60)
    special:SetFrameStrata("HIGH")
    special.text = special:CreateFontString(nil, "OVERLAY")
    special.text:SetFont(BM:Font(), 34, "THICKOUTLINE")
    special.text:SetPoint("CENTER")
    special.text:SetTextColor(1, 0.25, 0.2)
    special:Hide()
    BM:Movable(special, L.ANCHOR_SPECIAL or "Especial", "special", { "CENTER", "CENTER", 0, 120 })

    count = CreateFrame("Frame", "CentinelaBMCount", frame)
    count:SetWidth(200); count:SetHeight(120)
    count:SetFrameStrata("HIGH")
    count:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    count.text = count:CreateFontString(nil, "OVERLAY")
    count.text:SetFont(BM:Font(), 64, "THICKOUTLINE")
    count.text:SetPoint("CENTER")
    count.text:SetTextColor(BM.COLORS.bronze[1], BM.COLORS.bronze[2], BM.COLORS.bronze[3])
    count:Hide()

    -- destello de pantalla: cuatro bordes rojos
    flash = CreateFrame("Frame", nil, frame)
    flash:SetAllPoints(UIParent)
    flash:SetFrameStrata("BACKGROUND")
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = flash:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(BM.MEDIA .. "edge_glow")
        t:SetBlendMode("ADD")
        t:SetVertexColor(1, 0.1, 0.05)
        if side == "TOP" then t:SetPoint("TOPLEFT"); t:SetPoint("TOPRIGHT"); t:SetHeight(110); t:SetTexCoord(0, 1, 1, 0)
        elseif side == "BOTTOM" then t:SetPoint("BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT"); t:SetHeight(110)
        elseif side == "LEFT" then t:SetPoint("TOPLEFT"); t:SetPoint("BOTTOMLEFT"); t:SetWidth(110); t:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0)
        else t:SetPoint("TOPRIGHT"); t:SetPoint("BOTTOMRIGHT"); t:SetWidth(110); t:SetTexCoord(0, 0, 1, 0, 0, 1, 1, 1) end
    end
    flash:Hide()

    -- los hijos se ven aunque el marco de lineas este oculto: special/count/flash cuelgan de frame, asi que
    -- frame se muestra con cualquier aviso
    local function Wake() frame:Show() end
    hooksecurefunc(special, "Show", Wake)
    hooksecurefunc(count, "Show", Wake)
    hooksecurefunc(flash, "Show", Wake)
    frame:Hide()
    BM:OnApply(function() W:ApplySettings() end)
end
