--[[
    Centinela Suite - Chat estilo Glass (fase 3)
    Viste las ventanas de chat de Blizzard (no las sustituye: pestanas, canales, ventanas de susurro y
    opciones de Blizzard siguen funcionando):
      * sin marcos ni botones: el texto flota sobre el juego y los mensajes se desvanecen pasado un tiempo;
        al pasar el raton aparece un fondo degradado, las pestanas y el historial completo.
      * caja de escritura plana arriba o abajo, flechas sin Alt, canales que se recuerdan.
      * canales cortos ([H], [B], [1]...), hora delante de cada mensaje, nombres con el color de la clase,
        enlaces web que se pueden copiar, boton de bajar al ultimo mensaje y ventana para copiar el chat.
    Apagarlo pide recargar la interfaz (Blizzard no tiene forma de deshacer el aspecto en caliente).
]]
local C = Centinela_UI.Piezas
local CreateFrame = C.API.CreateFrame
local L = C.L

local CH = { frames = {}, history = {}, ready = false }
C.Chat = CH

local WHITE = C.WHITE
local function db() return C.db.chat end

-- Fuente de un marco de mensajes o caja de texto (su SetFont no devuelve nada, no vale Media:SetFont)
local function FrameFont(f, face, size, outline, shadow)
    f:SetFont(C.Media:Fetch("font", face) or C.FONT, math.max(6, (size or 13) * (db().textScale or 1)), outline or "")
    if f.SetShadowOffset then
        if shadow then f:SetShadowColor(0, 0, 0, 0.9); f:SetShadowOffset(1, -1) else f:SetShadowOffset(0, 0) end
    end
end

local TEXTURES = { "Background", "TopLeftTexture", "BottomLeftTexture", "TopRightTexture", "BottomRightTexture",
                   "LeftTexture", "RightTexture", "BottomTexture", "TopTexture", "ResizeButton",
                   "ButtonFrameBackground", "ButtonFrameTopLeftTexture", "ButtonFrameBottomLeftTexture",
                   "ButtonFrameTopRightTexture", "ButtonFrameBottomRightTexture", "ButtonFrameLeftTexture",
                   "ButtonFrameRightTexture", "ButtonFrameBottomTexture", "ButtonFrameTopTexture" }
local TAB_TEXTURES = { "Left", "Middle", "Right", "SelectedLeft", "SelectedMiddle", "SelectedRight",
                       "HighlightLeft", "HighlightMiddle", "HighlightRight" }
local EDIT_TEXTURES = { "Left", "Mid", "Right", "FocusLeft", "FocusMid", "FocusRight" }
-- Formatos de Blizzard que se acortan: CHAT_<tipo>_GET
CH.SHORT_TYPES = { "GUILD", "OFFICER", "PARTY", "PARTY_LEADER", "PARTY_GUIDE", "RAID", "RAID_LEADER", "RAID_WARNING",
                   "BATTLEGROUND", "BATTLEGROUND_LEADER" }
