--[[
    Centinela - Gestor de reutilizaciones (bloque centrado bajo el personaje, sin librerias)

    Un solo bloque, de arriba abajo (modo "unido", por defecto):
        Cooldowns  ·  barras de recursos (vida, poder, recurso de clase)  ·  barra de lanzamiento
        Utilidad   ·  Beneficios  ·  Perjuicios
    Siete distribuciones (piramide, ancha, columna central, repartida, laterales, doble fila, embudo)
    y un motor de aspecto (cristal / dividido / contorno, color, bordes y sombras por icono o del bloque).
    Con "mover cada fila por separado" cada grupo vuelve a tener su propia posicion.

    Listas por personaje y especializacion (doble talento); los hechizos no aprendidos se ocultan solos.
    Cada hechizo se guarda por nombre: se muestra una vez, en su rango mas alto.
]]
local C = Centinela_UI.Piezas
local CreateFrame, GetSpellInfo, GetSpellTexture, GetSpellName, GetSpellCooldown = C.API.CreateFrame, C.API.GetSpellInfo, C.API.GetSpellTexture, C.API.GetSpellName, C.API.GetSpellCooldown
local GetItemCooldown, GetItemInfo, UnitAura, GetActiveTalentGroup = C.API.GetItemCooldown, C.API.GetItemInfo, C.API.UnitAura, C.API.GetActiveTalentGroup
local L = C.L

local M = { anchors = {}, icons = {}, entries = {} }
C.CDM = M
M.GROUPS = { "essential", "utility", "items", "buffs", "procs", "debuffs" }
M.AURA = { buffs = true, procs = true, debuffs = true }
M.ITEMS = { items = true }

local function db() return C.db.cdm end

-------------------------------------------------------------------------------
-- Distribuciones (iconos por fila de cada grupo)
-------------------------------------------------------------------------------
M.PRESETS = {
    pyramid = { across = { essential = 6, utility = 5, buffs = 4, debuffs = 3 } },
    wide    = { across = { essential = 8, utility = 8, buffs = 8, debuffs = 8 } },
    centre  = { across = { essential = 6, utility = 6, buffs = 6, debuffs = 6 } },
    even    = { across = { essential = 6, utility = 6, buffs = 6, debuffs = 6 }, justify = true },
    sides   = { across = { essential = 6, utility = 2, buffs = 4, debuffs = 3 }, sides = true },
    twin    = { across = { essential = 4, utility = 6, buffs = 6, debuffs = 6 } },
    funnel  = { across = { essential = 3, utility = 4, buffs = 5, debuffs = 6 } },
}
-- (2.5.4) Distribuciones nuevas. "order" = orden de las filas de arriba abajo ("bars" = recursos + lanzamiento).
-- Sin "order" se usa el de siempre: cooldowns, barras, utilidad, objetos, beneficios, procs, perjuicios.
local function P(e, u, i, b, pr, d, extra)
    local t = { across = { essential = e, utility = u, items = i, buffs = b, procs = pr, debuffs = d } }
    for k, v in pairs(extra or {}) do t[k] = v end
    return t
end
M.DEFAULT_ORDER = { "essential", "bars", "utility", "items", "buffs", "procs", "debuffs" }
M.PRESETS.compact    = P(8, 8, 8, 8, 8, 8)
M.PRESETS.panorama   = P(10, 10, 10, 10, 10, 10)
M.PRESETS.tower      = P(4, 4, 4, 4, 4, 4)
M.PRESETS.slim       = P(5, 5, 5, 5, 5, 5)
M.PRESETS.diamond    = P(4, 6, 8, 6, 4, 3)
M.PRESETS.hourglass  = P(8, 5, 3, 3, 5, 8)
M.PRESETS.wave       = P(6, 4, 6, 4, 6, 4)
M.PRESETS.stairs     = P(8, 7, 6, 5, 4, 3)
M.PRESETS.barstop    = P(6, 6, 6, 6, 6, 6, { order = { "bars", "essential", "utility", "items", "buffs", "procs", "debuffs" } })
M.PRESETS.barsbottom = P(6, 6, 6, 6, 6, 6, { order = { "debuffs", "procs", "buffs", "items", "utility", "essential", "bars" } })
M.PRESETS.aurastop   = P(6, 6, 5, 6, 6, 5, { order = { "buffs", "procs", "debuffs", "essential", "bars", "utility", "items" } })
M.PRESETS.midbars    = P(6, 6, 6, 6, 6, 6, { order = { "essential", "utility", "bars", "items", "buffs", "procs", "debuffs" } })
M.PRESETS.tank       = P(6, 6, 5, 6, 5, 8, { order = { "debuffs", "essential", "bars", "utility", "buffs", "items", "procs" } })
M.PRESETS.healer     = P(5, 6, 5, 6, 5, 5, { order = { "bars", "utility", "essential", "buffs", "procs", "items", "debuffs" } })
M.PRESETS.caster     = P(7, 6, 5, 6, 6, 5, { order = { "essential", "bars", "procs", "buffs", "utility", "items", "debuffs" } })
M.PRESETS.melee      = P(7, 6, 5, 6, 6, 5, { order = { "procs", "buffs", "essential", "bars", "utility", "debuffs", "items" } })
M.PRESETS.pvp        = P(6, 7, 5, 6, 5, 7, { order = { "debuffs", "essential", "utility", "bars", "buffs", "procs", "items" } })
M.PRESETS.focus      = P(5, 8, 8, 8, 8, 5, { order = { "essential", "debuffs", "bars", "utility", "items", "buffs", "procs" } })
M.PRESETS.sidewide   = P(8, 2, 6, 6, 6, 6, { sides = true })
M.PRESETS.sideauras  = P(6, 2, 6, 6, 6, 4, { sides = true, order = { "buffs", "procs", "essential", "bars", "items", "debuffs" } })
M.PRESETS.spread     = P(8, 8, 8, 8, 8, 8, { justify = true })
M.PRESET_ORDER = { "pyramid", "wide", "centre", "even", "sides", "twin", "funnel",
                   "compact", "panorama", "tower", "slim", "diamond", "hourglass", "wave", "stairs",
                   "barstop", "barsbottom", "aurastop", "midbars", "tank", "healer", "caster", "melee", "pvp", "focus",
                   "sidewide", "sideauras", "spread" }
-- (1.7) las filas de objetos y procs usan el mismo ancho que la de beneficios
for _, p in pairs(M.PRESETS) do
    p.across.items = p.across.items or p.across.buffs
    p.across.procs = p.across.procs or p.across.buffs
end

-- Colores de aspecto
M.SWATCHES = {
    skin = { 0, 0.78, 1 },          -- (2.5.1) cian de Centinela (Core/Skin.lua)
    orange = { 1, 0.5, 0.15 }, grey = { 0.45, 0.47, 0.5 }, blue = { 0.25, 0.55, 1 },
    green = { 0.35, 0.8, 0.35 }, purple = { 0.65, 0.45, 1 },
}
M.SWATCH_ORDER = { "skin", "orange", "grey", "blue", "green", "purple" }

function M.ColorOf(v, default)
    if type(v) == "table" then return v end
    return M.SWATCHES[v or ""] or default
end

-------------------------------------------------------------------------------
-- (2.5.2) Frascos y comida: dos iconos especiales de la fila de beneficios.
--   flask: cualquier frasco de WotLK; si no hay frasco, un elixir de batalla + uno de guardian tambien vale.
--   food:  "Bien alimentado" (o "Comida" mientras se come).
-- Si faltan, el icono se queda a la vista y en rojo (aunque la fila oculte lo inactivo).
-------------------------------------------------------------------------------
M.CONSUMABLES = {
    flask = { icon = C.Consumables.flasks[1], flasks = C.Consumables.flasks, battle = C.Consumables.battle, guardian = C.Consumables.guardian },
    food = { icon = GetSpellInfo(57399) and 57399 or 433, food = { 57399, 57079, 57111, 57325, 57327, 57329, 57332, 57334, 57356, 57358, 57360, 57363, 57365,
                                    57367, 57371, 57373, 59230, 65247, 66623, 43722, 19705, 33254, 87545, 104272 },
             eating = { 433, 430, 45548, 57073 } },
}
local consumNames
local function ConsumNames()
    if consumNames then return consumNames end
    consumNames = {}
    for kind, def in pairs(M.CONSUMABLES) do
        local sets = {}
        for k, list in pairs(def) do
            if type(list) == "table" then
                sets[k] = {}
                for _, id in ipairs(list) do local n = GetSpellInfo(id); if n then sets[k][n] = true end end
            end
        end
        consumNames[kind] = sets
    end
    return consumNames
