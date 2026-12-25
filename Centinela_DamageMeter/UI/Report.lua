--[[
    Centinela Damage Meter - ventana de informe al chat: canal (banda, grupo, hermandad, oficiales, decir,
    susurro, canal numerado o solo para ti), nombre o número y cuántas líneas (top N).
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local R = {}

local CHANNELS = {
    { value = "RAID", text = "Raid" }, { value = "PARTY", text = "Party" }, { value = "GUILD", text = "Guild" },
    { value = "OFFICER", text = "Officer" }, { value = "SAY", text = "Say" }, { value = "WHISPER", text = "Whisper" },
    { value = "CHANNEL", text = "Channel" }, { value = "SELF", text = "Only me" },
}
local function Channels()
    local out = {}
    for i, c in ipairs(CHANNELS) do out[i] = { value = c.value, text = L[c.text] } end
    return out
end

local function Build()
    if R.frame then return end
    local th = M:Theme()
    local f = CreateFrame("Frame", "CentinelaMeterReport", UIParent)
    R.frame = f
    f:SetWidth(280); f:SetHeight(250)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    M:Backdrop(f, 0.96, th.accent)
    tinsert(UISpecialFrames, "CentinelaMeterReport")
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    local title = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(title, 13)
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
    title:SetText(L["Report"])
    R.what = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(R.what, 11)
    R.what:SetPoint("TOPLEFT", 12, -28)
    R.what:SetWidth(250); R.what:SetJustifyH("LEFT")
    R.what:SetTextColor(0.75, 0.75, 0.75)

    local W = M.Widgets
    local dd = W.Dropdown(f, L["Channel"], Channels, function() return M.db.reportChannel end,
        function(v) M.db.reportChannel = v; R:UpdateTarget() end)
    dd:SetPoint("TOPLEFT", 18, -50)
    local lab = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(lab, 12)
    lab:SetPoint("TOPLEFT", 18, -100)
    lab:SetTextColor(th.text[1], th.text[2], th.text[3])
    R.targetLabel = lab
    local eb = CreateFrame("EditBox", "CentinelaMeterReportTarget", f)
    eb:SetHeight(20); eb:SetWidth(240)
    eb:SetPoint("TOPLEFT", 18, -116)
    eb:SetAutoFocus(false)
    eb:SetFontObject(ChatFontNormal)
    eb:SetTextInsets(6, 6, 0, 0)
    M:Backdrop(eb, 1)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus(); R:Send() end)
    R.target = eb
    local sl = W.Slider(f, L["Lines"], 1, 25, 1, function() return M.db.reportLines end, function(v) M.db.reportLines = v end)
    sl:SetPoint("TOPLEFT", 18, -146)
    local send = M:TextButton(f, L["Send"], 120, 22, function() R:Send() end)
    send:SetPoint("BOTTOM", 0, 14)
    f:Hide()
end

function R:UpdateTarget()
    local ch = M.db.reportChannel
    if ch == "WHISPER" then
        R.targetLabel:SetText(L["Player name (empty = your target)"])
        R.target:Show(); R.targetLabel:Show()
    elseif ch == "CHANNEL" then
        R.targetLabel:SetText(L["Channel number"])
        R.target:Show(); R.targetLabel:Show()
    else
        R.target:Hide(); R.targetLabel:Hide()
    end
end

function R:Send()
    if not R.view then return end
    if M:Report(R.view, M.db.reportChannel, M.db.reportLines, R.target:GetText()) then R.frame:Hide() end
end

function M:OpenReport(view)
    Build()
    R.view = { mode = view.mode, segment = view.segment, drill = view.drill }
    R.what:SetText(M.Strip(M:ViewTitle(R.view)) .. " - " .. M:SegmentLabel(R.view.segment))
    R:UpdateTarget()
    R.frame:Show()
end
