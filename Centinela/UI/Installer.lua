--[[
    Centinela Suite 6 - Instalador corto (primer inicio y /cen instalar)
      Bienvenida -> Perfil (Don Arequipa recomendado) -> Piezas (qué addons de Centinela se usan) -> Listo
]]
local C = Centinela
local K = C.Kit
local L = C.L
local COL = K.COLORS
local P = C.Profiles

local I = { step = 1, pieces = {} }
C.Installer = I

local STEPS = { "INST_STEP_WELCOME", "INST_STEP_PROFILE", "INST_STEP_PIECES", "INST_STEP_DONE" }
local W, H = 660, 460

-------------------------------------------------------------------------------
-- Pasos
-------------------------------------------------------------------------------
local function Welcome(page)
    local logo = page:CreateTexture(nil, "ARTWORK")
    logo:SetTexture(C.LOGO)
    logo:SetWidth(110); logo:SetHeight(110)
    logo:SetPoint("TOP", 0, -6)
    local t = K:Text(page, 20, COL.gold)
    t:SetPoint("TOP", logo, "BOTTOM", 0, -10)
    t:SetJustifyH("CENTER")
    t:SetText(L.INST_WELCOME_TITLE)
    local body = K:Text(page, 12, COL.text)
    body:SetPoint("TOP", t, "BOTTOM", 0, -12)
    body:SetWidth(W - 120)
    body:SetJustifyH("CENTER")
    body:SetText(L.INST_WELCOME_TEXT)
    local ded = K:Text(page, 11, COL.muted)
    ded:SetPoint("TOP", body, "BOTTOM", 0, -14)
    ded:SetJustifyH("CENTER")
    ded:SetText(C.AUTHOR)
end

local function Choice(parent, title, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(78)
    K:Backdrop(b, { 0.08, 0.07, 0.06, 0.92 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.3 })
    b.accent = b:CreateTexture(nil, "ARTWORK")
    K.Solid(b.accent, COL.bronze, 0.9)
    b.accent:SetPoint("TOPLEFT", 1, -1); b.accent:SetPoint("BOTTOMLEFT", 1, 1); b.accent:SetWidth(3)
    b.radio = b:CreateTexture(nil, "ARTWORK")
    K:Atlas(b.radio, "checkbox-minimal")
    b.radio:SetWidth(22); b.radio:SetHeight(22)
    b.radio:SetPoint("LEFT", 14, 0)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    K:Atlas(b.mark, "checkmark-minimal")
    b.mark:SetAllPoints(b.radio)
    b.title = K:Text(b, 14, COL.gold)
    b.title:SetPoint("TOPLEFT", 48, -12)
    b.title:SetText(title)
    b.text = K:Text(b, 11, COL.muted)
    b.text:SetPoint("TOPLEFT", 48, -32); b.text:SetPoint("RIGHT", -12, 0)
    b.text:SetJustifyV("TOP")
    b.text:SetText(text)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.06); hl:SetAllPoints(b)
    b:SetScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn"); onClick() end)
    function b:SetChosen(on)
        if on then self.mark:Show(); self.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.9 })
        else self.mark:Hide(); self.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.3 }) end
    end
    return b
end

local function Profile(page)
    local t = K:Text(page, 16, COL.gold)
    t:SetPoint("TOPLEFT", 10, -4)
    t:SetText(L.INST_PROFILE_TITLE)
    local intro = K:Text(page, 12, COL.muted)
    intro:SetPoint("TOPLEFT", 10, -28); intro:SetWidth(W - 60)
    intro:SetText(L.INST_PROFILE_TEXT)
    local choices = {}
    local function Refresh()
        for k, b in pairs(choices) do b:SetChosen(I.profileChoice == k) end
    end
    choices.shared = Choice(page, string.format(L.INST_PROFILE_SHARED, C.DEFAULT_PROFILE), L.INST_PROFILE_SHARED_TEXT,
        function() I.profileChoice = "shared"; Refresh() end)
    choices.shared:SetPoint("TOPLEFT", 10, -70); choices.shared:SetPoint("RIGHT", page, "RIGHT", -10, 0)
    choices.char = Choice(page, L.INST_PROFILE_CHAR, string.format(L.INST_PROFILE_CHAR_TEXT, C.CHARKEY),
        function() I.profileChoice = "char"; Refresh() end)
    choices.char:SetPoint("TOPLEFT", choices.shared, "BOTTOMLEFT", 0, -10); choices.char:SetPoint("RIGHT", page, "RIGHT", -10, 0)
    page.Refresh = Refresh
