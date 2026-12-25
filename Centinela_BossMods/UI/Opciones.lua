--[[
    Centinela Boss Mods 6 - paginas del centro de control de la Suite (C:RegisterAddon -> pages(O))
      General · Barras (y panel de jefe) · Avisos · Voces · Circulos · Ventana de banda · Pull y descanso ·
      Registro de fallos · Jefes -> expansion -> instancia -> jefe (fichas Habilidades / Estadisticas)
    Las rutas "bossmods.<...>" van sobre BM.DEFAULTS (Core\DB.lua). La Suite solo declara las paginas: los marcos
    se crean al abrir cada una. La vista de un jefe se construye al pulsarlo (y el modulo, si hace falta, tambien).
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L
local K = C.Kit

local Opt = {}
BM.Options = Opt

local P = "bossmods."
local CONTENT_W = 620
local COL = (K and K.COLORS) or { gold = { 1, 0.82, 0 }, muted = { 0.62, 0.58, 0.5 }, text = { 0.95, 0.9, 0.8 },
                                  good = { 0.35, 0.85, 0.35 }, bad = { 0.9, 0.3, 0.25 }, bronze = { 0.78, 0.64, 0.35 } }

-- Lista de opciones {value, texto} con los textos de L[prefijo .. valor]
local function Choices(prefix, values)
    local out = {}
    for i, v in ipairs(values) do out[i] = { value = v, text = L[prefix .. tostring(v)] } end
    return out
end

local function Safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
end

local function EditMode()
    if C.EditMode and C.EditMode.Toggle then C.EditMode:Toggle(true) end
end

-------------------------------------------------------------------------------
-- Ayudas de maquetacion (dentro de O:Custom)
-------------------------------------------------------------------------------
local function Label(parent, text, size, color, width)
    local fs = K:Text(parent, size or 12, color)
    if width then fs:SetWidth(width) end
    fs:SetJustifyV("TOP")
    fs:SetText(text or "")
    return fs
end

-- Nuevo alto de un contenido libre (O:Custom) que crece o mengua despues de montado: se corrige el alto de su
-- pagina y del desplazable del centro. El contenido tiene que ser lo ULTIMO de su pagina (nada debajo).
local function ResizeCustom(holder, h)
    local old = holder.cenH or holder:GetHeight() or h
    holder.cenH = h
    holder:SetHeight(h)
    local delta = h - old
    local pageFrame = holder:GetParent()
    local Ctl = C.Control
    if delta == 0 or not (pageFrame and Ctl) then return end
    for _, p in pairs(Ctl.pages or {}) do
        if p.frame == pageFrame then
            p.height = math.max(20, (p.height or 0) + delta)
            pageFrame:SetHeight(p.height)
            if Ctl.current == p and Ctl.scroll then Ctl.scroll:SetChildHeight(p.height) end
            break
        end
    end
end

-------------------------------------------------------------------------------
-- Valores
-------------------------------------------------------------------------------
local SOUND_KEYS = {}
for _, s in ipairs(BM.SOUNDS or {}) do SOUND_KEYS[#SOUND_KEYS + 1] = s.key end
local CHANNELS = { "Master", "SFX", "Dialog", "Ambience", "Music" }

local function SoundSelect(O, page, text, key)
    O:Select(page, text, P .. "bossSounds." .. key, Choices("OPC_SND_", SOUND_KEYS))
end

-------------------------------------------------------------------------------
-- General
-------------------------------------------------------------------------------
local function RoleNow(parent)
    local fs = Label(parent, "", 11, COL.muted, CONTENT_W)
    fs:SetPoint("TOPLEFT", 0, -2)
    parent.Refresh = function()
        local r = BM.DetectRole and BM:DetectRole()
        fs:SetText(string.format(L.OPC_ROLE_NOW, r and L["OPC_ROLE_" .. r] or L.OPC_ROLE_UNKNOWN))
    end
    parent.Refresh()
    return 18
end

local function SayTemplate(parent)
    local t = Label(parent, L.OPT_SAY_TEMPLATE, 12)
    t:SetPoint("TOPLEFT", 0, 0)
    local e = K:EditBox(parent, 360, 24)
    e:SetPoint("TOPLEFT", 0, -18)
    K:Tooltip(e, L.OPT_SAY_TEMPLATE, L.OPT_SAY_TEMPLATE_TIP)
    local function Save(self)
        BM.db.sayTemplate = strtrim(self:GetText() or "")
        self:ClearFocus()
    end
    e:SetScript("OnEnterPressed", Save)
    e:SetScript("OnEscapePressed", function(self) self:SetText(BM.db.sayTemplate or ""); self:ClearFocus() end)
    parent.Refresh = function() if not e:HasFocus() then e:SetText(BM.db.sayTemplate or "") end end
    parent.Refresh()
    return 46
end

local function PageGeneral(O)
    local pg = "general"
    O:Page{ key = pg, title = L.OPC_PAGE_GENERAL, icon = BM.ICON }
    O:Section(pg, L.OPC_SEC_MAIN)
    O:Toggle(pg, L.OPC_ENABLED, P .. "enabled", L.OPC_ENABLED_TIP)
    O:Toggle(pg, L.OPC_COMBAT_MSG, P .. "combatMessages")
    O:Toggle(pg, L.OPT_SOUND, P .. "sound")
    O:Select(pg, L.OPC_SOUND_CHANNEL, P .. "soundChannel", Choices("OPC_CH_", CHANNELS))

    O:Section(pg, L.OPC_SEC_ROLE)
    O:Text(pg, L.OPC_ROLE_HELP)
    O:Toggle(pg, L.OPC_ROLE_FILTER, P .. "role.filter")
    O:Select(pg, L.OPC_ROLE_MINE, P .. "role.mine", Choices("OPC_ROLE_", { "auto", "tank", "healer", "dps" }))
    O:Custom(pg, RoleNow)

    O:Section(pg, L.OPC_SEC_SAY)
    O:Toggle(pg, L.OPT_SAY_GLOBAL, P .. "sayYells")
    O:Custom(pg, SayTemplate)

    O:Section(pg, L.OPC_SEC_SOUNDS)
    SoundSelect(O, pg, L.SOUNDS_OPT_kill, "kill")
    SoundSelect(O, pg, L.SOUNDS_OPT_wipe, "wipe")
    SoundSelect(O, pg, L.SOUNDS_OPT_pull, "pull")
    SoundSelect(O, pg, L.SOUNDS_OPT_breakOver, "breakOver")
    SoundSelect(O, pg, L.OPC_SOUND_pre, "pre")
    SoundSelect(O, pg, L.OPC_SOUND_record, "record")

    O:Section(pg, L.OPC_SEC_OTHER)
    O:Select(pg, L.OPT_CLASSICRAID, P .. "classicRaids", Choices("OPC_CLASSIC_", { "auto", "classic", "current" }))
    O:Toggle(pg, L.OPC_RP, P .. "rpTimers")

    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.OPC_TEST_ALL, function() BM:TestAll() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)
    O:Button(pg, L.OPC_STOP_ALL, function() BM:StopAll() end)
end

-------------------------------------------------------------------------------
-- Barras y panel de jefe
-------------------------------------------------------------------------------
local function PageBars(O)
    local pg, B = "barras", P .. "bars."
    O:Page{ key = pg, title = L.OPC_PAGE_BARS, icon = "INV_Misc_PocketWatch_01" }
    O:Section(pg, L.OPC_SEC_STYLE)
    O:Select(pg, L.OPC_BAR_STYLE, B .. "style", Choices("OPC_STYLE_", { "vivo", "normal", "bun" }))
    O:Slider(pg, L.OPC_BAR_WIDTH, B .. "width", 100, 500, 5)
    O:Slider(pg, L.OPT_BAR_HEIGHT, B .. "height", 10, 40, 1)
    O:Slider(pg, L.OPC_BAR_VIVOHEIGHT, B .. "vivoHeight", 16, 44, 1)
    O:Slider(pg, L.OPC_BAR_BUNHEIGHT, B .. "bunHeight", 16, 40, 1)
    O:Slider(pg, L.OPC_BAR_SCALE, B .. "scale", 0.5, 2, 0.05)
    O:Slider(pg, L.OPC_BAR_FONT, B .. "fontSize", 8, 20, 1)
    O:Slider(pg, L.OPC_BAR_SPACING, B .. "spacing", 0, 12, 1)
    O:Slider(pg, L.OPT_BAR_MAX, B .. "maxBars", 1, 30, 1)
    O:Slider(pg, L.OPC_BAR_BGALPHA, B .. "bgAlpha", 0, 1, 0.05)
    O:Toggle(pg, L.OPC_BAR_ANIMATE, B .. "animate")
    O:Toggle(pg, L.OPC_BAR_NOW, B .. "now")
    O:Toggle(pg, L.OPT_BAR_ICON, B .. "icon")
    O:Toggle(pg, L.OPT_BAR_SPARK, B .. "spark")
    O:Toggle(pg, L.OPC_BAR_SHOWTIME, B .. "showTime")
    O:Toggle(pg, L.OPT_BAR_FILL, B .. "fill")
    O:Toggle(pg, L.OPT_BAR_FLASH, B .. "flashEnd")
    O:Toggle(pg, L.OPC_BAR_BORDER, B .. "border")
    O:Toggle(pg, L.OPT_TYPE_COLORS, B .. "typeColors", L.OPT_TYPE_COLORS_TIP)
    O:Toggle(pg, L.OPC_BAR_GROWUP, B .. "growUp")
    O:Toggle(pg, L.OPT_BAR_CLICK, B .. "clickable", L.OPT_BAR_CLICK_TIP)

    O:Section(pg, L.OPC_SEC_ENLARGE)
    O:Toggle(pg, L.OPT_BAR_ENLARGE, B .. "enlarge", L.OPT_BAR_ENLARGE_TIP)
    O:Slider(pg, L.OPT_BAR_ENLARGE_TIME, B .. "enlargeTime", 2, 20, 1)
    O:Slider(pg, L.OPT_BAR_BIGSCALE, B .. "bigScale", 1, 2, 0.05)

    local PN = P .. "panel."
    O:Section(pg, L.OPC_SEC_PANEL)
    O:Text(pg, L.OPC_PANEL_HELP)
    O:Toggle(pg, L.OPC_PANEL_ENABLED, PN .. "enabled")
    O:Select(pg, L.OPC_PANEL_SIDE, PN .. "side", Choices("OPC_SIDE_", { "RIGHT", "LEFT", "BELOW" }))
    O:Slider(pg, L.OPC_PANEL_WIDTH, PN .. "width", 150, 400, 5)
    O:Slider(pg, L.OPC_PANEL_FONT, PN .. "fontSize", 8, 18, 1)
    O:Slider(pg, L.OPC_PANEL_LINE, PN .. "lineHeight", 10, 24, 1)
    O:Slider(pg, L.OPC_PANEL_MAX, PN .. "maxLines", 4, 24, 1)
    O:Slider(pg, L.OPC_PANEL_BG, PN .. "bgAlpha", 0, 1, 0.05)

    O:Section(pg, L.ENC_TITLE)
    O:Text(pg, L.ENC_HELP)
    O:Toggle(pg, L.ENC_ENABLED, P .. "encounter.enabled")
    O:Toggle(pg, L.ENC_BANNERS, P .. "encounter.banners")
    O:Slider(pg, L.CENTRAL_SCALE, P .. "encounter.scale", 0.5, 2, 0.05)
    O:Button(pg, L.ENC_TEST, function() BM.Encounter:Test() end)

    O:Section(pg, L.CENTRAL_TITLE)
    O:Text(pg, L.CENTRAL_HELP)
    O:Toggle(pg, L.CENTRAL_ENABLED, P .. "central.enabled")
    O:Slider(pg, L.CENTRAL_SCALE, P .. "central.scale", 0.5, 2, 0.05)
    O:Button(pg, L.CENTRAL_TEST, function() BM.Central:Test() end)

    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.OPC_TEST_BARS, function() BM.Bars:Test() end)
    O:Button(pg, L.OPC_TEST_PANEL, function() BM.Panels:Test() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)
end

-------------------------------------------------------------------------------
-- Adds del encuentro (bajo el marco del jefe)
-------------------------------------------------------------------------------
local function PageAdds(O)
    if BM.Adds:BossUI() then return end      -- van en los marcos de jefe: sus ajustes están allí (Interfaz > Marcos)
    local pg, AD = "adds", P .. "adds."
    O:Page{ key = pg, title = L.ADDS_TITLE, icon = "Ability_Creature_Cursed_02" }
    O:Text(pg, L.ADDS_HELP)
    O:Toggle(pg, L.ADDS_ENABLED, AD .. "enabled")
    O:Toggle(pg, L.ADDS_AUTO, AD .. "auto", L.ADDS_AUTO_TIP)
    O:Toggle(pg, L.ADDS_ATTACH, AD .. "attach", L.ADDS_ATTACH_TIP)
    O:Toggle(pg, L.ADDS_COUNTER, AD .. "counter", L.ADDS_COUNTER_TIP)
    O:Slider(pg, L.ADDS_MAX, AD .. "max", 1, 12, 1)
    O:Slider(pg, L.ADDS_WIDTH, AD .. "width", 110, 320, 5)
    O:Slider(pg, L.ADDS_HEIGHT, AD .. "height", 16, 40, 1)
    O:Slider(pg, L.ADDS_FONT, AD .. "fontSize", 8, 18, 1)
    O:Slider(pg, L.ADDS_SCALE, AD .. "scale", 0.5, 2, 0.05)
    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.ADDS_TEST, function() BM.Adds:Test() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)
