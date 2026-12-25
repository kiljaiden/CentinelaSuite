--[[
    Centinela UI - Selector general de diseño
    Tres diseños para toda la interfaz de una vez; cada uno pone los estilos de la interfaz Forever que le tocan
    (grifos, experiencia y reputación, minimapa, marcos de unidad, barra de maná, placas, bordes de auras,
    puntos del minimapa y tiempo global). Después cada estilo se puede seguir cambiando por separado.
      CUI.DESIGNS               lista { key, text, desc }
      CUI:GetDesign()           diseño elegido (se guarda en el perfil de las piezas: design)
      CUI:ApplyDesign(clave)    lo aplica y pide recargar
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
local CUI = addon and addon.CUI
if not CUI or not C then return end

C:AddLocale("esES", {
    CUI_DESIGN = "Diseño de la interfaz",
    CUI_DESIGN_HELP = "Cambia de una vez el estilo de toda la interfaz. Después puedes ajustar cada parte por separado en sus páginas. Se aplica al recargar.",
    CUI_DESIGN_dragonflight = "Dragonflight",
    CUI_DESIGN_retail = "Retail",
    CUI_DESIGN_classic = "Clásico de Blizzard",
    CUI_DESIGN_dragonflight_DESC = "Barras y marcos de la expansión Dragonflight, minimapa redondo moderno y placas modernas.",
    CUI_DESIGN_retail_DESC = "El aspecto actual del juego (Forever): marcos, minimapa y grifos de retail con bordes redondeados.",
    CUI_DESIGN_classic_DESC = "Lo más parecido al juego original: grifos clásicos, barra de maná de Blizzard, placas de siempre y bordes cuadrados.",
    CUI_DESIGN_APPLIED = "Diseño «%s» aplicado.",
})
C:AddLocale("enUS", {
    CUI_DESIGN = "Interface design",
    CUI_DESIGN_HELP = "Changes the style of the whole interface at once. You can still adjust each part on its own pages afterwards. Applies on reload.",
    CUI_DESIGN_dragonflight = "Dragonflight",
    CUI_DESIGN_retail = "Retail",
    CUI_DESIGN_classic = "Blizzard Classic",
    CUI_DESIGN_dragonflight_DESC = "Dragonflight bars and frames, modern round minimap and modern nameplates.",
    CUI_DESIGN_retail_DESC = "The current game look (Forever): retail frames, minimap and gryphons with rounded borders.",
    CUI_DESIGN_classic_DESC = "Closest to the original game: classic gryphons, Blizzard mana bar, classic nameplates and square borders.",
    CUI_DESIGN_APPLIED = "Design «%s» applied.",
})
local L = C.L

-------------------------------------------------------------------------------
-- Diseños: ruta del perfil Forever -> valor
-------------------------------------------------------------------------------
local DESIGNS = {
    dragonflight = {
        ["style.gryphons"] = "new",
        ["style.xpbar"] = "dragonflightui",
        ["xprepbar.style"] = "dragonflightui",
        ["minimap.style"] = "dragonui",
        ["minimap.blip_skin"] = true,
        ["unitframe.frame_style"] = "dragonui",
        ["unitframe.player.manabar_texture"] = "dragonui",
        ["modules.auraborders.border_style"] = "detailed",
        ["castbar.gcd.style"] = "castbar",
        plates = "modern",
    },
    retail = {
        ["style.gryphons"] = "forever",
        ["style.xpbar"] = "retailui",
        ["xprepbar.style"] = "retailui",
        ["minimap.style"] = "forever",
        ["minimap.blip_skin"] = true,
        ["unitframe.frame_style"] = "forever",
        ["unitframe.player.manabar_texture"] = "dragonui",
        ["modules.auraborders.border_style"] = "rounded",
        ["castbar.gcd.style"] = "smooth",
        plates = "modern",
    },
    classic = {
        ["style.gryphons"] = "old",
        ["style.xpbar"] = "retailui",
        ["xprepbar.style"] = "retailui",
        ["minimap.style"] = "dragonui",
        ["minimap.blip_skin"] = false,
        ["unitframe.frame_style"] = "dragonui",
        ["unitframe.player.manabar_texture"] = "blizzard",
        ["modules.auraborders.border_style"] = "square",
        ["castbar.gcd.style"] = "classic",
        plates = "legacy",
    },
}
local ORDER = { "dragonflight", "retail", "classic" }

CUI.DESIGNS = {}
for _, k in ipairs(ORDER) do
    CUI.DESIGNS[#CUI.DESIGNS + 1] = { key = k, text = L["CUI_DESIGN_" .. k], desc = L["CUI_DESIGN_" .. k .. "_DESC"] }
end

-- Opciones para un desplegable del kit ({ value, text })
function CUI:DesignOptions()
    local out = {}
    for _, d in ipairs(CUI.DESIGNS) do out[#out + 1] = { value = d.key, text = d.text } end
    return out
end

local function SetPath(root, path, value)
    local t = root
    local parts = {}
    for p in path:gmatch("[^%.]+") do parts[#parts + 1] = p end
    for i = 1, #parts - 1 do
        if type(t[parts[i]]) ~= "table" then t[parts[i]] = {} end
        t = t[parts[i]]
    end
    t[parts[#parts]] = value
end

-- Placas: cada arte tiene sus medidas de partida (lo mismo que hace su página al cambiar de arte)
local function Plates(p, style)
    if type(p.modules) ~= "table" or type(p.modules.nameplates) ~= "table" then return end
    local np = p.modules.nameplates
    if np.plateStyle == style then return end
    local modern = style == "modern"
    np.plateStyle = style
    np.barWidth = modern and 148 or 150
    np.barHeight = modern and 16 or 9
    np.castBarHeight = modern and 8 or 9
    np.fontSize = 2
    np.castBarSpellNameFontSize = modern and 8 or 9
    local icon = tonumber(np.debuffIconSize) or 24
    np.debuffCooldownFontSize = modern and math.min(16, math.max(8, math.floor(icon * 0.55 + 0.5))) or 10
    if modern then
        np.nameFont = "primary"
        np.showCastBarSpellName = true
    end
    np.threatGlow = not modern
end

function CUI:GetDesign()
    local P = addon.Piezas
    local d = P and P.db and P.db.design
    if d and DESIGNS[d] then return d end
    return "dragonflight"
end

function CUI:ApplyDesign(key, silent)
    local def = DESIGNS[key]
    local p = addon.db and addon.db.profile
    if not def or not p then return end
    for path, value in pairs(def) do
        if path == "plates" then Plates(p, value) else SetPath(p, path, value) end
    end
    local P = addon.Piezas
    if P and P.db then P.db.design = key end
    if silent then return end      -- el instalador recarga una sola vez, al final
    C:Print(string.format(L.CUI_DESIGN_APPLIED, L["CUI_DESIGN_" .. key]))
    C:AskReload(L.CUI_RELOAD)
end