end

local function Pieces(page)
    local t = K:Text(page, 16, COL.gold)
    t:SetPoint("TOPLEFT", 10, -4)
    t:SetText(L.INST_PIECES_TITLE)
    local intro = K:Text(page, 12, COL.muted)
    intro:SetPoint("TOPLEFT", 10, -28); intro:SetWidth(W - 60)
    intro:SetText(L.INST_PIECES_TEXT)
    local y = -70
    page.checks = {}
    for _, e in ipairs(C.CATALOG) do
        if e.key ~= "suite" then
            local row = CreateFrame("Frame", nil, page)
            row:SetHeight(54)
            row:SetPoint("TOPLEFT", 10, y); row:SetPoint("RIGHT", page, "RIGHT", -10, 0)
            K:Backdrop(row, { 0.08, 0.07, 0.06, 0.85 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.2 })
            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetTexture(C.IconPath(e.icon))
            icon:SetWidth(36); icon:SetHeight(36)
            icon:SetPoint("LEFT", 9, 0)
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local c = K:Check(row, e.title,
                function() return I.pieces and I.pieces[e.addon] end,
                function(v) I.pieces = I.pieces or {}; I.pieces[e.addon] = v end)
            c:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 2)
            c:SetWidth(300)
            c.label:SetTextColor(1, 0.82, 0)
            local d = K:Text(row, 11, COL.muted)
            d:SetPoint("TOPLEFT", icon, "TOPRIGHT", 42, -22); d:SetPoint("RIGHT", row, "RIGHT", -10, 0)
            d:SetText(L[e.desc])
            local st = K:Text(row, 11)
            st:SetPoint("TOPRIGHT", -10, -8)
            st:SetJustifyH("RIGHT")
            c.entry, c.state, c.icon = e, st, icon
            page.checks[#page.checks + 1] = c
            y = y - 60
        end
    end
    page.Refresh = function()
        for _, c in ipairs(page.checks) do
            local state = C:AddonState(c.entry.addon)
            if state == "missing" then
                c:SetEnabled(false)
                c.icon:SetDesaturated(true)
                c.state:SetText(L.STATE_missing); c.state:SetTextColor(0.6, 0.6, 0.6)
            else
                c:SetEnabled(true)
                c.icon:SetDesaturated(false)
                c.state:SetText(L["STATE_" .. state]); c.state:SetTextColor(0.62, 0.58, 0.5)
            end
            c:Refresh()
        end
    end
end

local function Done(page)
    local logo = page:CreateTexture(nil, "ARTWORK")
    logo:SetTexture(C.LOGO)
    logo:SetWidth(90); logo:SetHeight(90)
    logo:SetPoint("TOP", 0, -6)
    local t = K:Text(page, 20, COL.gold)
    t:SetPoint("TOP", logo, "BOTTOM", 0, -10)
    t:SetJustifyH("CENTER")
    t:SetText(L.INST_DONE_TITLE)
    local body = K:Text(page, 12, COL.text)
    body:SetPoint("TOP", t, "BOTTOM", 0, -12)
    body:SetWidth(W - 120)
    body:SetJustifyH("CENTER")
    page.body = body
    page.Refresh = function()
        local lines = { string.format(L.INST_DONE_PROFILE, I.profileChoice == "char" and C.CHARKEY or C.DEFAULT_PROFILE) }
        if I:PiecesChanged() then lines[#lines + 1] = L.INST_DONE_RELOAD end
        lines[#lines + 1] = L.INST_DONE_TEXT
        body:SetText(table.concat(lines, "\n\n"))
    end
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
function I:PiecesChanged()
    for addon, want in pairs(self.pieces or {}) do
        local st = C:AddonState(addon)
        if st ~= "missing" then
            local on = (st == "loaded" or st == "enabled")
            if (want and true or false) ~= on then return true end
        end
    end
    return false
end

local function ApplyPieces()
    local changed = false
    for addon, want in pairs(I.pieces or {}) do
        local st = C:AddonState(addon)
        if st ~= "missing" then
            local on = (st == "loaded" or st == "enabled")
            if want and not on then EnableAddOn(addon); changed = true
            elseif not want and on then DisableAddOn(addon); changed = true end
        end
    end
    return changed
end

function I:Build()
    if self.frame then return self.frame end
    local f = K:Window("CentinelaInstallerFrame", W, H, L.INST_TITLE)
    f:SetFrameStrata("DIALOG")
    self.frame = f
    local c = f.content

    -- banda superior con los pasos
    local band = CreateFrame("Frame", nil, c)
    band:SetPoint("TOPLEFT", 0, 0); band:SetPoint("TOPRIGHT", -4, 0)
    band:SetHeight(64)
    K:Backdrop(band, { 0, 0, 0, 1 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.4 })
    local art = band:CreateTexture(nil, "ARTWORK")
    art:SetTexture(C.MEDIA .. "hero")
    art:SetPoint("TOPLEFT", 1, -1); art:SetPoint("BOTTOMRIGHT", -1, 1)
    art:SetTexCoord(0, 1, 0.35, 0.6)
    art:SetAlpha(0.8)
    self.dots = {}
    local n = #STEPS
    local span = (W - 40) / n
    for i, key in ipairs(STEPS) do
        local d = CreateFrame("Frame", nil, band)
        d:SetWidth(span); d:SetHeight(50)
        d:SetPoint("LEFT", (i - 1) * span, 0)
        d.num = K:Text(d, 16, COL.gold, "OUTLINE")
        d.num:SetPoint("TOP", 0, -8)
        d.num:SetJustifyH("CENTER")
        d.num:SetText(tostring(i))
        d.text = K:Text(d, 11, COL.text, "OUTLINE")
        d.text:SetPoint("TOP", d.num, "BOTTOM", 0, -4)
        d.text:SetJustifyH("CENTER")
        d.text:SetText(L[key])
        self.dots[i] = d
    end

    self.pages = {}
    local builders = { Welcome, Profile, Pieces, Done }
    for i, b in ipairs(builders) do
        local p = CreateFrame("Frame", nil, c)
        p:SetPoint("TOPLEFT", 0, -74); p:SetPoint("BOTTOMRIGHT", -4, 44)
        b(p)
        p:Hide()
        self.pages[i] = p
    end

    local foot = K:Divider(c)
    foot:SetPoint("BOTTOMLEFT", 0, 40); foot:SetPoint("BOTTOMRIGHT", -4, 40)
    self.skip = K:Button(c, L.INST_SKIP, 110, 26, "dark")
    self.skip:SetPoint("BOTTOMLEFT", 0, 6)
    self.skip:SetScript("OnClick", function() I:Finish(true) end)
    self.back = K:Button(c, L.INST_BACK, 110, 26, "dark")
    self.back:SetPoint("BOTTOMRIGHT", -130, 6)
    self.back:SetScript("OnClick", function() I:Go(I.step - 1) end)
    self.next = K:Button(c, L.INST_NEXT, 120, 26, "red")
    self.next:SetPoint("BOTTOMRIGHT", -4, 6)
    self.next:SetScript("OnClick", function()
        if I.step < #STEPS then I:Go(I.step + 1) else I:Finish(false) end
    end)
    return f
end

function I:Go(step)
    step = math.max(1, math.min(#STEPS, step))
    -- al salir del paso de perfil se aplica la elección
    if self.step == 2 and step > 2 then
        if self.profileChoice == "char" then P:Set(C.CHARKEY) else P:Set(C.DEFAULT_PROFILE) end
    end
    self.step = step
    for i, p in ipairs(self.pages) do
        if i == step then
            p:Show()
            if p.Refresh then p.Refresh() end
        else
            p:Hide()
        end
        local d = self.dots[i]
        local col = (i == step) and { 1, 1, 1 } or (i < step) and COL.good or COL.muted
        d.num:SetTextColor(col[1], col[2], col[3])
        d.text:SetTextColor(col[1], col[2], col[3])
    end
    if step == 1 then self.back:Disable() else self.back:Enable() end
    self.next:SetText(step == #STEPS and L.INST_FINISH or L.INST_NEXT)
end

function I:Show()
    if InCombatLockdown() then C:Print(L.INST_COMBAT) return end
    -- estado inicial (antes de construir: las casillas lo leen al crearse)
    local cur = P:Current()
    self.profileChoice = (cur == C.CHARKEY) and "char" or "shared"
    self.pieces = {}
    for _, e in ipairs(C.CATALOG) do
        if e.key ~= "suite" then
            local st = C:AddonState(e.addon)
            self.pieces[e.addon] = (st == "loaded" or st == "enabled")
        end
    end
    self:Build()
    self.step = 1
    self.frame:Show()
    self:Go(1)
end

function I:Finish(skipped)
    C.db.global.installed = true
    self.frame:Hide()
    if skipped then
        C:Print(L.INST_SKIPPED)
        return
    end
    if ApplyPieces() then
        C:AskReload(L.INST_RELOAD_ASK)
    else
        C:Print(L.INST_FINISHED)
    end
end