end

-------------------------------------------------------------------------------
-- Avisos
-------------------------------------------------------------------------------
local function PageWarnings(O)
    local pg, W = "avisos", P .. "warn."
    O:Page{ key = pg, title = L.OPC_PAGE_WARN, icon = "Spell_Holy_SealOfMight" }
    O:Section(pg, L.OPC_SEC_WARN)
    O:Toggle(pg, L.OPC_WARN_ENABLED, W .. "enabled")
    O:Toggle(pg, L.OPC_WARN_SPECIALS, W .. "specials")
    O:Toggle(pg, L.OPT_WARN_ICONS, W .. "icons")
    O:Toggle(pg, L.OPT_FLASH, W .. "flash")
    O:Toggle(pg, L.OPT_BOUNCE, W .. "bounce")
    O:Slider(pg, L.OPT_WARNFONT_SIZE, W .. "size", 10, 40, 1)
    O:Slider(pg, L.OPT_SPECFONT_SIZE, W .. "specialSize", 16, 60, 1)
    O:Slider(pg, L.OPT_WARN_DURATION, W .. "duration", 1, 10, 0.5)
    O:Slider(pg, L.OPT_SPECIAL_HOLD, W .. "specialHold", 1, 6, 0.1)
    O:Slider(pg, L.OPC_WARN_LINES, W .. "maxLines", 1, 8, 1)

    O:Section(pg, L.OPC_SEC_COUNT)
    O:Toggle(pg, L.OPC_WARN_COUNT, W .. "countdown")
    O:Slider(pg, L.OPC_WARN_COUNTSIZE, W .. "countSize", 30, 120, 2)

    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.OPC_TEST_WARN, function() BM.Warnings:Test() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)