end

-- Devuelve nombre, icono, duracion, expiracion del consumible activo (o nil si falta)
function M.FindConsumable(kind)
    local sets = ConsumNames()[kind]
    if not sets then return nil end
    local battle, guardian, eating
    for i = 1, 40 do
        local name, _, icon, _, _, duration, expires = UnitAura("player", i, "HELPFUL")
        if not name then break end
        if kind == "flask" then
            if sets.flasks[name] then return name, icon, duration, expires end
            if sets.battle[name] then battle = { name, icon, duration, expires } end
            if sets.guardian[name] then guardian = { name, icon, duration, expires } end
        else
            if sets.food[name] then return name, icon, duration, expires end
            if sets.eating[name] then eating = { name, icon, duration, expires } end
        end
    end
    if battle and guardian then
        -- el que antes se acaba manda
        local e = (battle[4] or 0) < (guardian[4] or 0) and battle or guardian
        return e[1], e[2], e[3], e[4]
    end
    if eating then return eating[1], eating[2], eating[3], eating[4], true end
    return nil
end

-------------------------------------------------------------------------------
-- Listas
-------------------------------------------------------------------------------
function M:CharKey() return (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "?") end
function M:Spec() return (GetActiveTalentGroup and GetActiveTalentGroup()) or 1 end

-- Los perjuicios tuyos en el objetivo van a su propia fila
local function IsDebuffEntry(e) return e.unit == "target" and e.harmful end