local CLASS_GROUPS = { "SAY", "EMOTE", "YELL", "GUILD", "OFFICER", "GUILD_ACHIEVEMENT", "ACHIEVEMENT", "WHISPER", "PARTY",
                       "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "BATTLEGROUND", "BATTLEGROUND_LEADER" }
local STICKY = { "SAY", "WHISPER", "OFFICER", "RAID", "PARTY", "GUILD", "CHANNEL", "BATTLEGROUND" }

-------------------------------------------------------------------------------
-- Formato de los mensajes
-------------------------------------------------------------------------------
local URL_PATTERNS = {
    "(%a[%w+%.%-]*://[^%s|\"<>]+)",
    "(www%.[%w_%-]+%.[^%s|\"<>]+)",
    "([%w_%-]+%.[%w_%-]+%.%a%a%a?/[^%s|\"<>]*)",
    "(%d+%.%d+%.%d+%.%d+:%d+)",
}

local function UrlLink(url)
    local c = db().urlColor
    return string.format("|cff%02x%02x%02x|Hcenurl:%s|h[%s]|h|r", c[1] * 255, c[2] * 255, c[3] * 255, url, url)
end

-- Convierte direcciones en enlaces, sin tocar los enlaces que ya hay en el mensaje
function CH.Linkify(text)
    local out, pos = {}, 1
    while true do
        local s, e = text:find("|H.-|h.-|h", pos)
        local plain = text:sub(pos, s and (s - 1) or -1)
        local done = {}
        for _, pat in ipairs(URL_PATTERNS) do
            plain = plain:gsub(pat, function(url)
                if done[url] or url:find("Hcenurl", 1, true) then return url end
                done[url] = true
                return UrlLink(url)
            end)
        end
        out[#out + 1] = plain
        if not s then break end
        out[#out + 1] = text:sub(s, e)
        pos = e + 1
    end
    return table.concat(out)
end

function CH.Format(msg)
    if type(msg) ~= "string" then return msg end
    local d = db()
    if d.shortChannels then
        msg = msg:gsub("|Hchannel:(.-)|h%[(%d+)%..-%]|h", "|Hchannel:%1|h[%2]|h")
    end
    if d.urls and (msg:find("://", 1, true) or msg:find("www.", 1, true) or msg:find("%.%a%a%a?/") or msg:find("%d+%.%d+%.%d+%.%d+:")) then
        msg = CH.Linkify(msg)
    end
    if d.timestamps then
        local c = d.timeColor
        msg = string.format("|cff%02x%02x%02x%s|r %s", c[1] * 255, c[2] * 255, c[3] * 255, date(d.timeFormat), msg)
    end
    return msg
end

local function Remember(frame, msg)
    local h = CH.history[frame]
    if not h then h = {}; CH.history[frame] = h end
    h[#h + 1] = msg
    local max = db().history
    while #h > max do table.remove(h, 1) end
end

local RESTRICTED = C.API.restricted      -- solo aspecto: ni textos, ni formatos, ni variables de Blizzard
local function HookMessages(frame)
    if RESTRICTED then return end
    if frame.cenAddMessage or frame == _G.COMBATLOG then return end
    frame.cenAddMessage = frame.AddMessage
    frame.AddMessage = function(self, msg, ...)
        if db().enabled then
            msg = CH.Format(msg)
            Remember(self, msg)
        end
        return self.cenAddMessage(self, msg, ...)
    end
end

-------------------------------------------------------------------------------
-- Ventana para copiar (chat entero o un enlace web)
-------------------------------------------------------------------------------
local copy
local function Plain(text)
    text = text:gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return text
end

local function CreateCopy()
    copy = CreateFrame("Frame", "CentinelaChatCopy", UIParent)
    copy:SetFrameStrata("DIALOG")
    copy:SetWidth(560); copy:SetHeight(320)
    copy:SetPoint("CENTER")
    copy:EnableMouse(true); copy:SetMovable(true); copy:RegisterForDrag("LeftButton")
    copy:SetScript("OnDragStart", copy.StartMoving)
    copy:SetScript("OnDragStop", copy.StopMovingOrSizing)
    local b = C.CreateBorder(copy, "BACKGROUND")
    b:SetColors({ 0.03, 0.04, 0.06 }, 0.95, { 0.25, 0.68, 1 }, 1)
    copy.title = copy:CreateFontString(nil, "OVERLAY")
    C.Media:SetFont(copy.title, "Friz Quadrata TT", 13, "OUTLINE")
    copy.title:SetPoint("TOPLEFT", 10, -8)
    local close = CreateFrame("Button", nil, copy, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    local scroll = C.Skin:ScrollFrame("CentinelaChatCopyScroll", copy)
    scroll:SetPoint("TOPLEFT", 10, -28); scroll:SetPoint("BOTTOMRIGHT", -30, 10)
    local eb = CreateFrame("EditBox", "CentinelaChatCopyBox", scroll)
    eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetMaxLetters(0)
    eb:SetFontObject(ChatFontNormal)
    eb:SetWidth(510); eb:SetHeight(280)
    eb:SetScript("OnEscapePressed", function() copy:Hide() end)
    scroll:SetScrollChild(eb)
    copy.box, copy.scroll = eb, scroll
    tinsert(UISpecialFrames, "CentinelaChatCopy")
    copy:Hide()
end

function CH:ShowCopy(title, text, single)
    if not copy then CreateCopy() end
    copy.title:SetText(title)
    copy:SetHeight(single and 70 or 320)
    copy.box:SetText(text)
    copy:Show()
    copy.box:SetFocus()
    copy.box:HighlightText()
    if not single and copy.scroll.GetVerticalScrollRange then
        C:Schedule(0.05, function() copy.scroll:SetVerticalScroll(copy.scroll:GetVerticalScrollRange() or 0) end, CH)
    end
end

function CH:CopyFrame(frame)
    local lines = {}
    if RESTRICTED then
        for i = 1, frame:GetNumMessages() do
            local m = frame:GetMessageInfo(i)
            if not C.API.IsSecret(m) and type(m) == "string" then lines[#lines + 1] = Plain(m) end
        end
    end
    for _, m in ipairs(CH.history[frame] or {}) do lines[#lines + 1] = Plain(m) end
    CH:ShowCopy(L.CHAT_COPY_TITLE, table.concat(lines, "\n"))
end

-------------------------------------------------------------------------------
-- Aspecto de una ventana
-------------------------------------------------------------------------------
local function SmallButton(parent, icon, tip, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(18); b:SetHeight(18)
    b.border = C.CreateBorder(b, "BACKGROUND")
    b.border:SetColors({ 0, 0, 0 }, 0.6, { 0, 0, 0 }, 1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2); b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexture(icon)
    b:SetHighlightTexture(WHITE); b:GetHighlightTexture():SetVertexColor(1, 1, 1, 0.2)
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(tip); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function StyleEditBox(frame)
    local name = frame:GetName()
    local eb = _G[name .. "EditBox"]
    if not eb then return end
    local d = db()
    for _, t in ipairs(EDIT_TEXTURES) do
        local tex = _G[name .. "EditBox" .. t]
        if tex then tex:SetTexture(nil) end
    end
    if not eb.cenBorder then eb.cenBorder = C.CreateBorder(eb, "BACKGROUND") end
    eb.cenBorder:Display(d.editBg)
    eb.cenBorder:SetColors(d.bgColor, math.max(0.6, d.bgAlpha), d.borderColor, 1)
    eb:ClearAllPoints()
    if d.editPosition == "above" then
        eb:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", -4, 26)
        eb:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 4, 26)
    else
        eb:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", -4, -6)
        eb:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 4, -6)
    end
    eb:SetHeight(22)
    if eb.SetAltArrowKeyMode then eb:SetAltArrowKeyMode(not d.noAltArrows) end
    FrameFont(eb, d.font, d.editFontSize, d.outline, d.shadow)
    local header = _G[name .. "EditBoxHeader"]
    if header then C.Media:Style(header, d, d.editFontSize) end
end

local function StyleTab(frame)
    local name = frame:GetName()
    local tab = _G[name .. "Tab"]
    if not tab then return end
    local d = db()
    for _, t in ipairs(TAB_TEXTURES) do
        local tex = _G[name .. "Tab" .. t]
        if tex then tex:SetTexture(nil) end
    end
    local text = _G[name .. "TabText"]
    if text then C.Media:Style(text, d, d.tabFontSize) end
    if not tab.cenAccent then
        tab.cenAccent = tab:CreateTexture(nil, "OVERLAY")
        tab.cenAccent:SetTexture(WHITE); tab.cenAccent:SetHeight(2)
        tab.cenAccent:SetPoint("BOTTOMLEFT", 8, 2); tab.cenAccent:SetPoint("BOTTOMRIGHT", -8, 2)
    end
    local ac = d.accentColor
    tab.cenAccent:SetVertexColor(ac[1], ac[2], ac[3], 1)
    tab.cenAccent:Hide()
end

function CH:StyleFrame(frame)
    if not frame then return end
    local d = db()
    local name = frame:GetName()
    CH.frames[frame] = true
    for _, t in ipairs(TEXTURES) do
        local tex = _G[name .. t]
        if tex and tex.SetTexture then tex:SetTexture(nil) end
    end
    if d.hideButtons then
        local bf = _G[name .. "ButtonFrame"]
        if bf then bf:SetParent(C.hider) end
        for _, n in ipairs({ "UpButton", "DownButton", "BottomButton" }) do
            local b = _G[name .. n]
            if b then b:SetParent(C.hider) end
        end
    end
    if frame.SetClampRectInsets then frame:SetClampRectInsets(0, 0, 0, 0) end
    -- texto
    local _, size = frame:GetFont()
    size = (d.fontSize and d.fontSize > 0) and d.fontSize or size or 13
    FrameFont(frame, d.font, size, d.outline, d.shadow)
    if frame.SetSpacing then frame:SetSpacing(d.lineSpacing) end
    -- desvanecer
    frame:SetFading(d.fade)
    if frame.SetTimeVisible then frame:SetTimeVisible(d.fadeTime) end
    if frame.SetFadeDuration then frame:SetFadeDuration(d.fadeDuration) end
    -- fondo degradado (aparece al pasar el raton)
    if not frame.cenBg then
        frame.cenBg = frame:CreateTexture(nil, "BACKGROUND")
        frame.cenBg:SetTexture(WHITE)
        frame.cenBg:SetPoint("TOPLEFT", -6, 6); frame.cenBg:SetPoint("BOTTOMRIGHT", 6, -6)
        frame.cenBg:SetAlpha(0)
        frame.cenAlpha = 0
    end
    local bg = d.bgColor
    if d.gradient and C.SetGradient then
        frame.cenBg:SetVertexColor(1, 1, 1, 1)
        C.SetGradient(frame.cenBg, "HORIZONTAL", bg[1], bg[2], bg[3], d.bgAlpha, bg[1], bg[2], bg[3], 0)
    else
        frame.cenBg:SetVertexColor(bg[1], bg[2], bg[3], d.bgAlpha)
    end
    -- botones propios: bajar al final y copiar
    if not frame.cenJump then
        frame.cenJump = SmallButton(frame, "Interface\\ChatFrame\\UI-ChatIcon-ScrollEnd-Up", L.CHAT_JUMP, function() frame:ScrollToBottom() end)
        frame.cenJump:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 2, -2)
        frame.cenJump:Hide()
        frame.cenCopy = SmallButton(frame, "Interface\\Buttons\\UI-GuildButton-PublicNote-Up", L.CHAT_COPY, function() CH:CopyFrame(frame) end)
        frame.cenCopy:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 2, 2)
        frame.cenCopy:SetAlpha(0)
    end
    -- rueda: Mayus = arriba del todo / abajo del todo; Ctrl = pagina
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(self, delta)
        if IsShiftKeyDown() then
            if delta > 0 then self:ScrollToTop() else self:ScrollToBottom() end
        elseif IsControlKeyDown() then
            if delta > 0 then self:PageUp() else self:PageDown() end
        else
            for _ = 1, db().scrollLines do if delta > 0 then self:ScrollUp() else self:ScrollDown() end end
        end
    end)
    -- enlaces web
    if not frame.cenLinks and not RESTRICTED then
        frame.cenLinks = true
        local orig = frame:GetScript("OnHyperlinkClick")
        frame:SetScript("OnHyperlinkClick", function(self, link, text, button)
            if type(link) == "string" and link:sub(1, 7) == "cenurl:" then
                CH:ShowCopy(L.CHAT_URL_TITLE, link:sub(8), true)
                return
            end
            if orig then return orig(self, link, text, button) end
            if ChatFrame_OnHyperlinkShow then ChatFrame_OnHyperlinkShow(self, link, text, button)
            else SetItemRef(link, text, button, self) end
        end)
    end
    HookMessages(frame)
    StyleTab(frame)
    StyleEditBox(frame)
end

local function AllFrames()
    local list = {}
    if CHAT_FRAMES then
        for _, n in ipairs(CHAT_FRAMES) do local f = _G[n]; if f and f.GetName and f:GetName() then list[#list + 1] = f end end
    end
    if #list == 0 then
        for i = 1, (type(NUM_CHAT_WINDOWS) == "number" and NUM_CHAT_WINDOWS or 7) do
            local f = _G["ChatFrame" .. i]
            if f and f.GetName and f:GetName() then list[#list + 1] = f end
        end
    end
    return list
end
CH.AllFrames = AllFrames

-------------------------------------------------------------------------------
-- Ajustes globales del chat
-------------------------------------------------------------------------------
local originalFormats = {}
local function ApplyGlobals()
    local d = db()
    if RESTRICTED then
        for _, n in ipairs({ "ChatFrameMenuButton", "ChatFrameChannelButton" }) do
            if _G[n] and d.hideButtons then _G[n]:SetParent(C.hider) end
        end
        return
    end
    for _, t in ipairs(CH.SHORT_TYPES) do
        local key = "CHAT_" .. t .. "_GET"
        if type(originalFormats[key]) ~= "string" and type(_G[key]) == "string" then originalFormats[key] = _G[key] end
        local orig = originalFormats[key]
        if type(orig) == "string" then
            if d.shortChannels then
                _G[key] = orig:gsub("%[.-%]", "[" .. L["CHAT_S_" .. t] .. "]", 1)
            else
                _G[key] = orig
            end
        end
    end
    if d.classColors and ToggleChatColorNamesByClassGroup then
        for _, g in ipairs(CLASS_GROUPS) do pcall(ToggleChatColorNamesByClassGroup, true, g) end
        for i = 1, 10 do pcall(ToggleChatColorNamesByClassGroup, true, "CHANNEL" .. i) end
    end
    if d.sticky and ChatTypeInfo then
        for _, t in ipairs(STICKY) do if ChatTypeInfo[t] then ChatTypeInfo[t].sticky = 1 end end
    end
    if d.tabs == "hover" then
        CHAT_FRAME_TAB_SELECTED_NOMOUSE_ALPHA = 0
        CHAT_FRAME_TAB_NORMAL_NOMOUSE_ALPHA = 0
    else
        CHAT_FRAME_TAB_SELECTED_NOMOUSE_ALPHA = 1
        CHAT_FRAME_TAB_NORMAL_NOMOUSE_ALPHA = 0.6
    end
    CHAT_FRAME_TAB_SELECTED_MOUSEOVER_ALPHA = 1
    CHAT_FRAME_TAB_NORMAL_MOUSEOVER_ALPHA = 0.85
    DEFAULT_CHATFRAME_ALPHA = 0
    if d.hideButtons then
        for _, n in ipairs({ "ChatFrameMenuButton", "FriendsMicroButton", "ChatFrameChannelButton" }) do
            if _G[n] then _G[n]:SetParent(C.hider) end
        end
    end
end

-------------------------------------------------------------------------------
-- Raton encima: fondo, pestanas, historial completo y botones
-------------------------------------------------------------------------------
local function ActiveEditFrame()
    local eb = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    return eb and eb:IsShown() and eb.chatFrame
end

local acc = 0
local function OnUpdate(_, el)
    acc = acc + el
    if acc < 0.05 then return end
    local step = acc * 5
    acc = 0
    local d = db()
    local typing = ActiveEditFrame()
    local selected = GENERAL_CHAT_DOCK and FCFDock_GetSelectedWindow and FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK)
    for frame in pairs(CH.frames) do
        local fname = frame:GetName()
        if fname and frame:IsVisible() then
            local tab = _G[fname .. "Tab"]
            local over = C.API.MouseIsOver(frame, 10, -10, -10, 10) or (tab and tab:IsVisible() and C.API.MouseIsOver(tab))
                or typing == frame or C.unlocked
            if d.hoverHistory then
                local fading = d.fade and not over
                if frame.cenFading ~= fading then frame.cenFading = fading; frame:SetFading(fading) end
            end
            local target = (over and d.hoverBg) and 1 or 0
            local a = frame.cenAlpha or 0
            if a ~= target then
                a = a < target and math.min(target, a + step) or math.max(target, a - step)
                frame.cenAlpha = a
                frame.cenBg:SetAlpha(a)
            end
            if frame.cenCopy then frame.cenCopy:SetAlpha((d.copyButton and over) and 1 or 0); frame.cenCopy:EnableMouse(d.copyButton and over) end
            if frame.cenJump then
                if d.jumpButton and not frame:AtBottom() then frame.cenJump:Show() else frame.cenJump:Hide() end
            end
            if tab and tab.cenAccent then
                if d.tabAccent and (selected == frame or (not selected and frame == DEFAULT_CHAT_FRAME)) and (over or d.tabs ~= "hover") then
                    tab.cenAccent:Show()
                else
                    tab.cenAccent:Hide()
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- API
-------------------------------------------------------------------------------
function CH:ApplySettings()
    if not db().enabled then return end
    if not CH.ready then CH:Setup() return end
    ApplyGlobals()
    for _, f in ipairs(AllFrames()) do CH:StyleFrame(f) end
end

function CH:SetEnabled(on)
    db().enabled = on
    if on then
        CH:ApplySettings()
        local E = type(ElvUI) == "table" and ElvUI[1]
        if E and E.private and E.private.chat and E.private.chat.enable then C:Print(L.CHAT_ELVUI_TIP) end
    else
        C:AskReload()
    end
end

function CH:Setup()
    if CH.ready then return end
    CH.ready = true
    local driver = CreateFrame("Frame", "CentinelaChatDriver", UIParent)
    driver:SetScript("OnUpdate", OnUpdate)
    -- ventanas nuevas (susurros en pestana, ventanas creadas por el usuario)
    if FCF_OpenTemporaryWindow then hooksecurefunc("FCF_OpenTemporaryWindow", function() if db().enabled then CH:ApplySettings() end end) end
    if FCF_OpenNewWindow then hooksecurefunc("FCF_OpenNewWindow", function() if db().enabled then CH:ApplySettings() end end) end
    -- Blizzard cambia la fuente al elegir el tamano en la pestana: se vuelve a poner la nuestra
    if FCF_SetChatWindowFontSize then
        hooksecurefunc("FCF_SetChatWindowFontSize", function(_, frame)
            frame = frame or (FCF_GetCurrentChatFrame and FCF_GetCurrentChatFrame())
            if db().enabled and frame and CH.frames[frame] then
                local d = db()
                local _, size = frame:GetFont()
                if d.fontSize and d.fontSize > 0 then size = d.fontSize end
                FrameFont(frame, d.font, size or 13, d.outline, d.shadow)
            end
        end)
    end
    C.Media:OnChanged(function() if db().enabled then CH:ApplySettings() end end)
    CH:ApplySettings()
end

function CH:Init()
    if db().enabled then CH:Setup() end
    C:RegisterEvent("PLAYER_ENTERING_WORLD", function() if db().enabled then C:Schedule(0.5, function() CH:ApplySettings() end, CH) end end)
end