end

-------------------------------------------------------------------------------
-- Voces
-------------------------------------------------------------------------------
local function PackOptions()
    local out = { { value = "auto", text = L.VOICE_AUTO } }
    for _, p in ipairs(BM.Voice.packs or {}) do out[#out + 1] = { value = p.folder, text = p.name } end
    return out
end
local function CountOptions()
    local out = {}
    for _, s in ipairs(BM.Voice.COUNT_SETS or {}) do
        out[#out + 1] = { value = s.key, text = s.key == "pack" and L.VOICE_COUNT_PACK or s.key }
    end
    return out
end

local function PacksFound(parent)
    local fs = Label(parent, "", 11, COL.muted, CONTENT_W)
    fs:SetPoint("TOPLEFT", 0, -2)
    parent.Refresh = function()
        local names = {}
        for _, p in ipairs(BM.Voice.packs or {}) do names[#names + 1] = p.name end
        fs:SetText(string.format(L.OPC_VOICE_PACKS, #names > 0 and table.concat(names, ", ") or "-"))
    end
    parent.Refresh()
    return 18
end

local function PageVoices(O)
    local pg, V = "voces", P .. "voz."
    O:Page{ key = pg, title = L.OPC_PAGE_VOICE, icon = "Spell_Shadow_SoundDamp" }
    O:Text(pg, L.VOICE_HELP)
    O:Section(pg, L.NAV_VOICE)
    O:Toggle(pg, L.VOICE_OPT_enabled, V .. "enabled")
    O:Select(pg, L.VOICE_OPT_pack, V .. "pack", PackOptions)
    O:Custom(pg, PacksFound)
    O:Select(pg, L.OPC_VOICE_CHANNEL, V .. "channel", Choices("OPC_CH_", CHANNELS))
    O:Toggle(pg, L.VOICE_OPT_specials, V .. "specials")
    O:Toggle(pg, L.VOICE_OPT_announces, V .. "announces", L.VOICE_OPT_announces_TIP)
    O:Toggle(pg, L.VOICE_OPT_replace, V .. "replaceSound", L.VOICE_OPT_replace_TIP)
    O:Toggle(pg, L.OPC_VOICE_FALLBACK, V .. "dbmFallback")

    O:Section(pg, L.VOICE_SUB_COUNT)
    O:Toggle(pg, L.VOICE_OPT_countdown, V .. "countdown", L.VOICE_OPT_countdown_TIP)
    O:Slider(pg, L.VOICE_OPT_countFrom, V .. "countFrom", 3, 10, 1)
    O:Select(pg, L.VOICE_OPT_countVoice, V .. "countVoice", CountOptions)
    for _, kind in ipairs({ "cast", "phase", "berserk" }) do
        O:Toggle(pg, string.format(L.VOICE_OPT_countKind, L["OPC_KIND_" .. kind]), V .. "countKinds." .. kind)
    end

    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.OPC_VOICE_TEST, function() BM.Voice:Test() end)
    O:Button(pg, L.VOICE_RESCAN, function() BM.Voice:Scan(); if C.Control then C.Control:RefreshCurrent() end end)
end

-------------------------------------------------------------------------------
-- Circulos sobre la cabeza (aspecto y comportamiento; el interruptor de cada habilidad, en su jefe)
-------------------------------------------------------------------------------
local function PageCircles(O)
    local pg, H = "circulos", P .. "headmarks."
    O:Page{ key = pg, title = L.OPC_PAGE_CIRCLES, icon = "Spell_Frost_FrostShock" }
    O:Text(pg, L.HM_HELP)
    O:Text(pg, (BM.HeadMarks.HasAwesome and BM.HeadMarks.HasAwesome()) and L.HM_AWESOME_YES or L.HM_AWESOME_NO)
    O:Text(pg, L.HM_SOURCES_IN_BOSS)

    O:Section(pg, L.OPC_SEC_HM_MAIN)
    O:Toggle(pg, L.OPC_HM_ENABLED, H .. "enabled")
    O:Toggle(pg, L.OPC_HM_ONLYME, H .. "onlyMe")
    O:Toggle(pg, L.OPC_HM_AUTOPLATES, H .. "autoPlates", L.OPC_HM_AUTOPLATES_TIP)
    O:Toggle(pg, L.OPC_HM_FALLBACK, H .. "fallback")
    O:Slider(pg, L.HM_OPT_maxPerPlayer, H .. "maxPerPlayer", 1, 4, 1)
    O:Slider(pg, L.HM_OPT_maxFallback, H .. "maxFallback", 1, 12, 1)

    O:Section(pg, L.OPC_SEC_HM_LOOK)
    O:Select(pg, L.HM_OPT_skin, H .. "skin", Choices("OPC_SKIN_", BM.HeadMarks.SKIN_ORDER))
    O:Slider(pg, L.HM_OPT_size, H .. "size", 20, 80, 1)
    O:Slider(pg, L.OPC_HM_SCALE, H .. "scale", 0.5, 2, 0.05)
    O:Slider(pg, L.OPC_HM_ALPHA, H .. "alpha", 0.2, 1, 0.05)
    O:Slider(pg, L.HM_OPT_yOffset, H .. "yOffset", -20, 60, 1)
    O:Slider(pg, L.OPC_HM_BGALPHA, H .. "bgAlpha", 0, 1, 0.05)
    O:Slider(pg, L.HM_OPT_spacing, H .. "spacing", 0, 20, 1)
    O:Toggle(pg, L.OPC_HM_SHOWICON, H .. "showIcon")
    O:Toggle(pg, L.OPC_HM_ROUNDICON, H .. "roundIcon")
    O:Toggle(pg, L.HM_OPT_ring, H .. "ring")
    O:Toggle(pg, L.HM_OPT_glow, H .. "glow")
    O:Toggle(pg, L.HM_OPT_swirl, H .. "swirl")
    O:Toggle(pg, L.OPC_HM_SHOWTIMER, H .. "showTimer")
    O:Toggle(pg, L.OPC_HM_SHOWLABEL, H .. "showLabel")
    O:Slider(pg, L.HM_OPT_timerSize, H .. "timerSize", 8, 30, 1)
    O:Slider(pg, L.HM_OPT_labelSize, H .. "labelSize", 8, 24, 1)
    O:Select(pg, L.OPC_HM_OUTLINE, H .. "outline", {
        { value = "", text = L.OPC_OUTLINE_NONE }, { value = "OUTLINE", text = L.OPC_OUTLINE_OUTLINE },
        { value = "THICKOUTLINE", text = L.OPC_OUTLINE_THICKOUTLINE },
    })
    local fonts = {}
    for _, f in ipairs(BM.HeadMarks.FONTS or {}) do fonts[#fonts + 1] = f.key end
    O:Select(pg, L.OPC_HM_FONT, H .. "font", Choices("OPC_FONT_", fonts))
    O:Toggle(pg, L.OPC_HM_PULSE, H .. "pulse")
    O:Slider(pg, L.HM_OPT_pulseTime, H .. "pulseTime", 1, 10, 0.5)
    O:Toggle(pg, L.OPC_HM_MARKCOLORS, H .. "useMarkColors")
    O:Color(pg, L.HM_OPT_color, H .. "color")

    O:Section(pg, L.OPC_SEC_TEST)
    O:Button(pg, L.OPC_TEST_HM, function() BM.HeadMarks:Test() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)
end

-------------------------------------------------------------------------------
-- Ventana de banda / mazmorra
-------------------------------------------------------------------------------
local function HistoryBlock(parent)
    local pool = {}
    local function Line(i)
        local fs = pool[i]
        if not fs then fs = Label(parent, "", 11, nil, CONTENT_W); pool[i] = fs end
        return fs
    end
    local function Fill()
        local V = BM.Ventana
        local Clock = V.Clock
        local n, y = 0, 0
        local list = V:HistoryList()
        for _, g in ipairs(list) do
            n = n + 1
            local head = Line(n)
            head:ClearAllPoints(); head:SetPoint("TOPLEFT", 0, y)
            local rec = BM.global.ventana.records[g.key]
            head:SetText("|cffffd100" .. g.name .. "|r" .. ((rec and rec.total) and
                ("  |cff8c857a" .. string.format(L.OPC_HIST_BEST, Clock(rec.total)) .. "|r") or ""))
            head:Show()
            y = y - 18
            for _, h in ipairs(g.list) do
                n = n + 1
                local fs = Line(n)
                fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 14, y)
                local state = h.done and (h.record and ("|cffffd100" .. L.VENT_RECORD .. "|r") or ("|cff55ff55" .. L.VENT_DONE .. "|r"))
                    or ("|cff8c857a" .. (h.killed or 0) .. "/" .. (h.total or 0) .. "|r")
                fs:SetText(string.format("%s   %s   %s   %s", h.date or "", Clock(h.time or 0), state,
                    string.format(L.VENT_HIST_EXTRA, h.wipes or 0, h.deaths or 0)))
                fs:Show()
                y = y - 15
            end
            y = y - 6
        end
        if n == 0 then
            n = 1
            local fs = Line(1)
            fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 0, 0)
            fs:SetText("|cff8c857a" .. L.OPC_HIST_EMPTY .. "|r"); fs:Show()
            y = -18
        end
        for i = n + 1, #pool do pool[i]:Hide() end
        return math.max(20, -y)
    end
    parent.Refresh = function() ResizeCustom(parent, Fill()) end
    return Fill()
end

local function PageWindow(O)
    local pg, VW = "ventana", P .. "ventana."
    O:Page{ key = pg, title = L.OPC_PAGE_WINDOW, icon = "Achievement_Dungeon_ClassicRaider" }
    O:Text(pg, L.OPC_WIN_HELP)
    O:Section(pg, L.OPC_SEC_WIN)
    O:Toggle(pg, L.OPC_WIN_ENABLED, VW .. "enabled")
    O:Toggle(pg, L.OPC_WIN_RAID, VW .. "raid")
    O:Toggle(pg, L.OPC_WIN_PARTY, VW .. "party")
    O:Toggle(pg, L.OPC_WIN_PINNED, VW .. "pinned")
    O:Toggle(pg, L.OPC_WIN_COMPACT, VW .. "compact")
    O:Toggle(pg, L.OPC_WIN_AUTOEXPAND, VW .. "autoExpand")
    O:Toggle(pg, L.OPC_WIN_WIPES, VW .. "showWipes")
    O:Toggle(pg, L.OPC_WIN_DEATHS, VW .. "showDeaths")
    O:Toggle(pg, L.OPC_WIN_MOBS, VW .. "showMobs")
    O:Toggle(pg, L.OPC_WIN_ANNOUNCE, VW .. "announce")
    O:Toggle(pg, L.OPC_WIN_RECSOUND, VW .. "recordSound")
    O:Slider(pg, L.OPC_WIN_WIDTH, VW .. "width", 180, 400, 5)
    O:Slider(pg, L.OPC_WIN_SCALE, VW .. "scale", 0.5, 2, 0.05)
    O:Slider(pg, L.OPC_WIN_ALPHA, VW .. "alpha", 0.2, 1, 0.05)
    O:Button(pg, L.OPC_WIN_SHOW, function() BM.Ventana:ShowNow() end)
    O:Button(pg, L.OPC_WIN_TEST, function() BM.Ventana:Test() end)
    O:Button(pg, L.VENT_ANNOUNCE, function() BM.Ventana:Announce() end)
    O:Button(pg, L.OPC_EDITMODE, EditMode)

    O:Section(pg, L.OPC_SEC_HISTORY)
    O:Button(pg, L.OPC_WIN_CLEAR, function()
        C:Confirm(L.OPC_WIN_CLEAR_ASK, function()
            BM.Ventana:ClearHistory()
            if C.Control then C.Control:RefreshCurrent() end
        end)
    end)
    O:Custom(pg, HistoryBlock)      -- lo ultimo de la pagina: crece con el historial
end

-------------------------------------------------------------------------------
-- Pull y descanso
-------------------------------------------------------------------------------
local function PagePull(O)
    local pg, E = "pull", P .. "external."
    O:Page{ key = pg, title = L.OPC_PAGE_PULL, icon = "Ability_Warrior_Charge" }
    O:Text(pg, L.OPC_PULL_HELP)
    O:Section(pg, L.OPC_SEC_PULL)
    O:Button(pg, L.OPC_PULL_10, function() BM.Sync:StartPull(10) end)
    O:Button(pg, L.OPC_PULL_5, function() BM.Sync:StartPull(5) end)
    O:Button(pg, L.OPC_PULL_CANCEL, function() BM.Sync:StartPull(0) end)
    O:Section(pg, L.OPC_SEC_BREAK)
    O:Button(pg, L.OPC_BREAK_5, function() BM.Sync:StartBreak(5) end)
    O:Button(pg, L.OPC_BREAK_10, function() BM.Sync:StartBreak(10) end)
    O:Button(pg, L.OPC_BREAK_CANCEL, function() BM.Sync:StartBreak(0) end)
    O:Section(pg, L.SUB_EXT_ADDONS)
    O:Toggle(pg, L.OPT_EXT_DBMPULL, E .. "dbmPull", L.OPT_EXT_DBMPULL_TIP)
    O:Toggle(pg, L.OPT_EXT_BWPULL, E .. "bigwigsPull", L.OPT_EXT_BWPULL_TIP)
    O:Toggle(pg, L.OPT_EXT_SENDDBM, E .. "sendDBM", L.OPT_EXT_SENDDBM_TIP)
    O:Toggle(pg, L.OPT_EXT_CUSTOM, E .. "customTimers", L.OPT_EXT_CUSTOM_TIP)
    O:Toggle(pg, L.OPT_EXT_DBMCOMBAT, E .. "dbmCombat", L.OPT_EXT_DBMCOMBAT_TIP)
    O:Toggle(pg, L.OPT_EXT_DBMCOEXIST, E .. "dbmCoexist", L.OPT_EXT_DBMCOEXIST_TIP)
end

-------------------------------------------------------------------------------
-- Registro de fallos
-------------------------------------------------------------------------------
local function PageFails(O)
    local pg, F = "fallos", P .. "fails."
    O:Page{ key = pg, title = L.OPC_PAGE_FAILS, icon = "Ability_Creature_Cursed_02" }
    O:Text(pg, L.FAILS_HELP)
    O:Text(pg, L.FAILS_PER_BOSS)
    O:Section(pg, L.NAV_FAILS)
    O:Toggle(pg, L.OPC_FAILS_ENABLED, F .. "enabled")
    O:Toggle(pg, L.OPC_FAILS_WINDOW, F .. "window")
    O:Toggle(pg, L.OPC_FAILS_WINDOW_WIPE, F .. "windowWipe")
    O:Toggle(pg, L.OPC_FAILS_KILL, F .. "printKill")
    O:Toggle(pg, L.OPC_FAILS_WIPE, F .. "printWipe")
    O:Toggle(pg, L.OPC_FAILS_DEATHS, F .. "deaths")
    O:Toggle(pg, L.OPC_FAILS_NOTES, F .. "notes")
    O:Select(pg, L.OPT_FAILS_announce, F .. "announce", Choices("FAILS_CHAN_", { "none", "group", "officer", "guild" }))
    O:Slider(pg, L.OPT_FAILS_maxPrint, F .. "maxPrint", 1, 30, 1)
    O:Slider(pg, L.OPT_FAILS_maxHistory, F .. "maxHistory", 1, 50, 1)
    O:Button(pg, L.OPC_FAILS_LAST, function() BM.Fails:ShowWindow(1) end)
    O:Button(pg, L.OPC_FAILS_CLEAR, function() BM.Fails:ClearHistory() end)
end

-------------------------------------------------------------------------------
-- Pagina de jefe: fichas Habilidades / Estadisticas
-------------------------------------------------------------------------------
local SpellKey = BM.SpellKey

local function OptionLabel(mod, o)
    local l = o.label
    if type(l) == "function" then
        local ok, text = pcall(l, mod)
        if ok and text then return text end
        return o.key
    end
    return l or o.key
end

-- Habilidades del jefe: { key, spellId, options = {...}, timer = bool, circle = c|nil }, y "otros" al final
local function Abilities(mod)
    local list, byKey = {}, {}
    local other = { key = "_other", options = {} }
    for _, o in ipairs(mod.optionList) do
        if o.key ~= "enabled" then
            if o.spellId then
                local k = SpellKey(o.spellId)
                local a = byKey[k]
                if not a then a = { key = k, spellId = o.spellId, options = {} }; byKey[k] = a; list[#list + 1] = a end
                a.options[#a.options + 1] = o
                if o.group == "timer" then a.timer = true end
            else
                other.options[#other.options + 1] = o
            end
        end
    end
    for _, c in ipairs(mod.circles or {}) do
        local k = SpellKey(c.spellId)
        local a = byKey[k]
        if not a then a = { key = k, spellId = c.spellId, options = {} }; byKey[k] = a; list[#list + 1] = a end
        a.circle = a.circle or c
    end
    if #other.options > 0 then list[#list + 1] = other end
    return list
end

local function SmallCheck(parent, text, get, set, width, tip)
    local c = K:Check(parent, text, get, set)
    c:SetWidth(width or 140)
    if tip then K:Tooltip(c, text, tip) end
    return c
end

-- Ficha de una habilidad. Devuelve el marco y su alto
local function AbilityCard(parent, mod, a, refreshers)
    local card = K:Card(parent, "")
    card:SetWidth(CONTENT_W)
    local isOther = a.key == "_other"
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(22); icon:SetHeight(22)
    icon:SetPoint("TOPLEFT", 10, -6)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture((not isOther and C.SpellIcon(a.spellId)) or "Interface\\Icons\\INV_Misc_Note_01")
    card.title:ClearAllPoints()
    card.title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    card.title:SetPoint("RIGHT", card, "RIGHT", -10, 0)
    if isOther then
        card:SetTitle(L.OPC_AB_OTHER)
    else
        local id = type(a.spellId) == "number" and ("  |cff8c857a#" .. a.spellId .. "|r") or ""
        card:SetTitle(C.SpellName(a.spellId) .. id)
    end
    local y = -34
    local function Add(w) refreshers[#refreshers + 1] = w; return w end

    if not isOther then
        local sp = a.spellId
        -- fila de interruptores: activar, voz, circulo
        local on = Add(SmallCheck(card, L.OPC_AB_ON, function() return not mod:AbilityOff(sp) end,
            function(v) mod:SetAbility(sp, "off", (not v) or nil) end, 150, L.OPC_AB_TIP_ON))
        on:SetPoint("TOPLEFT", 12, y)
        local voice = Add(SmallCheck(card, L.OPC_AB_VOICE, function()
            local ab = mod:Ability(sp); return not (ab and ab.voice == false)
        end, function(v) mod:SetAbility(sp, "voice", (not v) and false or nil) end, 120, L.OPC_AB_TIP_VOICE))
        voice:SetPoint("TOPLEFT", 172, y)
        local hasCircle = a.circle ~= nil
        if not hasCircle and BM.HeadMarks.SourcesFor then hasCircle = #BM.HeadMarks:SourcesFor(mod.id, a.key) > 0 end
        if hasCircle then
            local circ = Add(SmallCheck(card, L.OPC_AB_CIRCLE, function() return mod:CircleOn(sp) end,
                function(v) mod:SetAbility(sp, "circle", v and true or false); BM.HeadMarks:Wake() end, 140, L.BOSS_CIRCLE_SUB))
            circ:SetPoint("TOPLEFT", 302, y)
        end
        y = y - 28
        -- barra: nombre propio y aviso previo
        if a.timer then
            local nl = Label(card, L.OPC_AB_NAME, 11, COL.muted)
            nl:SetPoint("TOPLEFT", 12, y)
            local e = K:EditBox(card, 250, 22)
            e:SetPoint("TOPLEFT", 12, y - 15)
            K:Tooltip(e, L.OPC_AB_NAME, L.OPC_AB_NAME_TIP)
            local function Save(self)
                local t = strtrim(self:GetText() or "")
                mod:SetAbility(sp, "name", t ~= "" and t or nil)
                self:ClearFocus()
            end
            e:SetScript("OnEnterPressed", Save)
            e:SetScript("OnEditFocusLost", function(self)
                self.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.35 })
                local t = strtrim(self:GetText() or "")
                local ab = mod:Ability(sp)
                if t ~= ((ab and ab.name) or "") then mod:SetAbility(sp, "name", t ~= "" and t or nil) end
            end)
            e.Refresh = function(self)
                if self:HasFocus() then return end
                local ab = mod:Ability(sp)
                self:SetText((ab and ab.name) or "")
            end
            Add(e)
            local pre = Add(K:Slider(card, L.OPC_AB_PRE, 0, 30, 1, function()
                local ab = mod:Ability(sp); return (ab and tonumber(ab.pre)) or 0
            end, function(v) mod:SetAbility(sp, "pre", (v and v > 0) and v or nil) end))
            pre:SetWidth(250)
            pre:SetPoint("TOPLEFT", 302, y)
            y = y - 46
        end
    end

    -- avisos sueltos de la habilidad (los mismos interruptores que el jefe declara)
    local col = 0
    for _, o in ipairs(a.options) do
        local key = o.key
        local text = OptionLabel(mod, o)
        local c = Add(SmallCheck(card, text, function() return mod:GetOption(key) end,
            function(v) mod:SetOption(key, v and true or false) end, 290))
        c.label:SetFont(K.FONT, 11, "")
        c:SetPoint("TOPLEFT", 12 + col * 300, y)
        if col == 1 then col = 0; y = y - 24 else col = 1 end
    end
    if col == 1 then y = y - 24 end
    local h = -y + 8
    card:SetHeight(h)
    return card, h
end

local function StatsView(parent, mod)
    local f = CreateFrame("Frame", nil, parent)
    f:SetWidth(CONTENT_W)
    local cols = { { L.OPC_STAT_DIFF, 0 }, { L.OPC_STAT_TRIES, 150 }, { L.OPC_STAT_KILLS, 230 }, { L.OPC_STAT_WIPES, 310 },
                   { L.OPC_STAT_DEATHS, 380 }, { L.OPC_STAT_BEST, 450 }, { L.OPC_STAT_LAST, 540 } }
    local cells = {}
    local function Cell(i, j)
        cells[i] = cells[i] or {}
        local fs = cells[i][j]
        if not fs then
            fs = Label(f, "", i == 1 and 11 or 12, i == 1 and COL.gold or nil)
            cells[i][j] = fs
        end
        return fs
    end
    local empty = Label(f, L.OPC_STAT_NONE, 12, COL.muted, CONTENT_W)
    local clear = K:Button(f, L.OPC_STAT_CLEAR, 170, 24, "dark")
    clear:SetScript("OnClick", function()
        C:Confirm(string.format(L.OPC_STAT_CLEAR_ASK, mod:GetName()), function()
            BM.global.stats[mod.id] = nil
            f:Refresh()
            if f.onResize then f.onResize() end
        end)
    end)
    function f:Refresh()
        for _, row in pairs(cells) do for _, fs in pairs(row) do fs:Hide() end end
        local all = BM.global.stats[mod.id]
        local keys = {}
        for diff in pairs(all or {}) do keys[#keys + 1] = diff end
        table.sort(keys)
        local y
        if #keys == 0 then
            empty:ClearAllPoints(); empty:SetPoint("TOPLEFT", 0, 0); empty:Show()
            y = -24
        else
            empty:Hide()
            for j, c in ipairs(cols) do
                local fs = Cell(1, j)
                fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", c[2], 0); fs:SetText(c[1]); fs:Show()
            end
            y = -20
            for i, diff in ipairs(keys) do
                local s = all[diff]
                local d = { key = diff, heroic = diff:sub(1, 1) == "h", size = tonumber(diff:sub(2)) }
                local vals = {
                    C:DifficultyLabel(d), (s.kills or 0) + (s.wipes or 0), s.kills or 0, s.wipes or 0, s.deaths or 0,
                    s.best and C.FormatTime(s.best) or "-", s.last and date("%d/%m/%Y", s.last) or "-",
                }
                for j, c in ipairs(cols) do
                    local fs = Cell(i + 1, j)
                    fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", c[2], y); fs:SetText(tostring(vals[j])); fs:Show()
                end
                y = y - 18
            end
        end
        clear:ClearAllPoints(); clear:SetPoint("TOPLEFT", 0, y - 8)
        local h = -y + 40
        self:SetHeight(h)
        self.height = h
        return h
    end
    f:Refresh()
    return f
end

-- Vista completa de un jefe (se crea una vez por jefe y se guarda)
local function BossView(parent, bossId, onResize)
    local boss = C.DB.bosses[bossId]
    local mod = C:GetMod(bossId)
    local v = CreateFrame("Frame", nil, parent)
    v:SetWidth(CONTENT_W)
    if not mod then
        local t = Label(v, string.format(L.OPC_BOSS_NOMOD, boss and C:Loc(boss.name) or bossId), 12, COL.bad, CONTENT_W)
        t:SetPoint("TOPLEFT")
        v.height = 24
        v:SetHeight(24)
        v.Refresh = function() end
        return v
    end
    local refreshers = {}
    local title = Label(v, mod:GetName(), 18, COL.gold)
    title:SetPoint("TOPLEFT", 0, 0)
    local sub = Label(v, "", 11, COL.muted, CONTENT_W)
    sub:SetPoint("TOPLEFT", 0, -24)

    local en = SmallCheck(v, L.OPT_MOD_ENABLED, function() return mod:GetOption("enabled") end,
        function(val) mod:SetOption("enabled", val and true or false) end, 240)
    en:SetPoint("TOPLEFT", 0, -42)
    refreshers[#refreshers + 1] = en
    local mute = SmallCheck(v, L.OPC_BOSS_MUTE, function() return mod:GetSound("off") and true or false end,
        function(val) mod:SetSound("off", val and true or nil) end, 260)
    mute:SetPoint("TOPLEFT", 250, -42)
    refreshers[#refreshers + 1] = mute
    local reset = K:Button(v, L.BTN_RESET_MOD, 150, 24, "dark")
    reset:SetPoint("TOPLEFT", 0, -72)
    reset:SetScript("OnClick", function()
        C:Confirm(string.format(L.OPC_BOSS_RESET_ASK, mod:GetName()), function()
            if BM.db.mods then BM.db.mods[mod.id] = nil end
            v:Refresh()
        end)
    end)

    local tabs
    local abil = CreateFrame("Frame", nil, v)
    abil:SetWidth(CONTENT_W)
    abil:SetPoint("TOPLEFT", 0, -140)
    local stats = StatsView(v, mod)
    stats:SetPoint("TOPLEFT", 0, -140)
    stats.onResize = function() v:Layout() end

    -- fichas de habilidades
    local list = Abilities(mod)
    local y
    if #list == 0 then
        local t = Label(abil, L.OPC_BOSS_GENERIC, 12, COL.muted, CONTENT_W)
        t:SetPoint("TOPLEFT", 0, 0)
        y = -24
    else
        local help = Label(abil, L.OPC_ABILITIES_HELP, 11, COL.muted, CONTENT_W)
        help:SetPoint("TOPLEFT", 0, 0)
        y = -math.ceil(help:GetStringHeight()) - 8
        for _, a in ipairs(list) do
            local card, h = AbilityCard(abil, mod, a, refreshers)
            card:SetPoint("TOPLEFT", 0, y)
            y = y - h - 8
        end
    end
    abil.height = -y
    abil:SetHeight(abil.height)

    function v:Layout()
        local which = tabs:GetSelected()
        local h
        if which == "stats" then abil:Hide(); stats:Show(); h = stats.height or stats:GetHeight()
        else stats:Hide(); abil:Show(); h = abil.height end
        v.height = 140 + h + 10
        v:SetHeight(v.height)
        if onResize then onResize() end
    end
    tabs = K:Tabs(v, { { key = "abilities", text = L.BOSS_TAB_ABILITIES }, { key = "stats", text = L.BOSS_TAB_STATS } },
        function() if v.Layout then v:Layout() end end)
    tabs:SetPoint("TOPLEFT", 0, -108)
    local line = K:Divider(v)
    line:SetPoint("TOPLEFT", 0, -136); line:SetPoint("TOPRIGHT", 0, -136)

    function v:Refresh()
        local s = BM.global.stats[mod.id]
        local kills, wipes = 0, 0
        for _, e in pairs(s or {}) do kills = kills + (e.kills or 0); wipes = wipes + (e.wipes or 0) end
        local inst = C.DB.instances[mod.instance]
        sub:SetText((inst and C:Loc(inst.name) or "") .. "   |cff8c857a" .. string.format(L.MGR_KILLS, kills, wipes) .. "|r")
        for _, w in ipairs(refreshers) do
            if w.Refresh then Safe(w.Refresh, w) end
        end
        stats:Refresh()
        v:Layout()
    end
    tabs:Select("abilities")
    v:Refresh()
    return v
end

-------------------------------------------------------------------------------
-- Pagina de instancia: lista de jefes arriba y la vista del jefe elegido debajo
-------------------------------------------------------------------------------
local function InstanceBlock(inst)
    return function(parent)
        local views, buttons = {}, {}
        local selected
        local y = 0
        local kind = inst.type == "raid"
            and string.format(L.OPC_INST_RAID, table.concat(inst.sizes or {}, "/"))
            or L.OPC_INST_PARTY
        local head = Label(parent, kind, 11, COL.muted, CONTENT_W)
        head:SetPoint("TOPLEFT", 0, y)
        y = y - 20
        local pick = Label(parent, L.OPC_INST_PICK, 12)
        pick:SetPoint("TOPLEFT", 0, y)
        y = y - 20
        local bosses = {}
        for _, b in ipairs(inst.bosses) do bosses[#bosses + 1] = b end
        local colW, perRow = 204, 3
        for i, b in ipairs(bosses) do
            local btn = K:Button(parent, C:Loc(b.name), colW - 6, 24, "dark")
            local c, r = (i - 1) % perRow, math.floor((i - 1) / perRow)
            btn:SetPoint("TOPLEFT", c * colW, y - r * 28)
            btn.bossId = b.id
            buttons[#buttons + 1] = btn
        end
        y = y - math.ceil(#bosses / perRow) * 28 - 10
        local top = y
        local divider = K:Divider(parent)
        divider:SetPoint("TOPLEFT", 0, top + 4); divider:SetPoint("TOPRIGHT", 0, top + 4)

        local function Resize()
            local h = -top + 6
            local v = selected and views[selected]
            if v then h = h + (v.height or v:GetHeight()) end
            ResizeCustom(parent, h)
        end
        local function Select(id)
            selected = id
            for _, b in ipairs(buttons) do b:SetStyle(b.bossId == id and "red" or "dark") end
            for vid, v in pairs(views) do if vid ~= id then v:Hide() end end
            local v = views[id]
            if not v then
                v = BossView(parent, id, Resize)
                v:SetPoint("TOPLEFT", 0, top - 6)
                views[id] = v
            else
                v:Refresh()
            end
            v:Show()
            Resize()
        end
        for _, b in ipairs(buttons) do b:SetScript("OnClick", function(self) Select(self.bossId) end) end

        parent.Refresh = function()
            local want = Opt.pendingBoss
            if want and C.DB.bosses[want] and C.DB.bosses[want].instance == inst.key then
                Opt.pendingBoss = nil
                Select(want)
            elseif selected and views[selected] then
                views[selected]:Refresh()
                Resize()
            end
        end
        return -top + 6
    end
end

local EXP_ICON = { WotLK = "Achievement_Boss_LichKing", TBC = "Achievement_Boss_Illidan", Classic = "Achievement_Boss_Ragnaros" }

local function PageBosses(O)
    O:Page{ key = "jefes", title = L.OPC_PAGE_BOSSES, icon = "Achievement_Boss_KelThuzad_01" }
    for _, exp in ipairs(C.BOSS_EXPANSIONS or { "WotLK", "TBC", "Classic" }) do
        local list = {}
        for _, inst in ipairs(C.DB.instanceList) do if inst.expansion == exp then list[#list + 1] = inst end end
        if #list > 0 then
            -- bandas primero, luego mazmorras (en el orden de los datos)
            local sorted = {}
            for _, inst in ipairs(list) do if inst.type == "raid" then sorted[#sorted + 1] = inst end end
            for _, inst in ipairs(list) do if inst.type ~= "raid" then sorted[#sorted + 1] = inst end end
            local ek = "exp_" .. exp
            O:Page{ key = ek, title = L["OPC_EXP_" .. exp], icon = EXP_ICON[exp], parent = "jefes" }
            for _, inst in ipairs(sorted) do
                local pk = "i_" .. inst.key
                O:Page{ key = pk, title = C:Loc(inst.name), icon = inst.type == "raid" and EXP_ICON[exp] or "INV_Misc_Key_10", parent = ek }
                O:Custom(pk, InstanceBlock(inst))
            end
        end
    end
end

-- Abre el centro de control en la pagina de un jefe
function BM:OpenBoss(bossId)
    local boss = C.DB.bosses[bossId]
    if not boss or not C.Open then return end
    Opt.pendingBoss = bossId
    C:Open("bossmods", "i_" .. boss.instance)
end

-------------------------------------------------------------------------------
-- Todas las paginas
-------------------------------------------------------------------------------
function Opt:Pages(O)
    for _, build in ipairs({ PageGeneral, PageBars, PageAdds, PageWarnings, PageVoices, PageCircles, PageWindow, PagePull,
                             PageFails, PageBosses }) do
        Safe(build, O)
    end
end