-- Procs por defecto: los de la clase y los comunes (un nombre, una sola vez). skip = nombres que ya estan en otra fila
function M:DefaultProcs(skip)
    local _, cls = UnitClass("player")
    local out, seen = {}, {}
    for _, src in ipairs({ C.ClassProcs and C.ClassProcs[cls or ""] or {}, C.CommonProcs or {} }) do
        for _, id in ipairs(src) do
            local name = GetSpellInfo(id)
            if name and not seen[name] and not (skip and skip[name]) then
                seen[name] = true
                out[#out + 1] = { id = id }
            end
        end
    end
    return out
end

function M:DefaultItems()
    local out = {}
    for _, slot in ipairs(C.ItemSlotDefaults or { 13, 14 }) do out[#out + 1] = { slot = slot } end
    return out
end

function M:DefaultLists()
    local _, cls = UnitClass("player")
    local def = C.ClassCDM[cls or ""] or {}
    local out = { essential = {}, utility = {}, buffs = {}, debuffs = {}, items = M:DefaultItems(), procs = M:DefaultProcs() }
    local isProc = {}
    for _, e in ipairs(out.procs) do isProc[GetSpellInfo(e.id) or ""] = true end
    for _, g in ipairs({ "essential", "utility", "buffs" }) do
        for _, v in ipairs(def[g] or {}) do
            local e = type(v) == "table" and C.CopyDefaults(v, {}) or { id = v }
            local dest = (g == "buffs" and IsDebuffEntry(e)) and "debuffs" or g
            -- los procs van a su propia fila, no a la de beneficios
            if not (dest == "buffs" and isProc[GetSpellInfo(e.id or 0) or ""]) then
                out[dest][#out[dest] + 1] = e
            end
        end
    end
    return out
end

-- (3.5) Los datos por defecto cambian con la expansion y con la version de Centinela. Se recuerda lo que ya se ofrecio:
-- lo nuevo se anade, lo que este cliente ya no tiene se quita, y lo que tu cambiaste a mano se respeta.
local GROUP_KEYS = { "essential", "utility", "buffs", "debuffs", "procs" }
local function UpdateLists(cd, spec, lists)
    cd.data, cd.offered = cd.data or {}, cd.offered or {}
    local stamp = C.API.toc .. "/" .. C.version
    if cd.data[spec] == stamp then return end
    cd.data[spec] = stamp
    local old, new = cd.offered[spec], {}
    local defaults = M:DefaultLists()
    for _, g in ipairs(GROUP_KEYS) do
        local have = {}
        for i = #lists[g], 1, -1 do
            local e = lists[g][i]
            -- solo lo que puso Centinela: lo escrito a mano (por nombre) no se toca
            if e.id and not e.slot and not e.item and not GetSpellInfo(e.id) then table.remove(lists[g], i)
            else have[M.EntryName(e) or ""] = true end
        end
        for _, e in ipairs(defaults[g]) do
            new[g .. e.id] = true
            local name = M.EntryName(e)
            if old and not old[g .. e.id] and name and not have[name] then
                have[name] = true
                lists[g][#lists[g] + 1] = e
            end
        end
    end
    cd.offered[spec] = new
end

-- Lista editable del personaje y especializacion actuales (la crea con los valores de la clase)
function M:GetLists(spec)
    local chars = db().chars
    local key = M:CharKey()
    chars[key] = chars[key] or {}
    spec = spec or M:Spec()
    local lists = chars[key][spec]
    if not lists then
        lists = M:DefaultLists()
        chars[key][spec] = lists
    end
    if not lists.debuffs then -- listas de la 1.2/1.3: separar los perjuicios del objetivo
        lists.debuffs = {}
        for i = #lists.buffs, 1, -1 do
            if IsDebuffEntry(lists.buffs[i]) then table.insert(lists.debuffs, 1, table.remove(lists.buffs, i)) end
        end
    end
    if not lists.items then lists.items = M:DefaultItems() end
    -- (2.5.2) frascos y comida: se anaden una vez a la fila de beneficios (se pueden quitar como cualquier otro)
    local cd = chars[key]
    cd.consumables = cd.consumables or {}
    if not cd.consumables[spec] then
        cd.consumables[spec] = true
        local have = {}
        for _, e in ipairs(lists.buffs) do if e.consumable then have[e.consumable] = true end end
        for _, kind in ipairs({ "flask", "food" }) do
            if not have[kind] then lists.buffs[#lists.buffs + 1] = { consumable = kind } end
        end
    end
    if not lists.procs then -- listas anteriores a la 1.7: los procs que ya tenias en beneficios se quedan alli
        local have = {}
        for _, e in ipairs(lists.buffs) do have[M.EntryName(e) or ""] = true end
        lists.procs = M:DefaultProcs(have)
    end
    UpdateLists(cd, spec, lists)
    return lists
end

function M:GetList(group) return M:GetLists()[group] end

function M.EntryName(e)
    if e.consumable then return L["CDM_CONSUM_" .. e.consumable] end
    if e.slot then return L["CDM_SLOT_" .. e.slot] end
    if e.item then return (GetItemInfo(e.item)) or ("item:" .. e.item) end
    if e.id then
        local n = GetSpellInfo(e.id)
        if n then return n end
    end
    return e.name
end

function M.EntryIcon(e)
    if e.consumable then
        local def = M.CONSUMABLES[e.consumable]
        return (def and select(3, GetSpellInfo(def.icon))) or "Interface\\Icons\\INV_Alchemy_EndlessFlask_06"
    end
    if e.slot then return GetInventoryItemTexture("player", e.slot) or "Interface\\Icons\\INV_Jewelry_Talisman_07" end
    if e.item then return (C.API.GetItemIcon and C.API.GetItemIcon(e.item)) or "Interface\\Icons\\INV_Misc_QuestionMark" end
    local _, _, icon = GetSpellInfo(e.id or e.name or "")
    if not icon and e.name then icon = GetSpellTexture and GetSpellTexture(e.name) end
    return icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- Un hechizo esta "aprendido" si el libro de hechizos lo encuentra por nombre
function M.IsKnown(e, group)
    if M.AURA[group] or e.slot or e.item then return true end
    local n = M.EntryName(e)
    return n and GetSpellInfo(n) ~= nil
end

-- Texto escrito por el usuario (nombre o ID) -> entrada, o nil si no existe
function M.ParseSpell(text)
    text = strtrim(text or "")
    if text == "" then return nil end
    local id = tonumber(text:match("^#?(%d+)$"))
    if id then
        if GetSpellInfo(id) then return { id = id } end
        return nil
    end
    -- en 3.3.5 GetSpellInfo(nombre) no devuelve el ID: se guarda por nombre (vale para cualquier rango)
    local name = GetSpellInfo(text)
    return { name = name or text }
end

function M:FindEntry(group, name)
    for i, e in ipairs(M:GetList(group)) do
        if M.EntryName(e) == name then return i end
    end
end

function M:AddEntry(group, entry)
    if not entry then return false end
    local list = M:GetList(group)
    local name = M.EntryName(entry)
    if not name then return false end
    for _, e in ipairs(list) do
        if M.EntryName(e) == name and (e.unit or "player") == (entry.unit or "player") then return false end
    end
    if group == "debuffs" then entry.unit = entry.unit or "target"; if entry.harmful == nil then entry.harmful = true end end
    list[#list + 1] = entry
    M:Refresh()
    return true
end

function M:RemoveEntry(group, index)
    table.remove(M:GetList(group), index)
    M:Refresh()
end

function M:MoveEntry(group, index, delta)
    local list = M:GetList(group)
    local j = index + delta
    if j < 1 or j > #list then return end
    list[index], list[j] = list[j], list[index]
    M:Refresh()
end

function M:ResetLists()
    local chars = db().chars
    local key = M:CharKey()
    chars[key] = chars[key] or {}
    chars[key][M:Spec()] = M:DefaultLists()
    M:Refresh()
end

function M:CopyOtherSpec()
    local spec = M:Spec()
    local other = M:GetLists(spec == 1 and 2 or 1)
    db().chars[M:CharKey()][spec] = C.CopyDefaults(other, {})
    M:Refresh()
end

-- Texto escrito por el usuario (ID de objeto, enlace o nombre de un objeto ya visto) -> entrada de objeto
function M.ParseItem(text)
    text = strtrim(text or "")
    if text == "" then return nil end
    local id = tonumber(text:match("item:(%d+)")) or tonumber(text:match("^#?(%d+)$"))
    if not id then
        local _, link = GetItemInfo(text)
        id = link and tonumber(link:match("item:(%d+)"))
    end
    if id and id > 0 then return { item = id } end
    return nil
end

-- Hechizos del libro (no pasivos), ordenados por nombre
function M:SpellbookItems()
    local list, seen = {}, {}
    local i = 1
    while i <= 1000 do
        local name = GetSpellName(i, "spell")
        if not name then break end
        if not seen[name] and not (IsPassiveSpell and IsPassiveSpell(i, "spell")) then
            seen[name] = true
            list[#list + 1] = { value = name, text = name }
        end
        i = i + 1
    end
    table.sort(list, function(a, b) return a.text < b.text end)
    return list
end

-- Hechizos sugeridos para la clase en un grupo (aprendidos), para la lista de "anadir"
function M:SuggestedFor(group)
    local _, cls = UnitClass("player")
    local def = C.ClassCDM[cls or ""] or {}
    local src = (group == "debuffs") and def.buffs or def[group]
    local out, seen = {}, {}
    -- (2.5.2) frascos y comida siempre sugeridos en la fila de beneficios
    if group == "buffs" then
        for _, kind in ipairs({ "flask", "food" }) do
            local e = { consumable = kind }
            local name = M.EntryName(e)
            seen[name] = true
            out[#out + 1] = { name = name, icon = M.EntryIcon(e), entry = e }
        end
    end
    if group == "procs" then
        for _, e in ipairs(M:DefaultProcs()) do
            out[#out + 1] = { name = M.EntryName(e), icon = M.EntryIcon(e), entry = e }
        end
        return out
    elseif group == "items" then
        for _, sl in ipairs(C.ItemSlots or {}) do
            local e = { slot = sl.slot }
            out[#out + 1] = { name = M.EntryName(e), icon = M.EntryIcon(e), entry = e }
        end
        for _, id in ipairs(C.ItemSuggestions or {}) do
            local e = { item = id }
            if GetItemInfo(id) then out[#out + 1] = { name = M.EntryName(e), icon = M.EntryIcon(e), entry = e } end
        end
        return out
    end
    for _, v in ipairs(src or {}) do
        local e = type(v) == "table" and v or { id = v }
        local isDebuff = IsDebuffEntry(e)
        if (group == "debuffs") == isDebuff or not M.AURA[group] then
            local name = M.EntryName(e)
            if name and not seen[name] and M.IsKnown(e, group) then
                seen[name] = true
                out[#out + 1] = { name = name, icon = M.EntryIcon(e), entry = e }
            end
        end
    end
    return out
end

-------------------------------------------------------------------------------
-- Aspecto (lo usan iconos, barras de recursos y barra de lanzamiento)
-------------------------------------------------------------------------------
local WHITE = "Interface\\Buttons\\WHITE8X8"

-- Aplica el diseno a una StatusBar (necesita b.bg y opcionalmente b.border)
function M.ApplyBarLook(b)
    local look = db().look
    if not b.sheen then
        b.sheen = b:CreateTexture(nil, "OVERLAY")
        b.sheen:SetTexture(WHITE)
        b.ticks = {}
        for i = 1, 4 do
            local t = b:CreateTexture(nil, "OVERLAY")
            C.SetColor(t, 0, 0, 0, 0.6)
            t:SetWidth(1)
            b.ticks[i] = t
        end
        b.shadow = b:CreateTexture(nil, "BACKGROUND")
        b.shadow:SetTexture(C.Media.ADDON_PATH .. "glow")
        b.shadow:SetVertexColor(0, 0, 0, 0.75)
    end
    local h = b:GetHeight()
    b.sheen:ClearAllPoints()
    b.sheen:SetPoint("TOPLEFT", 0, 0); b.sheen:SetPoint("TOPRIGHT", 0, 0)
    b.sheen:SetHeight(math.max(1, h / 2))
    if C.SetGradient then C.SetGradient(b.sheen, "VERTICAL", 1, 1, 1, 0.02, 1, 1, 1, 0.28) end
    if look.design == "glass" then b.sheen:Show() else b.sheen:Hide() end
    for i, t in ipairs(b.ticks) do
        t:ClearAllPoints()
        t:SetPoint("TOP", b, "TOPLEFT", b:GetWidth() * i / 5, 0)
        t:SetPoint("BOTTOM", b, "BOTTOMLEFT", b:GetWidth() * i / 5, 0)
        if look.design == "split" then t:Show() else t:Hide() end
    end
    if b.border then
        if look.border == "each" or look.design == "outline" then
            b.border:Show()
            local c = look.design == "outline" and M.ColorOf(look.accent, M.SWATCHES.blue) or { 0, 0, 0 }
            b.border:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        else
            b.border:Hide()
        end
    end
    if look.design == "outline" and b.bg then b.bg:SetVertexColor(0, 0, 0, 0.15) end
    b.shadow:ClearAllPoints()
    b.shadow:SetPoint("TOPLEFT", -6, 6); b.shadow:SetPoint("BOTTOMRIGHT", 6, -6)
    if look.shadow == "each" then b.shadow:Show() else b.shadow:Hide() end
end

-------------------------------------------------------------------------------
-- Iconos
-------------------------------------------------------------------------------
local function NewIcon(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f.shadow = f:CreateTexture(nil, "BACKGROUND")
    f.shadow:SetTexture(C.Media.ADDON_PATH .. "glow")
    f.shadow:SetVertexColor(0, 0, 0, 0.8)
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f.sheen = f:CreateTexture(nil, "OVERLAY")
    f.sheen:SetTexture(WHITE)
    f.cd = CreateFrame("Cooldown", nil, f)
    f.over = CreateFrame("Frame", nil, f)
    f.over:SetAllPoints()
    f.over:SetFrameLevel(f.cd:GetFrameLevel() + 2)
    f.glow = f.over:CreateTexture(nil, "BACKGROUND")
    f.glow:SetTexture(C.Media.ADDON_PATH .. "glow")
    f.glow:SetBlendMode("ADD")
    f.glow:Hide()
    f.text = f.over:CreateFontString(nil, "OVERLAY")
    f.text:SetPoint("CENTER", 0, 0)
    f.count = f.over:CreateFontString(nil, "OVERLAY")
    f.count:SetPoint("BOTTOMRIGHT", -2, 2)
    return f
end

-- (2.3) Aspecto propio de cada fila (estilo WeakAuras): si s.own esta encendido, la fila usa sus ajustes de
-- borde, recorte, textos, barrido, brillo, brillo de cristal y sombra en vez del aspecto general del bloque.
M.ROW_LOOK = {
    own = false, border = "inherit", borderSize = 1, borderColor = { 0, 0, 0 }, borderClass = false, bgAlpha = 0.6,
    zoom = 0.08, sheen = "inherit", shadow = "inherit",
    textPos = "CENTER", textX = 0, textY = 0, textColor = { 1, 1, 1 }, textOutline = "OUTLINE", textFont = "",
    countPos = "BOTTOMRIGHT", countScale = 0.32, countColor = { 1, 1, 1 },
    swipe = true, swipeReverse = false, swipeAlpha = 0.8, inactiveAlpha = 0.35, rowAlpha = 1,
    glowColor = { 1, 0.85, 0.3 }, glowStyle = "pulse", glowSize = 0.35,
}
function M.RowValue(s, key)
    if s.own and s[key] ~= nil then return s[key] end
    return M.ROW_LOOK[key]
end

local function StyleIcon(f, size, s)
    local d = db()
    local look = d.look
    local own = s.own
    local function R(k) return M.RowValue(s, k) end
    f:SetWidth(size); f:SetHeight(size)
    local border = (own and R("border") ~= "inherit") and R("border") or nil
    local hasBorder
    if border then hasBorder = border == "pixel" else hasBorder = (look.border == "each" or look.design == "outline") end
    local inset = hasBorder and ((own and border) and R("borderSize") or 1) or 0
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = math.max(1, inset) })
    f.tex:ClearAllPoints()
    f.tex:SetPoint("TOPLEFT", inset, -inset); f.tex:SetPoint("BOTTOMRIGHT", -inset, inset)
    local z = own and R("zoom") or 0.08
    f.tex:SetTexCoord(z, 1 - z, z, 1 - z)
    f.cd:ClearAllPoints(); f.cd:SetAllPoints(f.tex)
    if border then
        local c = R("borderColor")
        if R("borderClass") then
            local cc = RAID_CLASS_COLORS[select(2, UnitClass("player")) or ""]
            if cc then c = { cc.r, cc.g, cc.b } end
        end
        f:SetBackdropColor(0, 0, 0, R("bgAlpha"))
        f:SetBackdropBorderColor(c[1], c[2], c[3], hasBorder and 1 or 0)
    elseif look.design == "outline" then
        local c = M.ColorOf(look.accent, M.SWATCHES.blue)
        f:SetBackdropColor(0, 0, 0, 0.2); f:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    elseif look.border == "each" then
        f:SetBackdropColor(0, 0, 0, 0.6); f:SetBackdropBorderColor(0, 0, 0, 1)
    else
        f:SetBackdropColor(0, 0, 0, 0); f:SetBackdropBorderColor(0, 0, 0, 0)
    end
    f.sheen:ClearAllPoints()
    f.sheen:SetPoint("TOPLEFT", f.tex, "TOPLEFT"); f.sheen:SetPoint("TOPRIGHT", f.tex, "TOPRIGHT")
    f.sheen:SetHeight(size / 2)
    if C.SetGradient then C.SetGradient(f.sheen, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.22) end
    local sheen = look.design == "glass"
    if own and R("sheen") ~= "inherit" then sheen = R("sheen") == "on" end
    if sheen then f.sheen:Show() else f.sheen:Hide() end
    f.shadow:ClearAllPoints()
    f.shadow:SetPoint("TOPLEFT", -size * 0.18, size * 0.18); f.shadow:SetPoint("BOTTOMRIGHT", size * 0.18, -size * 0.18)
    local shadow = look.shadow == "each"
    if own and R("shadow") ~= "inherit" then shadow = R("shadow") == "on" end
    if shadow then f.shadow:Show() else f.shadow:Hide() end
    local gs = own and R("glowSize") or 0.35
    f.glow:ClearAllPoints()
    f.glow:SetPoint("TOPLEFT", -size * gs, size * gs)
    f.glow:SetPoint("BOTTOMRIGHT", size * gs, -size * gs)
    local gc = R("glowColor")
    f.glow:SetVertexColor(gc[1], gc[2], gc[3], 1)
    local font = (own and R("textFont") ~= "" and R("textFont")) or d.font
    local outline = own and R("textOutline") or d.outline or "OUTLINE"
    C.Media:Style(f.text, d, math.max(8, math.floor(size * s.textScale)), outline, font)
    f.text:ClearAllPoints()
    f.text:SetPoint(own and R("textPos") or "CENTER", own and R("textX") or 0, own and R("textY") or 0)
    local tc = R("textColor")
    f.text:SetTextColor(tc[1], tc[2], tc[3])
    C.Media:Style(f.count, d, math.max(8, math.floor(size * (own and R("countScale") or 0.32))), outline, font)
    f.count:ClearAllPoints()
    local cp = own and R("countPos") or "BOTTOMRIGHT"
    f.count:SetPoint(cp, cp:find("RIGHT") and -2 or (cp:find("LEFT") and 2 or 0), cp:find("BOTTOM") and 2 or (cp:find("TOP") and -2 or 0))
    local cc = R("countColor")
    f.count:SetTextColor(cc[1], cc[2], cc[3])
    -- OmniCC y similares respetan esta marca: evita el numero repetido
    f.cd.noCooldownCount = s.showText and true or nil
    if f.cd.SetReverse then f.cd:SetReverse((own and R("swipeReverse")) and true or false) end
    f.cd:SetAlpha(own and (R("swipe") and R("swipeAlpha") or 0) or 1)
    f.styledSize = size
end

-------------------------------------------------------------------------------
-- Tamanos
-------------------------------------------------------------------------------
-- Distribucion actual; "iconos extra por fila" (1.6) ensancha todas las filas para que quepan mas habilidades
local presetCache = {}

-------------------------------------------------------------------------------
-- (2.5.4) Distribuciones personalizadas: C.db.cdm.customLayouts[n] = { name, across = {...}, order = {...}, sides, justify }
-- Su clave es "custom:n". Se eligen igual que las de serie y se editan en el gestor de reutilizaciones.
-------------------------------------------------------------------------------
M.ROW_KEYS = { "essential", "utility", "items", "buffs", "procs", "debuffs" }

function M:CustomLayouts()
    db().customLayouts = db().customLayouts or {}
    return db().customLayouts
end

function M:IsCustom(key) return type(key) == "string" and key:sub(1, 7) == "custom:" end

-- Definicion de una distribucion (de serie o personalizada)
function M:GetPresetDef(key)
    if M:IsCustom(key) then
        local c = M:CustomLayouts()[tonumber(key:sub(8)) or 0]
        if c then return c end
        return nil
    end
    return M.PRESETS[key]
end

function M:PresetName(key)
    if M:IsCustom(key) then
        local c = M:GetPresetDef(key)
        return c and c.name or "?"
    end
    return L["CDMW_PRESET_" .. key]
end

-- Todas las claves en orden: las de serie y luego las personalizadas
function M:AllPresetKeys()
    local out = {}
    for _, k in ipairs(M.PRESET_ORDER) do out[#out + 1] = k end
    local list = M:CustomLayouts()
    for i in ipairs(list) do out[#out + 1] = "custom:" .. i end
    return out
end

-- Copia editable de una distribucion (para el editor)
function M:CopyPreset(key)
    local p = M:GetPresetDef(key) or M.PRESETS.pyramid
    local c = { across = {}, order = {}, sides = p.sides and true or false, justify = p.justify and true or false }
    for _, g in ipairs(M.ROW_KEYS) do c.across[g] = p.across[g] or 6 end
    for _, g in ipairs(p.order or M.DEFAULT_ORDER) do c.order[#c.order + 1] = g end
    -- toda distribucion tiene todas las filas en el orden (las de serie con "laterales" no traen utilidad)
    local seen = {}
    for _, g in ipairs(c.order) do seen[g] = true end
    for _, g in ipairs(M.DEFAULT_ORDER) do if not seen[g] then c.order[#c.order + 1] = g end end
    return c
end

-- Guarda una distribucion personalizada (index = nil -> nueva). Devuelve su clave
function M:SaveCustom(index, data)
    local list = M:CustomLayouts()
    index = index or (#list + 1)
    list[index] = data
    wipe(presetCache)
    return "custom:" .. index
end

function M:DeleteCustom(index)
    local list = M:CustomLayouts()
    if not list[index] then return end
    table.remove(list, index)
    wipe(presetCache)
    local cur = db().layout
    if M:IsCustom(cur) then
        local n = tonumber(cur:sub(8)) or 0
        if n == index then db().layout = "pyramid" elseif n > index then db().layout = "custom:" .. (n - 1) end
    end
end

function M:Preset()
    local base = M:GetPresetDef(db().layout) or M.PRESETS.pyramid
    local extra = db().extraAcross or 0
    if extra <= 0 then return base end
    local key = (db().layout or "pyramid") .. ":" .. extra
    local p = presetCache[key]
    if not p then
        p = { across = {}, sides = base.sides, justify = base.justify, order = base.order }
        for g, n in pairs(base.across) do p.across[g] = n + ((base.sides and g == "utility") and 0 or extra) end
        presetCache[key] = p
    end
    return p
end

-- Tamano de icono en modo unido: todas las filas comparten tamano (el de la fila mas ancha)
function M:IconSize(g)
    local d = db()
    if not d.attached then return d.groups[g].size end
    local p = M:Preset()
    local maxA = 1
    for k, a in pairs(p.across) do if not (p.sides and k == "utility") then maxA = math.max(maxA, a) end end
    local size = math.floor((d.width - (maxA - 1) * d.iconSpacing) / maxA)
    if p.sides and g == "utility" then size = math.floor(size * 0.85) end
    return math.max(12, size)
end

-------------------------------------------------------------------------------
-- Construccion de grupos
-------------------------------------------------------------------------------
function M:Refresh()
    if not M.ready then return end
    for _, g in ipairs(M.GROUPS) do
        local list = M:GetList(g)
        local entries = {}
        for _, e in ipairs(list) do
            if M.EntryName(e) and M.IsKnown(e, g) then
                local unit = e.unit or (g == "debuffs" and "target" or "player")
                local harmful = e.harmful or (g == "debuffs" and e.harmful == nil)
                -- los procs valen los lance quien los lance (Ansia de sangre, Infusion de poder...)
                local any = e.any or g == "procs"
                entries[#entries + 1] = { e = e, name = M.EntryName(e), icon = M.EntryIcon(e), unit = unit, consumable = e.consumable,
                                          filter = (harmful and "HARMFUL" or "HELPFUL") .. (any and "" or "|PLAYER") }
            end
        end
        M.entries[g] = entries
        local pool = M.icons[g]
        local s = db().groups[g]
        local size = M:IconSize(g)
        for i = 1, #entries do
            pool[i] = pool[i] or NewIcon(M.anchors[g])
            StyleIcon(pool[i], size, s)
            pool[i].tex:SetTexture(entries[i].icon)
        end
        for i = #entries + 1, #pool do pool[i]:Hide() end
    end
    if C.Resource and C.Resource.ApplySettings then C.Resource:ApplySettings() end
    M:StyleCastbar()
    M:Update(true)
end

-- Fila de iconos centrada (o repartida) en "parent", con "across" por fila. Devuelve el alto ocupado.
local function PlaceRow(visible, parent, point, y, size, across, sp, justify, width, up)
    local n = #visible
    if n == 0 then return 0 end
    across = math.max(1, across)
    local rows = math.ceil(n / across)
    for i, f in ipairs(visible) do
        local row = math.floor((i - 1) / across)
        local col = (i - 1) % across
        local inRow = math.min(across, n - row * across)
        local gap = sp
        if justify and inRow > 1 and width then gap = math.max(sp, (width - inRow * size) / (inRow - 1)) end
        local rowW = inRow * size + (inRow - 1) * gap
        local x = -rowW / 2 + col * (size + gap) + size / 2
        local yy = y + (up and 1 or -1) * (row * (size + sp) + size / 2)
        f:ClearAllPoints()
        f:SetPoint("CENTER", parent, point, x, yy)
        f:Show()
    end
    return rows * size + (rows - 1) * sp
end

-- Modo separado: cada grupo en su ancla
local function LayoutDetached(g, visible)
    local s = db().groups[g]
    local anchor = M.anchors[g]
    local size = s.size
    local h = PlaceRow(visible, anchor, s.growUp and "BOTTOM" or "TOP", 0, size, s.perRow, s.spacing, false, nil, s.growUp)
    anchor:SetWidth(math.max(size, math.min(s.perRow, #visible) * (size + s.spacing) - s.spacing))
    anchor:SetHeight(math.max(size, h))
end

-- Modo unido: todo el bloque, de arriba abajo
function M:LayoutStack(visibleByGroup)
    local d = db()
    local stack = M.stack
    local p = M:Preset()
    local width, sp, rsp = d.width, d.iconSpacing, d.rowSpacing
    local y = 0
    M.rowTop = M.rowTop or {}
    wipe(M.rowTop)
    local function Icons(g)
        if not d.groups[g].enabled then return end
        local vis = visibleByGroup[g]
        M.rowTop[g] = y
        local h = PlaceRow(vis, stack, "TOP", -y, M:IconSize(g), p.across[g], sp, p.justify, width, false)
        if h > 0 then y = y + h + rsp end
    end
    local barsTop, barsBottom = 0, 0
    local function Bars()
        barsTop = y
        if d.showResource and C.Resource and C.Resource.Attach then
            M.rowTop.resource = y
            local h = C.Resource:Attach(stack, y, width)
            if h > 0 then y = y + h + rsp end
        elseif C.Resource and C.Resource.Attach then
            C.Resource:Attach(nil)
        end
        if d.castbar.enabled and (d.castbar.reserve or M.castbar:IsShown()) then
            M.castbar:ClearAllPoints()
            local iconW = d.castbar.showIcon and (d.castbar.height + 2) or 0
            M.rowTop.castbar = y
            M.castbar:SetPoint("TOPLEFT", stack, "TOP", -width / 2 + iconW, -y)
            M.castbar:SetWidth(width - iconW)
            y = y + d.castbar.height + rsp
        end
        barsBottom = y
    end
    local order = p.order or M.DEFAULT_ORDER
    for _, g in ipairs(order) do
        if g == "bars" then
            Bars()
            if p.sides then
                -- utilidad en dos columnas a los lados de las barras
                local vis = visibleByGroup.utility
                local size = M:IconSize("utility")
                local half = math.ceil(#vis / 2)
                M.rowTop.utility = barsTop
                for i, f in ipairs(vis) do
                    local left = i <= half
                    local idx = left and (i - 1) or (i - half - 1)
                    local col = idx % 2
                    local row = math.floor(idx / 2)
                    local x = (left and -1 or 1) * (width / 2 + rsp + size / 2 + col * (size + sp))
                    f:ClearAllPoints()
                    f:SetPoint("CENTER", stack, "TOP", x, -(barsTop + row * (size + sp) + size / 2))
                    f:Show()
                end
                y = math.max(y, barsTop + math.ceil(half / 2) * (size + sp) + rsp)
            end
        elseif not (p.sides and g == "utility") then
            Icons(g)
        end
    end
    stack:SetWidth(width)
    stack:SetHeight(math.max(10, y - rsp))
    -- borde y sombra del bloque entero
    local look = d.look
    local extra = p.sides and (M:IconSize("utility") * 2 + sp + rsp) or 0
    for _, f in ipairs({ stack.border, stack.shadow }) do
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", stack, "TOPLEFT", -3 - extra, 3)
        f:SetPoint("BOTTOMRIGHT", stack, "BOTTOMRIGHT", 3 + extra, -3)
    end
    if look.border == "whole" then stack.border:Show() else stack.border:Hide() end
    if look.shadow == "whole" then stack.shadow:Show() else stack.shadow:Hide() end
    M.barsBottom = barsBottom
end

local function Remaining(sec)
    if sec >= 60 then return string.format("%dm", math.ceil(sec / 60)) end
    if sec < 3 then return string.format("%.1f", sec) end
    return tostring(math.floor(sec + 0.5))
end

local visibleCache = { essential = {}, utility = {}, items = {}, buffs = {}, procs = {}, debuffs = {} }
local lastSig = {}

-------------------------------------------------------------------------------
-- Objetos: abalorios y demas equipo (uso y proc con su reutilizacion interna) y consumibles
-------------------------------------------------------------------------------
local procNames, procState, seenUse = {}, {}, {}
local ALWAYS_SLOT

-- Nombres localizados de los beneficios que puede dar un objeto (sin repetidos)
local function ProcNames(id)
    local names = procNames[id]
    if names == nil then
        names = false
        local data = C.ItemProcs and C.ItemProcs[id]
        if data then
            names = {}
            local seen = {}
            for _, spell in ipairs(data.buffs) do
                local n = GetSpellInfo(spell)
                if n and not seen[n] then seen[n] = true; names[#names + 1] = n end
            end
            if #names == 0 then names = false end
        end
        procNames[id] = names
    end
    return names
end

-- Estado de una entrada de objeto. Devuelve nil si no hay nada que mostrar, o una tabla (reutilizada):
--   icon, active (proc activo: expires, duration, stacks), cdStart/cdDur (uso o reutilizacion interna), count
local itemInfo = {}
function M.ItemState(e, now)
    if not ALWAYS_SLOT then
        ALWAYS_SLOT = {}
        for _, sl in ipairs(C.ItemSlots or {}) do if sl.always then ALWAYS_SLOT[sl.slot] = true end end
    end
    local info = itemInfo
    info.icon, info.active, info.expires, info.duration, info.stacks = nil, false, nil, nil, nil
    info.cdStart, info.cdDur, info.count, info.passive = nil, nil, nil, false
    local id, start, dur, enable, link
    if e.slot then
        link = GetInventoryItemLink("player", e.slot)
        if not link then return nil end
        id = tonumber(link:match("item:(%d+)"))
        info.icon = GetInventoryItemTexture("player", e.slot)
        start, dur, enable = GetInventoryItemCooldown("player", e.slot)
    else
        id = e.item
        info.icon = C.API.GetItemIcon and C.API.GetItemIcon(id)
        info.count = C.API.GetItemCount and C.API.GetItemCount(id) or 0
        start, dur, enable = GetItemCooldown(id)
    end
    if not id then return nil end
    local onCD = (start and dur and start > 0 and dur > 1.5) and true or false
    -- proc
    local names = ProcNames(id)
    local st = procState[id]
    if names then
        for i = 1, #names do
            local name, _, _, count, _, duration, expires = UnitAura("player", names[i], nil, "HELPFUL")
            if name then
                info.active, info.duration, info.expires, info.stacks = true, duration, expires, count
                if duration and duration > 0 and expires then
                    if not st then st = {}; procState[id] = st end
                    st.procAt = expires - duration
                end
                break
            end
        end
        local icd = C.ItemProcs[id].icd or 0
        if not info.active and st and st.procAt and icd > 0 and now < st.procAt + icd then
            info.cdStart, info.cdDur = st.procAt, icd
        end
    end
    if onCD and not info.cdStart then info.cdStart, info.cdDur = start, dur end
    -- que se muestra
    if e.slot then
        if onCD then seenUse[link] = true end
        local usable = seenUse[link] or (C.API.GetItemSpell and C.API.GetItemSpell(link) ~= nil) or ((enable == 1 or enable == true) and onCD)
        if not (usable or names or ALWAYS_SLOT[e.slot]) then return nil end
        info.passive = not usable and not names
    elseif info.count <= 0 and not onCD then
        return nil
    end
    return info
end

function M.Previewing()
    return C.unlocked or (C.Options and C.Options:IsPreviewing("cdm")) or (M.window and M.window:IsShown()) or false
end

function M:Update(force)
    if not M.stack then return end
    local d = db()
    local inCombat = UnitAffectingCombat("player")
    local hidden = not d.enabled or not C.db.enabled or (UnitHasVehicleUI and UnitHasVehicleUI("player"))
    local previewing = M.Previewing()
    local alpha = (inCombat or previewing or (d.showWithTarget and UnitExists("target"))) and 1 or d.oocAlpha
    local now = GetTime()
    if hidden or alpha <= 0 then
        -- gestor apagado: la barra de recursos vuelve a su propia posicion
        if not d.enabled and C.Resource and C.Resource.Attach then C.Resource:Attach(nil) end
        M.stack:Hide()
        for _, g in ipairs(M.GROUPS) do M.anchors[g]:Hide() end
        return
    end
    M.stack:Show()
    M.stack:SetAlpha(alpha)
    M.stack:SetScale(d.scale)
    local changed = force
    for _, g in ipairs(M.GROUPS) do
        local s = d.groups[g]
        local anchor = M.anchors[g]
        local visible = visibleCache[g]
        wipe(visible)
        if not s.enabled then
            anchor:Hide()
        else
            anchor:Show()
            anchor:SetAlpha(d.attached and 1 or alpha)
            anchor:SetScale(d.attached and 1 or d.scale)
            local sig = ""
            for i, en in ipairs(M.entries[g] or {}) do
                local f = M.icons[g][i]
                local show = true
                if M.ITEMS[g] then
                    local info = M.ItemState(en.e, now)
                    if info then
                        if info.icon then f.tex:SetTexture(info.icon) end
                        f.tex:SetVertexColor(1, 1, 1)
                        f:SetAlpha(info.passive and 0.6 or 1)
                        if info.active then
                            f.tex:SetDesaturated(false)
                            if info.duration and info.duration > 0 and info.expires then
                                if f.cdStart ~= info.expires then f.cd:SetCooldown(info.expires - info.duration, info.duration); f.cdStart = info.expires end
                                f.cd:Show()
                                f.text:SetText(s.showText and Remaining(info.expires - now) or "")
                            else
                                f.cd:Hide(); f.cdStart = nil
                                f.text:SetText("")
                            end
                            f.count:SetText((info.stacks and info.stacks > 1) and info.stacks or "")
                            if s.glow then f.glow:Show() else f.glow:Hide() end
                        elseif info.cdStart then
                            if f.cdStart ~= info.cdStart or f.cdDur ~= info.cdDur then
                                f.cd:SetCooldown(info.cdStart, info.cdDur); f.cdStart, f.cdDur = info.cdStart, info.cdDur
                            end
                            f.cd:Show()
                            f.text:SetText(s.showText and Remaining(info.cdStart + info.cdDur - now) or "")
                            f.tex:SetDesaturated(s.desaturate and true or false)
                            f.count:SetText((info.count and info.count > 1) and info.count or "")
                            f.glow:Hide()
                        else
                            f.cd:Hide(); f.cdStart = nil
                            f.text:SetText("")
                            f.tex:SetDesaturated(false)
                            f.count:SetText((info.count and info.count > 1) and info.count or "")
                            f.glow:Hide()
                        end
                    elseif previewing then
                        f.tex:SetTexture(en.icon)
                        f.tex:SetDesaturated(true); f.tex:SetVertexColor(1, 1, 1)
                        f:SetAlpha(M.RowValue(s, "inactiveAlpha"))
                        f.cd:Hide(); f.cdStart = nil
                        f.text:SetText(""); f.count:SetText(""); f.glow:Hide()
                    else
                        show = false
                    end
                elseif en.consumable then
                    local name, icon, duration, expires, eating = M.FindConsumable(en.consumable)
                    f.count:SetText(""); f.glow:Hide()
                    if name then
                        f.tex:SetTexture(icon or en.icon)
                        f.tex:SetDesaturated(false)
                        -- poco tiempo: amarillo (menos de 5 min del frasco o 2 min de la comida)
                        local left = (expires and expires > 0) and (expires - now) or nil
                        local warnAt = en.consumable == "flask" and 300 or 120
                        if eating then f.tex:SetVertexColor(0.6, 0.85, 1)
                        elseif left and left < warnAt then f.tex:SetVertexColor(1, 0.85, 0.3)
                        else f.tex:SetVertexColor(1, 1, 1) end
                        f:SetAlpha(1)
                        if duration and duration > 0 and expires then
                            if f.cdStart ~= expires then f.cd:SetCooldown(expires - duration, duration); f.cdStart = expires end
                            f.cd:Show()
                            f.text:SetText(s.showText and Remaining(expires - now) or "")
                        else
                            f.cd:Hide(); f.cdStart = nil
                            f.text:SetText("")
                        end
                    else
                        -- falta: siempre a la vista y en rojo
                        f.tex:SetTexture(en.icon)
                        f.tex:SetDesaturated(true)
                        f.tex:SetVertexColor(1, 0.25, 0.25)
                        f:SetAlpha(1)
                        f.cd:Hide(); f.cdStart = nil
                        f.text:SetText("|cffff4444!|r")
                    end
                elseif M.AURA[g] then
                    local name, _, icon, count, _, duration, expires = UnitAura(en.unit, en.name, nil, en.filter)
                    if name then
                        if icon then f.tex:SetTexture(icon) end
                        f.tex:SetDesaturated(false)
                        f.tex:SetVertexColor(1, 1, 1)
                        f:SetAlpha(1)
                        if duration and duration > 0 and expires then
                            if f.cdStart ~= expires then f.cd:SetCooldown(expires - duration, duration); f.cdStart = expires end
                            f.cd:Show()
                            f.text:SetText(s.showText and Remaining(expires - now) or "")
                        else
                            f.cd:Hide(); f.cdStart = nil
                            f.text:SetText("")
                        end
                        f.count:SetText((count and count > 1) and count or "")
                        if s.glow then f.glow:Show() else f.glow:Hide() end
                    elseif s.showInactive or previewing then
                        f.tex:SetDesaturated(true)
                        f:SetAlpha(M.RowValue(s, "inactiveAlpha"))
                        f.cd:Hide(); f.cdStart = nil
                        f.text:SetText(""); f.count:SetText(""); f.glow:Hide()
                    else
                        show = false
                    end
                else
                    local start, dur = GetSpellCooldown(en.name)
                    local onCD = start and dur and start > 0 and dur > 1.5
                    if onCD then
                        if f.cdStart ~= start or f.cdDur ~= dur then f.cd:SetCooldown(start, dur); f.cdStart, f.cdDur = start, dur end
                        f.cd:Show()
                        f.text:SetText(s.showText and Remaining(start + dur - now) or "")
                        f.tex:SetDesaturated(s.desaturate and true or false)
                    else
                        if d.showGCD and start and dur and start > 0 and dur > 0 then
                            if f.cdStart ~= start then f.cd:SetCooldown(start, dur); f.cdStart, f.cdDur = start, dur end
                            f.cd:Show()
                        else
                            f.cd:Hide(); f.cdStart = nil
                        end
                        f.text:SetText("")
                        f.tex:SetDesaturated(false)
                    end
                    local usable, noMana = IsUsableSpell(en.name)
                    if noMana and d.manaColor then
                        f.tex:SetVertexColor(0.35, 0.45, 1)
                    elseif d.rangeColor and UnitExists("target") and C.API.IsSpellInRange(en.name, "target") == 0 then
                        f.tex:SetVertexColor(1, 0.25, 0.25)
                    elseif not usable and not onCD and d.usableColor then
                        f.tex:SetVertexColor(0.45, 0.45, 0.45)
                    else
                        f.tex:SetVertexColor(1, 1, 1)
                    end
                    f.count:SetText("")
                    f:SetAlpha(1)
                    if s.glow and not onCD and usable and inCombat then f.glow:Show() else f.glow:Hide() end
                end
                if show then
                    visible[#visible + 1] = f
                    sig = sig .. i .. ","
                else
                    f:Hide()
                end
            end
            -- (2.3) brillo que late y transparencia propia de la fila
            local pulse = M.RowValue(s, "glowStyle") == "pulse"
            local ga = 0.55 + 0.45 * math.abs(math.sin(now * 4))
            for _, vf in ipairs(visible) do
                if vf.glow:IsShown() then vf.glow:SetAlpha(pulse and ga or 1) end
            end
            if s.own then anchor:SetAlpha((d.attached and 1 or alpha) * (s.rowAlpha or 1)) end
            if sig ~= lastSig[g] then lastSig[g] = sig; changed = true end
            if not d.attached and (force or changed) then LayoutDetached(g, visible) end
            if not d.attached then
                if previewing and #visible == 0 then anchor:SetWidth(s.size * 3); anchor:SetHeight(s.size) end
                if previewing then anchor.bg:Show(); anchor.label:Show() else anchor.bg:Hide(); anchor.label:Hide() end
            else
                anchor.bg:Hide(); anchor.label:Hide()
            end
        end
    end
    local castSig = M.castbar:IsShown() and "c" or ""
    if castSig ~= M.lastCastSig then M.lastCastSig = castSig; changed = true end
    if d.attached and changed then M:LayoutStack(visibleCache) end
    if d.attached and previewing then M.stack.bg:Show(); M.stack.label:Show() else M.stack.bg:Hide(); M.stack.label:Hide() end
end

-------------------------------------------------------------------------------
-- Barra de lanzamiento
-------------------------------------------------------------------------------
local function NewCastbar()
    local b = CreateFrame("StatusBar", "CentinelaCastbar", C:Holder("cdm"))
    b:SetMinMaxValues(0, 1)
    b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints()
    b.border = CreateFrame("Frame", nil, b)
    b.border:SetPoint("TOPLEFT", -1, 1); b.border:SetPoint("BOTTOMRIGHT", 1, -1)
    b.border:SetBackdrop({ edgeFile = WHITE, edgeSize = 1 })
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.name = b:CreateFontString(nil, "OVERLAY"); b.name:SetJustifyH("LEFT")
    b.time = b:CreateFontString(nil, "OVERLAY"); b.time:SetJustifyH("RIGHT")
    b.spark = b:CreateTexture(nil, "OVERLAY")
    b.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark"); b.spark:SetBlendMode("ADD"); b.spark:SetWidth(12)
    b:Hide()
    return b
end

function M:StyleCastbar()
    local b = M.castbar
    if not b then return end
    local d, cb = db(), db().castbar
    local h = cb.height
    b:SetHeight(h)
    local tex = C.Media:Fetch("statusbar", C.db.resource.texture)
    b:SetStatusBarTexture(tex)
    b.bg:SetTexture(tex); b.bg:SetVertexColor(0, 0, 0, 0.6)
    b.border:SetBackdropBorderColor(0, 0, 0, 1)
    -- (2.17) de derecha a izquierda (opcional): icono a la derecha, tiempo a la izquierda
    local rev = cb.reverse and true or false
    b.icon:ClearAllPoints()
    b.icon:SetWidth(h); b.icon:SetHeight(h)
    if rev then b.icon:SetPoint("LEFT", b, "RIGHT", 2, 0) else b.icon:SetPoint("RIGHT", b, "LEFT", -2, 0) end
    if cb.showIcon then b.icon:Show() else b.icon:Hide() end
    local fsz = (cb.fontSize and cb.fontSize > 0) and cb.fontSize or math.max(8, math.min(14, h - 4))
    C.Media:Style(b.name, d, fsz, "OUTLINE")
    C.Media:Style(b.time, d, fsz, "OUTLINE")
    b.name:ClearAllPoints(); b.time:ClearAllPoints()
    if rev then
        b.time:SetPoint("LEFT", 4, 0)
        b.name:SetPoint("RIGHT", -4, 0); b.name:SetPoint("LEFT", b.time, "RIGHT", 4, 0); b.name:SetJustifyH("RIGHT")
    else
        b.name:SetPoint("LEFT", 4, 0); b.name:SetPoint("RIGHT", b.time, "LEFT", -4, 0); b.name:SetJustifyH("LEFT")
        b.time:SetPoint("RIGHT", -4, 0)
    end
    C.SetReverseFill(b, rev)
    b.cenReverse = rev
    if cb.showTime then b.time:Show() else b.time:Hide() end
    b.spark:SetHeight(h * 2)
    M.ApplyBarLook(b)
    if not d.attached then
        b:ClearAllPoints()
        C:ApplyPoint(b, cb.point)
        b:SetWidth(cb.width)
    end
    local blizzard = CastingBarFrame or PlayerCastingBarFrame
    if cb.hideBlizzard and blizzard then
        blizzard:UnregisterAllEvents()
        blizzard:Hide()
    end
end

local function CastbarUpdate(b)
    local d = db()
    local cb = d.castbar
    if not cb.enabled or not d.enabled or not C.db.enabled then b:Hide() return end
    local name, _, text, texture, startMS, endMS = C.API.UnitCastingInfo("player")
    local channel = false
    if not name then
        name, _, text, texture, startMS, endMS = C.API.UnitChannelInfo("player")
        channel = name ~= nil
    end
    local now = GetTime() * 1000
    local value, remaining
    if name and startMS and endMS and endMS > startMS then
        value = (now - startMS) / (endMS - startMS)
        if channel then value = 1 - value end
        remaining = math.max(0, (endMS - now) / 1000)
    elseif M.Previewing() then
        name, texture, channel = L.CDM_CAST_SAMPLE, "Interface\\Icons\\Spell_Holy_HolyBolt", false
        value = (GetTime() % 2.5) / 2.5
        remaining = 2.5 - value * 2.5
    end
    if not name then
        if b:IsShown() then b:Hide() end
        return
    end
    if not b:IsShown() then b:Show() end
    b:SetValue(math.max(0, math.min(1, value)))
    local c = channel and cb.channelColor or M.ColorOf(cb.color, M.SWATCHES.purple)
    b:SetStatusBarColor(c[1], c[2], c[3])
    b.icon:SetTexture(texture)
    b.name:SetText(text or name)
    b.time:SetText(string.format("%.1f", remaining))
    b.spark:ClearAllPoints()
    local sx = b.cenReverse and (1 - math.max(0, math.min(1, value))) or value
    b.spark:SetPoint("CENTER", b, "LEFT", b:GetWidth() * sx, 0)
end

-------------------------------------------------------------------------------
-- Anclas, bloqueo y arranque
-------------------------------------------------------------------------------
local LABELS = { essential = "ANCHOR_CDM_essential", utility = "ANCHOR_CDM_utility", buffs = "ANCHOR_CDM_buffs",
                 debuffs = "ANCHOR_CDM_debuffs", items = "ANCHOR_CDM_items", procs = "ANCHOR_CDM_procs" }

function M:SetUnlocked(state)
    local d = db()
    for _, g in ipairs(M.GROUPS) do
        local a = M.anchors[g]
        if a then
            a:EnableMouse(state and not d.attached)
            if state and not d.attached then a.bg:Show(); a.label:Show() else a.bg:Hide(); a.label:Hide() end
        end
    end
    if M.stack then M.stack:EnableMouse(state and d.attached) end
    if M.castbar then M.castbar:EnableMouse(state and not d.attached) end
    M:Update(true)
end

function M:ApplySettings()
    if not M.stack then return end
    local d = db()
    C:ApplyPoint(M.stack, d.point)
    for _, g in ipairs(M.GROUPS) do
        local a = M.anchors[g]
        a:ClearAllPoints()
        if d.attached then a:SetPoint("TOP", M.stack, "TOP", 0, 0) else C:ApplyPoint(a, d.groups[g].point) end
    end
    M.castbar:SetParent(d.attached and M.stack or UIParent)
    if (not d.attached or not d.showResource) and C.Resource and C.Resource.Attach then C.Resource:Attach(nil) end
    M:SetUnlocked(C.unlocked)
    M:Refresh()
end

-- (2.5.4) Unir o separar las filas. Al separar se guarda la posicion en pantalla que tenia cada fila dentro del
-- bloque (con el mismo tamano, iconos por fila y separacion), y lo mismo con la barra de recursos y la de lanzamiento.
-- Antes cada fila saltaba a su posicion guardada de otra vez y todo se amontonaba.
function M:SetAttached(on)
    local d = db()
    on = on and true or false
    if d.attached == on then return end
    local stack = M.stack
    local captured = {}
    if not on and stack and stack:GetTop() and M.rowTop then
        local es = stack:GetEffectiveScale()
        local l, r = stack:GetLeft(), stack:GetRight()
        local cx, top = (l + r) / 2 * es, stack:GetTop() * es
        local p = M:Preset()
        for _, g in ipairs(M.GROUPS) do
            local s = d.groups[g]
            s.size = M:IconSize(g)
            s.perRow = (p.sides and g == "utility") and 4 or (p.across[g] or 6)
            s.spacing = d.iconSpacing
            s.growUp = false
            if M.rowTop[g] then captured[g] = { cx, top - M.rowTop[g] * es } end
        end
        if M.rowTop.resource then captured.resource = { cx, top - M.rowTop.resource * es } end
        if M.rowTop.castbar and M.castbar:GetLeft() then
            local cs = M.castbar:GetEffectiveScale()
            captured.castbar = { M.castbar:GetLeft() * cs, M.castbar:GetTop() * cs, M.castbar:GetWidth() * cs }
        end
    end
    d.attached = on
    if not on then
        local holderES = C:Holder("cdm"):GetEffectiveScale()
        for _, g in ipairs(M.GROUPS) do
            local c = captured[g]
            if c then
                local es = holderES * (d.scale or 1)
                d.groups[g].point = { "TOP", "BOTTOMLEFT", math.floor(c[1] / es + 0.5), math.floor(c[2] / es + 0.5) }
            end
        end
        if captured.resource and C.db.resource then
            local r = C.db.resource
            r.scale, r.width = d.scale or 1, d.width
            local es = C:Holder("resource"):GetEffectiveScale() * r.scale
            r.point = { "TOP", "BOTTOMLEFT", math.floor(captured.resource[1] / es + 0.5), math.floor(captured.resource[2] / es + 0.5) }
        end
        if captured.castbar then
            local cb, us = d.castbar, UIParent:GetEffectiveScale()
            cb.point = { "TOPLEFT", "BOTTOMLEFT", math.floor(captured.castbar[1] / us + 0.5), math.floor(captured.castbar[2] / us + 0.5) }
            cb.width = math.floor(captured.castbar[3] / us + 0.5)
        end
    end
    M:ApplySettings()
    if C.Resource and C.Resource.ApplySettings then C.Resource:ApplySettings() end
end

function M:ResetPositions()
    local d = db()
    d.point = { unpack(C.defaults.cdm.point) }
    for _, g in ipairs(M.GROUPS) do
        d.groups[g].point = { unpack(C.defaults.cdm.groups[g].point) }
    end
    d.castbar.point = { unpack(C.defaults.cdm.castbar.point) }
    M:ApplySettings()
end

local function Movable(f, getPoint)
    f:SetMovable(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); C:SavePoint(self, getPoint()) end)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetPoint("TOPLEFT", -4, 4); f.bg:SetPoint("BOTTOMRIGHT", 4, -4)
    C.SetColor(f.bg, 0.1, 0.6, 1, 0.25); f.bg:Hide()
    f.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.label:SetPoint("BOTTOM", f, "TOP", 0, 6)
    f.label:Hide()
end

function M:Init()
    local d = db()
    -- bloque unido
    local stack = CreateFrame("Frame", "CentinelaCDM_stack", C:Holder("cdm"))
    stack:SetFrameStrata("MEDIUM")
    stack:SetWidth(d.width); stack:SetHeight(40)
    Movable(stack, function() return db().point end)
    stack.label:SetText(L.ANCHOR_CDM_stack)
    stack.border = CreateFrame("Frame", nil, stack)
    stack.border:SetBackdrop({ edgeFile = WHITE, edgeSize = 1 })
    stack.border:SetBackdropBorderColor(0, 0, 0, 1)
    stack.shadow = stack:CreateTexture(nil, "BACKGROUND")
    stack.shadow:SetTexture(C.Media.ADDON_PATH .. "glow")
    stack.shadow:SetVertexColor(0, 0, 0, 0.7)
    M.stack = stack
    -- grupos
    for _, g in ipairs(M.GROUPS) do
        local a = CreateFrame("Frame", "CentinelaCDM_" .. g, C:Holder("cdm"))
        a:SetWidth(100); a:SetHeight(30)
        a:SetFrameStrata("MEDIUM")
        Movable(a, function() return db().groups[g].point end)
        a.label:SetText(L[LABELS[g]])
        M.anchors[g] = a
        M.icons[g] = {}
        M.entries[g] = {}
    end
    -- barra de lanzamiento
    M.castbar = NewCastbar()
    Movable(M.castbar, function() return db().castbar.point end)
    M.castbar.label:SetText(L.ANCHOR_CDM_castbar)
    M:StyleCastbar() -- fuentes antes de cualquier SetText
    M.castbar:SetScript("OnUpdate", CastbarUpdate)
    local castWatcher = CreateFrame("Frame")
    local cacc = 0
    castWatcher:SetScript("OnUpdate", function(_, el)
        cacc = cacc + el
        if cacc < 0.05 then return end
        cacc = 0
        if not M.castbar:IsShown() then CastbarUpdate(M.castbar) end
    end)

    local driver = CreateFrame("Frame")
    local acc = 0
    driver:SetScript("OnUpdate", function(_, el)
        acc = acc + el
        if acc < 0.1 then return end
        acc = 0
        if M.ready then M:Update() end
    end)
    local function rebuild() if M.ready then M:Refresh() end end
    C:RegisterEvent("PLAYER_LOGIN", function() M.ready = true; M:ApplySettings() end)
    for _, ev in ipairs({ "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_TALENT_UPDATE" }) do
        C:RegisterEvent(ev, rebuild)
    end
    -- cambio de equipo: iconos de las ranuras vigiladas
    C:RegisterEvent("UNIT_INVENTORY_CHANGED", function(_, unit) if unit == "player" then rebuild() end end)
    C.Media:OnChanged(rebuild)
    C:ApplyPoint(stack, d.point)
end
