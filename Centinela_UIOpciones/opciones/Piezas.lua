--[[
    Centinela UI (ajustes) - Páginas de las piezas propias
    Chat Glass, bolsa de botones, gestor de reutilizaciones (+ barra de recursos), golpes, calidad de vida e
    información. El interruptor de cada pieza está en la propia página del centro de control (Nucleo/Paginas.lua);
    aquí va el resto de sus ajustes. Cada función recibe el marco de la página y devuelve su alto.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
local P = addon and addon.Piezas
local UIO = addon and addon.UIOpciones
if not P or not C or not UIO or not UIO.Form then return end
local Form = UIO.Form
local L = P.L

local Pages = {}
UIO.Piezas = Pages

-------------------------------------------------------------------------------
-- Ayudas
-------------------------------------------------------------------------------
-- Texto opcional: nil si la clave no existe
local function Tip(key) return P.HasL and P.HasL(key) and L[key] or nil end

local function Items(list, prefix)
    local out = {}
    for _, k in ipairs(list) do out[#out + 1] = { value = k, text = L[prefix .. k] } end
    return out
end

local function Checks(b, d, keys, prefix, apply)
    for _, k in ipairs(keys) do
        b:Check(L[prefix .. k], function() return d()[k] end, function(v) d()[k] = v; apply() end, Tip(prefix .. k .. "_TIP"))
    end
end

local function Sl(b, d, k, label, minV, maxV, step, apply)
    b:Slider(label, minV, maxV, step, function() return d()[k] end, function(v) d()[k] = v; apply() end)
end

local function Dd(b, d, k, label, values, prefix, apply)
    b:Dropdown(label, Items(values, prefix), function() return d()[k] end, function(v) d()[k] = v; apply() end)
end

local function Col(b, label, d, k, apply)
    b:Color(label, function() return d()[k] end, function(c) d()[k] = c; apply() end)
end

-- Vuelve el aspecto a los valores de partida (sin tocar lo que se indique)
local function ResetLook(tbl, def, keep)
    for k, v in pairs(def) do
        if not (keep and keep[k]) then tbl[k] = type(v) == "table" and P.CopyDefaults(v, {}) or v end
    end
end

-- La pieza tiene que estar montada para usar sus botones (aunque esté apagada)
local function Mod(key)
    return P.Mount and P:Mount(key) or nil
end

local function EditMode() if addon.CUI and addon.CUI.SetEditMode then addon.CUI:SetEditMode(true) end end

local function Refresh()
    if C.Control and C.Control.RefreshCurrent then C.Control:RefreshCurrent() end
end

-------------------------------------------------------------------------------
-- Chat Glass
-------------------------------------------------------------------------------
Pages.chat = function(f)
    local b = Form:New(f)
    local function d() return P.db.chat end
    local function apply() local CH = P.Chat; if CH and P.mounted and P.mounted.chat then CH:ApplySettings() end end

    b:SubHeader(L.SUB_CHAT_BEHAVIOUR)
    b:SetColumns(true)
    Checks(b, d, { "fade", "hoverHistory", "hoverBg", "gradient", "shortChannels", "timestamps", "urls", "classColors",
                   "sticky", "noAltArrows", "jumpButton", "copyButton", "hideButtons", "tabAccent" }, "CHAT_OPT_", apply)
    Sl(b, d, "fadeTime", L.CHAT_OPT_fadeTime, 5, 180, 5, apply)
    Sl(b, d, "fadeDuration", L.CHAT_OPT_fadeDuration, 0.5, 10, 0.5, apply)
    Sl(b, d, "scrollLines", L.CHAT_OPT_scrollLines, 1, 10, 1, apply)
    Sl(b, d, "history", L.CHAT_OPT_history, 50, 1000, 50, apply)
    Dd(b, d, "tabs", L.CHAT_OPT_tabs, { "hover", "always" }, "CHAT_TABS_", apply)
    Dd(b, d, "editPosition", L.CHAT_OPT_editPosition, { "below", "above" }, "CHAT_EDIT_", apply)
    b:Dropdown(L.CHAT_OPT_timeFormat, { { value = "%H:%M", text = "15:42" }, { value = "%H:%M:%S", text = "15:42:07" },
        { value = "%I:%M %p", text = "03:42 PM" }, { value = "[%H:%M]", text = "[15:42]" } },
        function() return d().timeFormat end, function(v) d().timeFormat = v end)
    b:SetColumns(false)

    b:SubHeader(L.SUB_LOOK)
    b:SetColumns(true)
    Sl(b, d, "fontSize", L.CHAT_OPT_fontSize, 0, 24, 1, apply)
    Sl(b, d, "tabFontSize", L.CHAT_OPT_tabFontSize, 8, 18, 1, apply)
    Sl(b, d, "editFontSize", L.CHAT_OPT_editFontSize, 8, 20, 1, apply)
    Sl(b, d, "lineSpacing", L.CHAT_OPT_lineSpacing, 0, 8, 1, apply)
    Col(b, L.OPT_BG_COLOR, d, "bgColor", apply)
    Col(b, L.OPT_BORDER_COLOR, d, "borderColor", apply)
    Col(b, L.OPT_SW_ACCENT_COLOR, d, "accentColor", apply)
    Col(b, L.CHAT_OPT_timeColor, d, "timeColor", apply)
    Col(b, L.CHAT_OPT_urlColor, d, "urlColor", apply)
    b:SetColumns(false)
    b:Look(d, apply, { bg = true })
    local h = b:Finish()
    local b2 = Form:New(f)
    b2.y = -h
    b2:Buttons({ { L.BTN_RESET_LOOK, function() ResetLook(d(), P.defaults.chat, { enabled = true }); apply(); Refresh() end, 200 } })
    local h2 = b2:Finish()
    f.Refresh = function() b:Refresh(); b2:Refresh() end
    return h2
end

-------------------------------------------------------------------------------
-- Bolsa de botones del minimapa
-------------------------------------------------------------------------------
Pages.buttonbag = function(f)
    local b = Form:New(f)
    local function d() return P.db.buttonbag end
    local function BB() return Mod("buttonbag") end
    local function apply() local m = BB(); if m then m:ApplySettings() end end
    b:Buttons({
        { L.BB_OPEN, function() local m = BB(); if m then m:Toggle(true) end end, 120, "red" },
        { L.BB_RESCAN, function() local m = BB(); if m then P:Print(string.format(L.BB_FOUND, m:Scan() or 0)) end end, 140 },
        { L.BTN_EDIT_MODE, EditMode, 130 },
        { L.BTN_RESET_POS, function() local m = BB(); if m then m:ResetPosition() end end },
    })
    b:SubHeader(L.TAB_GENERAL)
    b:SetColumns(true)
    b:Check(L.BB_OPT_labels, function() return d().labels end, function(v) d().labels = v; apply() end)
    b:Check(L.BB_OPT_locked, function() return d().locked end, function(v) d().locked = v end)
    b:Check(L.BB_OPT_includeOwn, function() return d().includeOwn end, function(v)
        d().includeOwn = v
        local m = BB()
        if m and not v then m:ReleaseAll() end
        apply()
    end, Tip("BB_OPT_includeOwn_TIP"))
    b:Slider(L.BB_OPT_columns, 2, 12, 1, function() return d().columns end, function(v) d().columns = v; apply() end)
    b:SetColumns(false)

    b:SubHeader(L.TAB_LOOK)
    b:SetColumns(true)
    b:Slider(L.BB_OPT_size, 28, 80, 1, function() return d().size end, function(v) d().size = v; apply() end)
    b:Slider(L.BB_OPT_slotSize, 20, 44, 1, function() return d().slotSize end, function(v) d().slotSize = v; apply() end)
    b:Slider(L.BB_OPT_labelSize, 6, 16, 1, function() return d().labelSize or 9 end, function(v) d().labelSize = v; apply() end)
    b:Slider(L.DISPLAY_alpha, 0.2, 1, 0.05, function() return d().alpha end, function(v) d().alpha = v; apply() end)
    local icons = { "INV_Misc_Bag_EnchantedMageweave", "INV_Misc_Bag_08", "INV_Misc_EngGizmos_30", "Spell_Holy_BorrowedTime",
                    "INV_Misc_Gear_01", "Ability_Hunter_EagleEye", "Spell_Arcane_PortalDalaran", "INV_Misc_Head_Dragon_Bronze" }
    local list = {}
    for i, ic in ipairs(icons) do list[#list + 1] = { value = ic, text = "|T" .. P.IconPath(ic) .. ":16|t  " .. L.BB_ICON .. " " .. i } end
    b:Dropdown(L.BB_OPT_icon, list, function() return d().icon end, function(v) d().icon = v; apply() end)
    b:SetColumns(false)
    b:Look(d, apply, { themeFont = true })
    return b:Finish()
end

-------------------------------------------------------------------------------
-- Calidad de vida
-------------------------------------------------------------------------------
Pages.qol = function(f)
    local b = Form:New(f)
    local function d() return P.db.qol end
    local function Q() return Mod("qol") end
    local function apply() local m = P.mounted and P.mounted.qol and P.QoL; if m then m:Apply() end end
    local function chk(key)
        b:Check(L["QOL_OPT_" .. key], function() return d()[key] end, function(v) d()[key] = v; apply() end, Tip("QOL_OPT_" .. key .. "_TIP"))
    end
    local function color(label, key) Col(b, label, d, key, apply) end
    local WHEN = Items({ "combat", "always" }, "QOL_WHEN_")

    b:Buttons({
        { L.QOL_TEST, function() local m = Q(); if m then m:TestAlert() end end, 130, "red" },
        { L.BTN_EDIT_MODE, EditMode, 130 },
        { L.BTN_RESET_POS, function() local m = Q(); if m then m:ResetPosition() end end },
    })
    b:SubHeader(L.QOL_SUB_MERCHANT)
    b:SetColumns(true)
    chk("repair"); chk("repairGuild"); chk("sellJunk"); chk("durability")
    b:Slider(L.QOL_OPT_durabilityPct, 5, 60, 5, function() return d().durabilityPct end, function(v) d().durabilityPct = v end)
    chk("trainAll")
    b:SetColumns(false)

    b:SubHeader(L.QOL_SUB_COMFORT)
    b:SetColumns(true)
    chk("deleteFill"); chk("quickLoot"); chk("skipCinematics"); chk("maxCamera")
    b:Slider(L.QOL_OPT_cameraFactor, 1, 4, 0.1, function() return d().cameraFactor end, function(v) d().cameraFactor = v; apply() end)
    b:Dropdown(L.QOL_OPT_hideErrors, Items({ "never", "combat", "always" }, "QOL_ERR_"), function() return d().hideErrors end,
        function(v) d().hideErrors = v; apply() end)
    b:SetColumns(false)

    b:SubHeader(L.QOL_SUB_GROUP)
    b:SetColumns(true)
    chk("acceptInvites"); chk("acceptRes"); chk("acceptResCombat"); chk("acceptSummon")
    b:Slider(L.QOL_OPT_summonDelay, 0, 10, 1, function() return d().summonDelay end, function(v) d().summonDelay = v end)
    chk("autoRelease"); chk("deaths"); chk("deathsAlert")
    b:Dropdown(L.QOL_OPT_deathsChat, Items({ "none", "self", "group" }, "QOL_DCH_"), function() return d().deathsChat end,
        function(v) d().deathsChat = v end)
    b:SetColumns(false)

    b:SubHeader(L.QOL_SUB_ALERTS)
    b:SetColumns(true)
    chk("combatAlert")
    color(L.QOL_OPT_combatInColor, "combatInColor")
    color(L.QOL_OPT_combatOutColor, "combatOutColor")
    chk("lust"); chk("lustSound"); chk("lowHealth")
    b:Slider(L.QOL_OPT_lowHealthPct, 10, 60, 5, function() return d().lowHealthPct end, function(v) d().lowHealthPct = v; apply() end)
    b:Slider(L.QOL_OPT_alertSize, 12, 40, 1, function() return d().alertSize end, function(v) d().alertSize = v end)
    b:SetColumns(false)

    b:SubHeader(L.QOL_SUB_CROSS)
    b:SetColumns(true)
    chk("crosshair")
    b:Dropdown(L.QOL_OPT_when, WHEN, function() return d().crossWhen end, function(v) d().crossWhen = v; apply() end)
    b:Slider(L.QOL_OPT_crossSize, 4, 40, 1, function() return d().crossSize end, function(v) d().crossSize = v; apply() end)
    b:Slider(L.QOL_OPT_crossThick, 1, 6, 1, function() return d().crossThick end, function(v) d().crossThick = v; apply() end)
    b:Slider(L.QOL_OPT_alpha, 0.1, 1, 0.05, function() return d().crossAlpha end, function(v) d().crossAlpha = v; apply() end)
    color(L.QOL_OPT_color, "crossColor")
    chk("cursorRing")
    b:Dropdown(L.QOL_OPT_when, WHEN, function() return d().ringWhen end, function(v) d().ringWhen = v; apply() end)
    b:Slider(L.QOL_OPT_ringSize, 20, 120, 2, function() return d().ringSize end, function(v) d().ringSize = v; apply() end)
    b:Slider(L.QOL_OPT_alpha, 0.1, 1, 0.05, function() return d().ringAlpha end, function(v) d().ringAlpha = v; apply() end)
    chk("ringClass")
    color(L.QOL_OPT_color, "ringColor")
    b:SetColumns(false)
    b:Look(d, apply, { themeFont = true })
    return b:Finish()
end

-------------------------------------------------------------------------------
-- Información (tooltips)
-------------------------------------------------------------------------------
Pages.tooltip = function(f)
    local b = Form:New(f)
    local function d() return P.db.tooltip end
    local function T() return Mod("tooltip") end
    local function apply() local m = P.mounted and P.mounted.tooltip and P.Tooltip; if m then m:Apply() end end
    local function chk(key)
        b:Check(L["TT_OPT_" .. key], function() return d()[key] end, function(v) d()[key] = v; apply() end, Tip("TT_OPT_" .. key .. "_TIP"))
    end
    b:Buttons({ { L.BTN_EDIT_MODE, EditMode, 130 }, { L.BTN_RESET_POS, function() local m = T(); if m then m:ResetPosition() end end } })

    b:SubHeader(L.TAB_GENERAL)
    b:SetColumns(true)
    b:Dropdown(L.TT_OPT_anchor, Items({ "default", "cursor", "fixed" }, "TT_ANCHOR_"), function() return d().anchor end,
        function(v) d().anchor = v; apply() end)
    b:Dropdown(L.TT_OPT_combat, Items({ "show", "hide" }, "TT_COMBAT_"), function() return d().combat end, function(v) d().combat = v end)
    chk("combatShift")
    b:Slider(L.TT_OPT_scale, 0.6, 1.6, 0.05, function() return d().scale end, function(v) d().scale = v; apply() end)
    chk("target"); chk("guildRank"); chk("itemLevel"); chk("ids")
    b:SetColumns(false)

    b:SubHeader(L.TAB_LOOK)
    b:SetColumns(true)
    chk("skin"); chk("menus"); chk("className"); chk("classBorder"); chk("reactionBorder"); chk("qualityBorder"); chk("accentBorder")
    Col(b, L.OPT_BORDER_COLOR, d, "borderColor", apply)
    b:Slider(L.TT_OPT_bgAlpha, 0.3, 1, 0.05, function() return d().bgAlpha end, function(v) d().bgAlpha = v; apply() end)
    chk("healthBar"); chk("healthText"); chk("classHealth")
    b:Slider(L.TT_OPT_healthHeight, 2, 14, 1, function() return d().healthHeight end, function(v) d().healthHeight = v; apply() end)
    b:SetColumns(false)
    b:Look(d, apply, { themeFont = true, texture = "texture" })
    return b:Finish()
end

-------------------------------------------------------------------------------
-- Golpes y tiempo global
-------------------------------------------------------------------------------
Pages.swing = function(f)
    local b = Form:New(f)
    local function d() return P.db.swing end
    local function W() return Mod("swing") end
    local function apply() local m = P.mounted and P.mounted.swing and P.Swing; if m then m:Apply() end end
    local function chk(key)
        b:Check(L["SW_OPT_" .. key], function() return d()[key] end, function(v) d()[key] = v; apply() end, Tip("SW_OPT_" .. key .. "_TIP"))
    end
    b:Buttons({ { L.SW_TEST, function() local m = W(); if m then m:Test() end end, 120, "red" }, { L.BTN_EDIT_MODE, EditMode, 130 },
                { L.BTN_RESET_POS, function() local m = W(); if m then m:ResetPositions() end end } })

    b:SubHeader(L.TAB_GENERAL)
    b:SetColumns(true)
    chk("mh"); chk("oh"); chk("ranged"); chk("gcd"); chk("keepIdle"); chk("spark"); chk("showLabel"); chk("showTime")
    b:SetColumns(false)

    b:SubHeader(L.TAB_LOOK)
    b:SetColumns(true)
    b:Slider(L.SW_OPT_width, 80, 500, 2, function() return d().width end, function(v) d().width = v; apply() end)
    b:Slider(L.SW_OPT_height, 4, 30, 1, function() return d().height end, function(v) d().height = v; apply() end)
    b:Slider(L.SW_OPT_gcdWidth, 60, 500, 2, function() return d().gcdWidth end, function(v) d().gcdWidth = v; apply() end)
    b:Slider(L.SW_OPT_gcdHeight, 2, 20, 1, function() return d().gcdHeight end, function(v) d().gcdHeight = v; apply() end)
    b:Slider(L.SW_OPT_fontSize, 7, 18, 1, function() return d().fontSize end, function(v) d().fontSize = v; apply() end)
    b:Slider(L.SW_OPT_bgAlpha, 0, 1, 0.05, function() return d().bgAlpha end, function(v) d().bgAlpha = v; apply() end)
    for _, k in ipairs({ "mh", "oh", "ranged", "gcd" }) do
        b:Color(L["SW_" .. k], function() return d().colors[k] end, function(c) d().colors[k] = c; apply() end)
    end
    b:SetColumns(false)
    b:Look(d, apply, { themeFont = true, texture = "texture" })
    return b:Finish()
end

-------------------------------------------------------------------------------
-- Gestor de reutilizaciones y barra de recursos
-------------------------------------------------------------------------------
Pages.cdm = function(f)
    local b = Form:New(f)
    local function d() return P.db.cdm end
    local function r() return P.db.resource end
    local function M() return Mod("cdm") end
    local function apply() local m = P.mounted and P.mounted.cdm and P.CDM; if m then m:ApplySettings() end end
    local function rapply() local m = P.mounted and P.mounted.resource and P.Resource; if m then m:ApplySettings() end end
    b:Text(L.CDM_PAGE_HELP)
    b:Buttons({
        { L.CDMW_OPEN, function()
            local m = M()
            if not m or not P.CDMWindow then return end
            if C.CloseControl then C:CloseControl() end
            P.CDMWindow:Open()
        end, 220, "red" },
        { L.BTN_EDIT_MODE, EditMode, 140 },
        { L.BTN_RESET_POS, function() local m = M(); if m then m:ResetPositions() end end },
    })
    b:SetColumns(true)
    b:Check(L.CDMW_SHOW_RESOURCE, function() return d().showResource end, function(v) d().showResource = v; apply() end)
    b:Check(L.CDMW_DETACH, function() return not d().attached end, function(v) local m = M(); if m then m:SetAttached(not v) end end,
        Tip("CDMW_DETACH_TIP"))
    b:Check(L.CDMW_CAST_ENABLE, function() return d().castbar.enabled end, function(v) d().castbar.enabled = v; apply() end)
    b:Check(L.OPT_CDM_TARGET, function() return d().showWithTarget end, function(v) d().showWithTarget = v end)
    b:Slider(L.CDMW_WIDTH, 160, 640, 5, function() return d().width end, function(v) d().width = v; apply() end)
    b:Slider(L.CDMW_EXTRA_ACROSS, 0, 6, 1, function() return d().extraAcross end, function(v) d().extraAcross = v; apply() end)
    b:Slider(L.OPT_BAR_SCALE, 0.5, 2, 0.05, function() return d().scale end, function(v) d().scale = v; apply() end)
    b:Dropdown(L.CDMW_PAGE_layout, function()
        local list, m = {}, M()
        if m and m.AllPresetKeys then
            for _, k in ipairs(m:AllPresetKeys()) do list[#list + 1] = { value = k, text = m:PresetName(k) } end
        end
        return list
    end, function() return d().layout end, function(v) d().layout = v; apply() end)
    b:Dropdown(L.CDMW_DESIGN, { { value = "glass", text = L.CDMW_GLASS }, { value = "split", text = L.CDMW_SPLIT },
        { value = "outline", text = L.CDMW_OUTLINE } }, function() return d().look.design end, function(v) d().look.design = v; apply() end)
    b:SetColumns(false)
    b:Text(function()
        local m = P.CDM
        if not (m and m.CharKey) then return "" end
        return string.format(L.CDM_SPEC_INFO, m:CharKey(), m:Spec())
    end, 0.9, 0.85, 0.6)
    b:Look(d, apply, {})

    -- barra de recursos
    local textItems = { { value = "none", text = L.CUI_OUTLINE_NONE }, { value = "value", text = L.RES_TEXT_VALUE },
                        { value = "percent", text = L.RES_TEXT_PERCENT }, { value = "both", text = L.RES_TEXT_BOTH } }
    local h = b:Finish()
    local b2 = Form:New(f)
    b2.y = -h
    b2:SubHeader(L.NAV_RESOURCE)
    b2:Text(L.RES_PAGE_HELP)
    b2:Buttons({ { L.BTN_RESET_POS, function() local m = Mod("resource"); if m then m:ResetPosition() end end } })
    b2:SetColumns(true)
    b2:Check(L.OPT_RES_ENABLED, function() return r().enabled end, function(v)
        if addon.CUI and addon.CUI.SetPieceEnabled then addon.CUI:SetPieceEnabled("resource", v) else r().enabled = v end
    end)
    b2:Check(L.OPT_CDM_TARGET, function() return r().showWithTarget end, function(v) r().showWithTarget = v end)
    b2:Slider(L.OPT_CDM_OOC, 0, 1, 0.05, function() return r().oocAlpha end, function(v) r().oocAlpha = v end)
    b2:Slider(L.OPT_BAR_SCALE, 0.5, 2, 0.05, function() return r().scale end, function(v) r().scale = v; rapply() end)
    b2:Check(L.OPT_RES_HEALTH, function() return r().showHealth end, function(v) r().showHealth = v; rapply(); apply() end)
    b2:Check(L.OPT_RES_POWER, function() return r().showPower end, function(v) r().showPower = v; rapply() end)
    b2:Check(L.OPT_RES_CLASS, function() return r().showClass end, function(v) r().showClass = v; rapply() end, Tip("OPT_RES_CLASS_TIP"))
    b2:Check(L.OPT_RES_DRUIDMANA, function() return r().showManaInForms end, function(v) r().showManaInForms = v; rapply() end)
    b2:Check(L.OPT_RES_CLASSTEXT, function() return r().classText end, function(v) r().classText = v end)
    b2:Check(L.OPT_RES_CLASSCOLOR, function() return r().classColorHealth end, function(v) r().classColorHealth = v; rapply() end)
    b2:Slider(L.OPT_BAR_WIDTH, 120, 500, 5, function() return r().width end, function(v) r().width = v; rapply() end)
    b2:Slider(L.OPT_RES_HEALTH_H, 4, 30, 1, function() return r().healthHeight end, function(v) r().healthHeight = v; rapply(); apply() end)
    b2:Slider(L.OPT_RES_POWER_H, 4, 30, 1, function() return r().powerHeight end, function(v) r().powerHeight = v; rapply(); apply() end)
    b2:Slider(L.OPT_RES_CLASS_H, 4, 24, 1, function() return r().classHeight end, function(v) r().classHeight = v; rapply(); apply() end)
    b2:Slider(L.OPT_SPACING, 0, 10, 1, function() return r().spacing end, function(v) r().spacing = v; rapply() end)
    b2:Dropdown(L.OPT_RES_HEALTHTEXT, textItems, function() return r().healthText end, function(v) r().healthText = v end)
    b2:Dropdown(L.OPT_RES_POWERTEXT, textItems, function() return r().powerText end, function(v) r().powerText = v end)
    b2:Color(L.OPT_RES_HEALTHCOLOR, function() return r().healthColor end, function(c) r().healthColor = c; rapply() end)
    b2:Check(L.OPT_BORDER, function() return r().border end, function(v) r().border = v; rapply() end)
    b2:SetColumns(false)
    b2:Look(r, rapply, { size = true, texture = "texture", bg = true, title = L.NAV_RESOURCE .. " · " .. L.SUB_LOOK })
    local h2 = b2:Finish()
    f.Refresh = function() b:Refresh(); b2:Refresh() end
    return h2
end
