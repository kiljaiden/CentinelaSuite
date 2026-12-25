--[[
    Centinela Suite 6 - Instalador (6.9)
      Bienvenida -> Perfil -> Diseño -> Módulos (una página por tema) -> Ayuda -> Listo
    Nada se toca hasta «Instalar»: todo se elige sobre un plan (I.e) y al final se aplica de una vez, con una copia previa.
      C.Installer:Show([paso])     /cen instalar
      C.Installer:PedirDeshacer()  /cen deshacer
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local C = Centinela
-- Tras actualizar con el juego abierto, /reload no carga archivos nuevos: se avisa en vez de fallar
if not (C.Modulos and C.Plantillas and C.Ayuda) then
    local function aviso() C:Print(C.Tr("Centinela se ha actualizado. Cierra el juego del todo y vuelve a entrar para terminar.", "Centinela was updated. Close the game completely and start it again to finish.")) end
    C.Installer = { Show = aviso, PedirDeshacer = aviso, Finish = aviso }
    return
end
local K = C.Kit
local L = C.L
local T = C.Tr
local COL = K.COLORS
local P, M, PL = C.Profiles, C.Modulos, C.Plantillas

local I = { step = 1, sub = 1 }
C.Installer = I
I.frame = nil

local W, H = 920, 600
local LEFT, RIGHT = 158, 214
local MID = W - 20 - LEFT - RIGHT - 24
local PASOS = {
    { "bienvenida", T("Bienvenida", "Welcome") }, { "perfil", T("Perfil", "Profile") }, { "diseno", T("Diseño", "Design") },
    { "modulos", T("Módulos", "Modules") }, { "ayuda", T("Ayuda", "Help") }, { "listo", T("Listo", "Done") },
}
local PIEZAS = { "Centinela_BossMods", "Centinela_UI", "Centinela_DamageMeter", "Centinela_Banda" }

-- el medidor no tiene módulos: encenderlo no obliga a volver al instalador
local function Estrena(e, x) return x ~= "Centinela_DamageMeter" and e.mods["addon:" .. x] and C:AddonState(x) == "disabled" end

local function CUI() local U = _G.Centinela_UI; return type(U) == "table" and U.CUI or nil end
local function Marco(f, vivo) f.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], vivo and 0.95 or 0.28 }) end
local function Icono(p, s, icon)
    local t = p:CreateTexture(nil, "ARTWORK"); t:SetWidth(s); t:SetHeight(s); t:SetTexture(C.IconPath(icon)); t:SetTexCoord(0.07, 0.93, 0.07, 0.93); return t
end
local function Tarjeta(p, w, h, fn)
    local b = CreateFrame(fn and "Button" or "Frame", nil, p); b:SetWidth(w); b:SetHeight(h)
    K:Backdrop(b, { 0.08, 0.07, 0.06, 0.92 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.28 })
    if fn then
        local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.07); hl:SetAllPoints(b)
        b:SetScript("OnClick", function(self) PlaySound("igMainMenuOptionCheckBoxOn"); fn(self) end)
    end
    return b
end
local function Linea(p, size, color, x, y, w, h)
    local t = K:Text(p, size, color); t:SetPoint("TOPLEFT", x, y); t:SetWidth(w); if h then t:SetHeight(h); t:SetJustifyV("TOP") end; return t
end

-------------------------------------------------------------------------------
-- El plan
-------------------------------------------------------------------------------
function I:Destino()
    local e = self.e
    if e.plantilla == "actual" then return P:Current() end
    local n = PL.POR_ID[e.plantilla].nombre
    if e.personal then n = n .. " (" .. (UnitName("player") or "?") .. ")" end
    return n
end
function I:DeCero() local e = self.e; return e.plantilla ~= "actual" and (e.cero or not P:Exists(self:Destino())) end

--- Rellena los interruptores según el perfil elegido
function I:Cargar()
    local e = self.e
    M:Completar()
    e.mods, e.tocado = {}, false
    local pl = PL.POR_ID[e.plantilla]
    local cero, destino = self:DeCero(), self:Destino()
    for _, pag in ipairs(M.PAGINAS) do for _, m in ipairs(pag.mods) do
        local v
        if m.base == "addon" then
            v = M:Encendido(m.ruta)
            if pl and pl.addons and pl.addons[m.ruta] ~= nil then v = pl.addons[m.ruta]
            elseif pl and not pl.addons and C:AddonState(m.ruta) ~= "missing" then
                local otra = m.ruta == "Centinela_UI" and (IsAddOnLoaded("ElvUI") or IsAddOnLoaded("EllesmereUI"))
                if not otra and not (m.especialista and M:Encendido(m.especialista[1])) then v = true end
            end
        elseif m.base == "suite" then v = M:Valor(m)
        elseif e.nuevas and not e.nuevas[m.base] then v = M:Valor(m)      -- segunda vuelta: lo ya instalado se respeta
        elseif cero then v = M:Valor(m, false)
        else v = M:Valor(m, destino) end
        e.mods[m.id] = v
    end end
    if pl and (cero or e.nuevas) then
        local function pon(lista, v) for _, id in ipairs(lista or {}) do
            local m = M.POR_ID[id]
            if m and e.mods[id] ~= nil and (not e.nuevas or e.nuevas[m.base]) then e.mods[id] = v end
        end end
        pon(pl.si, true); pon(pl.no, false)
    end
    -- dos versiones de lo mismo: manda la pieza propia
    for id, m in pairs(M.POR_ID) do if m.base == "pz" and m.contra and e.mods[id] then e.mods[m.contra] = false end end
    local cui = CUI()
    e.diseno = (pl and (cero or e.nuevas) and pl.diseno) or (not cero and e.plantilla ~= "actual" and self:DisenoDe(destino)) or (cui and cui:GetDesign()) or "dragonflight"
end
function I:DisenoDe(perfil)
    local raw, serie = P:Raw("CentinelaUIPiezasDB", perfil)
    return raw and (raw.design or serie.design)
end

function I:Cambiar(m, v)
    local e = self.e
    e.mods[m.id] = v and true or false; e.tocado = true
    if m.arrastra then e.mods[m.arrastra] = e.mods[m.id] end
    if v and m.contra and e.mods[m.contra] ~= nil then e.mods[m.contra] = false end
end

--- Motivo por el que un módulo no se puede tocar, contando lo elegido en el plan
function I:Bloqueo(m)
    local e = self.e
    local motivo, carpeta = M:Bloqueo(m)
    if carpeta and e.forzar[carpeta] then return nil, carpeta end
    if motivo then return motivo, carpeta end
    local pieza = ({ bm = "Centinela_BossMods", banda = "Centinela_Banda", ui = "Centinela_UI", pz = "Centinela_UI" })[m.base]
    if pieza and e.mods["addon:" .. pieza] == false then return T("La pieza está apagada", "The piece is off") end
end
function I:Cuenta(pag)
    local on, n = 0, 0
    for _, p in ipairs(M.PAGINAS) do if not pag or p == pag then for _, m in ipairs(p.mods) do
        n = n + 1; if self.e.mods[m.id] and not self:Bloqueo(m) then on = on + 1 end
    end end end
    return on, n
end

-------------------------------------------------------------------------------
-- Aplicar y deshacer
-------------------------------------------------------------------------------
local function Copia(destino)
    local a = { perfil = P:Current(), destino = destino, nuevo = not P:Exists(destino), snaps = { P:Snapshot() }, addons = {}, fecha = date("%d/%m/%Y %H:%M"), suite = {} }
    if destino ~= a.perfil and not a.nuevo then a.snaps[2] = P:Snapshot(destino) end
    for _, x in ipairs(PIEZAS) do if C:AddonState(x) ~= "missing" then a.addons[x] = M:Encendido(x) end end
    a.suite.minimap, a.suite.errors = C.db.global.minimap.show, C.db.global.errors.enabled
    C.db.global.antes = a
end

function I:Aplicar()
    if InCombatLockdown() then C:Print(L.INST_COMBAT) return end
    local e, pl = self.e, PL.POR_ID[self.e.plantilla]
    local destino, cero = self:Destino(), self:DeCero()
    if not e.nuevas then Copia(destino) end          -- en la segunda vuelta vale la copia de la primera
    if destino ~= P:Current() then P:Set(destino) end
    if cero then P:Reset() end
    local cui = CUI()
    if cui and (cero or e.nuevas or cui:GetDesign() ~= e.diseno) then cui:ApplyDesign(e.diseno, true) end
    if pl and (cero or e.nuevas) then
        for id, v in pairs(pl.ajustes or {}) do if not e.nuevas or e.nuevas[id:match("^%a+")] then M:Ajuste(id, v) end end
    end
    if next(e.forzar) then
        local p = _G.Centinela_UI.db.profile
        p.cenForce = type(p.cenForce) == "table" and p.cenForce or {}
        for carpeta, v in pairs(e.forzar) do p.cenForce[carpeta] = v or nil end
    end
    -- piezas que se encienden ahora: su parte del perfil se aplica al volver de la recarga
    local faltan
    for _, x in ipairs(PIEZAS) do
        if Estrena(e, x) then faltan = faltan or {}; faltan[x] = true end
    end
    for _, pag in ipairs(M.PAGINAS) do for _, m in ipairs(pag.mods) do
        local v = e.mods[m.id]
        if v ~= nil and (m.base == "addon" or not self:Bloqueo(m)) and M:Valor(m) ~= v then M:Poner(m, v) end
    end end
    C.db.global.seguir = faltan and { plantilla = e.plantilla, cero = cero, personal = e.personal, piezas = faltan } or nil
    C.db.global.installed = true
    self.frame:Hide()
    C:Reload()
end

function I:PedirDeshacer()
    local a = C.db.global.antes
    if type(a) ~= "table" then C:Print(T("no hay ninguna instalación que deshacer.", "there is no installation to undo.")) return end
    if InCombatLockdown() then C:Print(L.INST_COMBAT) return end
    C:Confirm(string.format(T("¿Volver a como estaba el %s, con el perfil «%s»? Se recargará la interfaz.", "Go back to how it was on %s, with profile \"%s\"? The interface will reload."), a.fecha, a.perfil), function()
        if InCombatLockdown() then C:Print(L.INST_COMBAT) return end
        P:Set(a.perfil)
        for _, s in ipairs(a.snaps) do P:Restore(s, s.name) end
        if a.nuevo and a.destino ~= a.perfil then
            local usan = false                       -- otro personaje puede haberlo elegido después
            for _, ch in ipairs(P:Users(a.destino)) do if ch ~= C.CHARKEY then usan = true end end
            if not usan then P:Delete(a.destino) end
        end
        for x, on in pairs(a.addons) do if M:Encendido(x) ~= on then if on then EnableAddOn(x) else DisableAddOn(x) end end end
        C.db.global.minimap.show, C.db.global.errors.enabled = a.suite.minimap, a.suite.errors
        C.db.global.antes, C.db.global.seguir = nil, nil
        C:Reload()
    end)
end
C:RegisterSlash({ "deshacer", "undo" }, function() I:PedirDeshacer() end, T("vuelve a como estaba antes del instalador", "goes back to how it was before the installer"))

-------------------------------------------------------------------------------
-- Vista previa: la pantalla en pequeño, se enciende y apaga con los módulos
-------------------------------------------------------------------------------
local AZUL, VERDE, ROJO, ORO, GRIS, LILA = { 0.3, 0.55, 0.95 }, { 0.3, 0.75, 0.35 }, { 0.8, 0.25, 0.2 }, { 0.85, 0.65, 0.3 }, { 0.45, 0.45, 0.48 }, { 0.6, 0.4, 0.85 }
-- { módulo, x, y, ancho, alto, color } sobre 204 x 116 desde arriba a la izquierda
local CAJAS = {
    { "ui:modules.mainbars.enabled", 62, 107, 80, 6, ORO }, { "ui:actionbars.bottom_left_enabled", 62, 100, 80, 6, ORO }, { "ui:actionbars.bottom_right_enabled", 62, 93, 80, 6, ORO },
    { "ui:actionbars.right_enabled", 196, 44, 6, 48, ORO }, { "ui:actionbars.left_enabled", 189, 44, 6, 48, ORO }, { "ui:modules.stance.enabled", 62, 88, 26, 4, ORO }, { "ui:modules.petbar.enabled", 116, 88, 26, 4, ORO },
    { "ui:modules.micromenu.enabled", 166, 108, 36, 5, GRIS }, { "ui:unitframe.player.enabled", 34, 74, 32, 10, VERDE }, { "ui:unitframe.target.enabled", 138, 74, 32, 10, ROJO }, { "ui:unitframe.tot.enabled", 172, 79, 14, 5, ROJO },
    { "ui:unitframe.focus.enabled", 34, 62, 22, 7, AZUL }, { "ui:unitframe.pet.enabled", 34, 86, 18, 4, VERDE }, { "ui:unitframe.boss.enabled", 160, 40, 22, 6, ROJO }, { "bm:adds.enabled", 160, 48, 18, 4, ROJO },
    { "banda:activo", 4, 26, 26, 32, VERDE }, { "ui:castbar.enabled", 82, 82, 40, 4, ORO }, { "ui:castbar.target.enabled", 138, 86, 28, 3, ORO }, { "pz:cdm.enabled", 78, 70, 48, 8, LILA }, { "pz:resource.enabled", 78, 65, 48, 3, AZUL },
    { "pz:swing.enabled", 82, 79, 40, 2, GRIS }, { "ui:modules.minimap.enabled", 176, 4, 24, 24, AZUL }, { "ui:modules.buffs.enabled", 128, 4, 44, 6, LILA }, { "ui:modules.questtracker.enabled", 164, 31, 24, 7, ORO },
    { "bm:warn.enabled", 70, 20, 64, 6, ROJO }, { "bm:warn.countdown", 96, 28, 12, 11, ORO }, { "bm:central.enabled", 78, 12, 48, 4, LILA }, { "addon:Centinela_BossMods", 34, 26, 26, 14, LILA }, { "bm:ventana.enabled", 34, 4, 28, 18, GRIS },
    { "ui:modules.nameplates.enabled", 86, 44, 32, 5, ROJO }, { "pz:chat.enabled", 3, 94, 44, 18, GRIS }, { "ui:modules.chatmods.enabled", 3, 94, 44, 18, GRIS }, { "addon:Centinela_DamageMeter", 166, 94, 36, 12, AZUL },
}
local function Mini(parent)
    local f = CreateFrame("Frame", nil, parent); f:SetWidth(208); f:SetHeight(120)
    K:Backdrop(f, { 0.05, 0.07, 0.11, 1 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.6 })
    local art = f:CreateTexture(nil, "BORDER"); art:SetTexture(C.MEDIA .. "hero"); art:SetTexCoord(0.3, 0.74, 0, 1); art:SetPoint("TOPLEFT", 2, -2); art:SetPoint("BOTTOMRIGHT", -2, 2); art:SetAlpha(0.35)
    f.cajas = {}
    for i, c in ipairs(CAJAS) do
        local t = f:CreateTexture(nil, "ARTWORK"); t:SetTexture(C.WHITE); t:SetWidth(c[4]); t:SetHeight(c[5]); t:SetPoint("TOPLEFT", 2 + c[2], -2 - c[3]); f.cajas[i] = t
    end
    function f:Pintar(resalta)
        for i, c in ipairs(CAJAS) do
            local m = M.POR_ID[c[1]]
            local on, k = m and I.e.mods[c[1]] and not I:Bloqueo(m), c[6]
            if resalta and resalta == c[1] then self.cajas[i]:SetVertexColor(1, 0.95, 0.6, on and 1 or 0.5)
            elseif on then self.cajas[i]:SetVertexColor(k[1], k[2], k[3], 0.92) else self.cajas[i]:SetVertexColor(1, 1, 1, 0.05) end
        end
    end
    return f
end

-------------------------------------------------------------------------------
-- Páginas
-------------------------------------------------------------------------------
local Paginas = {}

function Paginas.bienvenida(p)
    local hero = CreateFrame("Frame", nil, p); hero:SetPoint("TOPLEFT"); hero:SetWidth(MID); hero:SetHeight(150)
    K:Backdrop(hero, { 0, 0, 0, 1 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.5 })
    local art = hero:CreateTexture(nil, "ARTWORK"); art:SetTexture(C.MEDIA .. "hero"); art:SetTexCoord(0, 0.84, 0, 1); art:SetPoint("TOPLEFT", 1, -1); art:SetPoint("BOTTOMRIGHT", -1, 1); art:SetAlpha(0.7)
    local logo = hero:CreateTexture(nil, "OVERLAY"); logo:SetTexture(C.LOGO); logo:SetWidth(92); logo:SetHeight(92); logo:SetPoint("LEFT", 16, 0)
    local t = K:Text(hero, 22, COL.gold, "OUTLINE"); t:SetPoint("TOPLEFT", 122, -36); t:SetWidth(MID - 134); t:SetText(string.format(T("Hola, %s", "Hello, %s"), UnitName("player") or ""))
    local s = K:Text(hero, 12, COL.text, "OUTLINE"); s:SetPoint("TOPLEFT", 122, -66); s:SetWidth(MID - 134); s:SetText(T("Vamos a dejar Centinela a tu gusto. Nada cambia hasta que pulses «Instalar», y siempre podrás deshacerlo.", "Let us set up Centinela your way. Nothing changes until you press Install, and you can always undo it."))
    local a = K:Text(hero, 10, COL.muted, "OUTLINE"); a:SetPoint("BOTTOMLEFT", 122, 12); a:SetText(C.AUTHOR)
    local function opcion(y, icon, titulo, fn)
        local b = Tarjeta(p, MID, 88, fn); b:SetPoint("TOPLEFT", 0, y)
        b.ic = Icono(b, 52, icon); b.ic:SetPoint("LEFT", 16, 0)
        b.t = Linea(b, 15, COL.gold, 84, -14, MID - 100); b.t:SetText(titulo)
        b.d = Linea(b, 11, COL.text, 84, -36, MID - 100, 44)
        return b
    end
    local r = opcion(-164, "Ability_Rogue_Sprint", T("Instalación rápida", "Quick install"), function() I.e.plantilla = PL:Sugerida(); I.e.personal = false; I.e.cero = false; I:Cargar(); I:Go(6) end)
    local g = opcion(-260, "INV_Misc_Gear_01", T("A mi gusto", "My way"), function() I:Go(2) end)
    g.d:SetText(string.format(T("Eliges perfil, diseño y cada uno de los %d módulos, por páginas. Lo que no toques se queda como venga en el perfil.", "Pick a profile, a design and each of the %d modules, page by page. Whatever you leave alone stays as the profile has it."), M:Total()))
    local q = opcion(-356, "INV_Misc_PocketWatch_01", T("Solo cambiar módulos", "Just change modules"), function() I.e.plantilla = "actual"; I:Cargar(); I:Go(4) end)
    p.Refresh = function()
        local s2 = PL.POR_ID[PL:Sugerida()]
        r.ic:SetTexture(C.IconPath(s2.icono))
        r.d:SetText(string.format(T("Para tu personaje va bien |cffffd100%s|r: %s. Un clic y al resumen.", "|cffffd100%s|r suits your character: %s. One click and on to the summary."), s2.nombre, s2.lema:lower()))
        q.d:SetText(string.format(T("Conservas tu perfil «%s» con todos sus ajustes y enciendes o apagas lo que quieras.", "Keep your profile \"%s\" with all its settings and turn things on or off."), P:Current()))
    end
end

function Paginas.perfil(p)
    local cols, w, h = 3, math.floor((MID - 12) / 3), 60
    p.b = {}
    local lista = {}
    for _, x in ipairs(PL.LISTA) do lista[#lista + 1] = x end
    lista[#lista + 1] = { id = "actual", nombre = T("Mi perfil actual", "My current profile"), icono = "INV_Misc_Note_05", lema = T("Sin cambiar ningún ajuste", "Without changing any setting") }
    for i, x in ipairs(lista) do
        local b = Tarjeta(p, w, h, function() I.e.plantilla = x.id; I.e.cero = false; I:Cargar(); I:Refrescar() end)
        b:SetPoint("TOPLEFT", ((i - 1) % cols) * (w + 6), -math.floor((i - 1) / cols) * (h + 6))
        local ic = Icono(b, 32, x.icono); ic:SetPoint("LEFT", 8, 0)
        local n = Linea(b, 12, COL.gold, 47, -9, w - 52, 13); n:SetText(x.nombre)
        local d = Linea(b, 10, COL.muted, 47, -25, w - 52, 28); d:SetText(x.lema)
        b.id = x.id; p.b[i] = b
    end
    local y = -math.ceil(#lista / cols) * (h + 6) - 6
    p.det = Tarjeta(p, MID, 106); p.det:SetPoint("TOPLEFT", 0, y)
    p.t = Linea(p.det, 13, COL.gold, 12, -9, MID - 24); p.d = Linea(p.det, 11, COL.text, 12, -27, MID - 24, 30); p.k = Linea(p.det, 11, COL.muted, 12, -60, MID - 24, 42); p.k:SetSpacing(4)
    p.c1 = K:Check(p, T("Solo para este personaje", "Only for this character"), function() return I.e.personal end, function(v) I.e.personal = v; I.e.cero = false; I:Cargar(); I:Refrescar() end)
    p.c1:SetPoint("TOPLEFT", 0, y - 112); p.c1:SetWidth(MID / 2 - 6)
    p.c2 = K:Check(p, T("Empezar de cero", "Start from scratch"), function() return I.e.cero end, function(v) I.e.cero = v; I:Cargar(); I:Refrescar() end)
    p.c2:SetPoint("TOPLEFT", MID / 2, y - 112); p.c2:SetWidth(MID / 2 - 6)
    K:Tooltip(p.c2, T("Empezar de cero", "Start from scratch"), T("Ya tienes un perfil con este nombre. Sin marcar, se usa con los cambios que le hiciste; marcado, vuelve a como sale de fábrica.", "You already have a profile with this name. Unchecked, it is used with your changes; checked, it goes back to factory."))
    p.Refresh = function()
        local e = I.e
        for _, b in ipairs(p.b) do Marco(b, b.id == e.plantilla) end
        local x = PL.POR_ID[e.plantilla]
        if x then
            p.t:SetText(x.nombre); p.d:SetText(x.desc)
            local a = {}
            for i, v in ipairs(x.puntos) do a[i] = "|cffc8a45a+|r " .. v end
            p.k:SetText((a[1] or "") .. "    " .. (a[2] or "") .. "\n" .. (a[3] or "") .. "    " .. (a[4] or ""))
        else
            p.t:SetText(P:Current()); p.d:SetText(T("Se queda tal como lo tienes. En los pasos siguientes puedes cambiar el diseño y encender o apagar módulos.", "It stays exactly as you have it. In the next steps you can change the design and turn modules on or off.")); p.k:SetText("")
        end
        p.c1:SetEnabled(x ~= nil); p.c2:SetEnabled(x ~= nil and P:Exists(I:Destino())); p.c1:Refresh(); p.c2:Refresh()
    end
end

function Paginas.diseno(p)
    local cui = CUI()
    p.b = {}
    p.nota = Linea(p, 12, COL.text, 0, 0, MID, 48)
    local COLOR = { dragonflight = { "INV_Misc_Head_Dragon_Bronze", { 0.80, 0.62, 0.32 } }, retail = { "INV_Misc_Gem_Sapphire_02", { 0.35, 0.60, 0.90 } }, classic = { "INV_Misc_Head_Dragon_Black", { 0.70, 0.55, 0.35 } } }
    for i, d in ipairs(cui and cui.DESIGNS or {}) do
        local b = Tarjeta(p, MID, 104, function() I.e.diseno = d.key; I:Refrescar() end); b:SetPoint("TOPLEFT", 0, -54 - (i - 1) * 112)
        local x = COLOR[d.key] or COLOR.dragonflight
        local ic = Icono(b, 56, x[1]); ic:SetPoint("LEFT", 16, 0)
        local ra = b:CreateTexture(nil, "ARTWORK"); ra:SetTexture(C.WHITE); ra:SetVertexColor(x[2][1], x[2][2], x[2][3]); ra:SetWidth(4); ra:SetPoint("TOPLEFT", 1, -1); ra:SetPoint("BOTTOMLEFT", 1, 1)
        local t = Linea(b, 15, COL.gold, 88, -16, MID - 100); t:SetText(d.text)
        local s = Linea(b, 11, COL.text, 88, -38, MID - 100, 58); s:SetText(d.desc)
        b.key = d.key; p.b[i] = b
    end
    p.Refresh = function()
        for _, b in ipairs(p.b) do Marco(b, b.key == I.e.diseno); if I.e.mods["addon:Centinela_UI"] then b:SetAlpha(1) else b:SetAlpha(0.35) end end
        p.nota:SetText(not cui and T("La interfaz de Centinela no está cargada. Si la enciendes, el diseño del perfil se pone solo tras recargar.", "The Centinela interface is not loaded. If you enable it, the profile's design is applied after reloading.")
            or not I.e.mods["addon:Centinela_UI"] and T("Este perfil deja apagada la interfaz de Centinela: el diseño no hace falta.", "This profile keeps the Centinela interface off: no design needed.")
            or T("El aspecto de barras, marcos y ventanas. El perfil ya trae uno; cámbialo si te gusta más otro.", "The look of bars, frames and windows. The profile already brings one; change it if you prefer another."))
    end
end

local FILA = 42
function Paginas.modulos(p)
    p.ic = Icono(p, 34, "INV_Misc_Gear_01"); p.ic:SetPoint("TOPLEFT", 0, 0)
    p.t = Linea(p, 16, COL.gold, 44, -1, MID - 230); p.d = Linea(p, 11, COL.muted, 44, -20, MID - 210, 14)
    local function boton(txt, x, v)
        local b = K:Button(p, txt, 78, 22, "dark"); b:SetPoint("TOPRIGHT", x, -6)
        b:SetScript("OnClick", function()
            local pag = M.PAGINAS[I.sub]
            for _, m in ipairs(pag.mods) do if not m.pieza and not I:Bloqueo(m) and not (v and m.contra and I.e.mods[m.contra]) then I:Cambiar(m, v) end end
            I:Refrescar()
        end)
    end
    boton(T("Todo", "All"), -84, true); boton(T("Nada", "None"), 0, false)
    p.filas = {}
    local w = math.floor((MID - 10) / 2)
    local function fila(i)
        local r = p.filas[i]; if r then return r end
        r = CreateFrame("Button", nil, p); r:SetWidth(w); r:SetHeight(FILA - 3)
        r:SetPoint("TOPLEFT", ((i - 1) % 2) * (w + 10), -44 - math.floor((i - 1) / 2) * FILA)
        K:Backdrop(r, { 0.08, 0.07, 0.06, 0.85 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.18 })
        local hl = r:CreateTexture(nil, "HIGHLIGHT"); hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.07); hl:SetAllPoints(r)
        r.box = r:CreateTexture(nil, "ARTWORK"); K:Atlas(r.box, "checkbox-minimal"); r.box:SetWidth(20); r.box:SetHeight(20); r.box:SetPoint("LEFT", 6, 0)
        r.mark = r:CreateTexture(nil, "OVERLAY"); K:Atlas(r.mark, "checkmark-minimal"); r.mark:SetAllPoints(r.box)
        r.n = Linea(r, 12, COL.text, 32, -6, w - 36, 13); r.d = Linea(r, 10, COL.muted, 32, -21, w - 36, 12)
        r.usar = K:Button(r, T("Usar aquí", "Use here"), 74, 18, "dark"); r.usar:SetPoint("RIGHT", -5, 0)
        r.usar:SetScript("OnClick", function() local _, c = M:Bloqueo(r.m); if c then I.e.forzar[c] = not I.e.forzar[c] or nil; I.e.mods[r.m.id] = true; I:Refrescar() end end)
        r:SetScript("OnClick", function() if I:Bloqueo(r.m) then return end; I:Cambiar(r.m, not I.e.mods[r.m.id]); PlaySound(I.e.mods[r.m.id] and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff"); I:Refrescar(r.m.id) end)
        r:SetScript("OnEnter", function() I.mini:Pintar(r.m.id); I:Info(r.m) end)
        r:SetScript("OnLeave", function() I.mini:Pintar(); I:Info() end)
        p.filas[i] = r
        return r
    end
    p.Refresh = function()
        local pag = M.PAGINAS[I.sub]
        p.ic:SetTexture(C.IconPath(pag.icono)); p.t:SetText(pag.titulo); p.d:SetText(pag.desc)
        for i, m in ipairs(pag.mods) do
            local r = fila(i); r.m = m
            local motivo, carpeta = I:Bloqueo(m)
            local on = I.e.mods[m.id] and not motivo
            if on then r.mark:Show() else r.mark:Hide() end
            r.box:SetDesaturated(motivo and true or false); r.box:SetAlpha(motivo and 0.4 or 1)
            local c = motivo and COL.muted or m.pieza and COL.gold or COL.text
            r.n:SetText(m.nombre); r.n:SetTextColor(c[1], c[2], c[3])
            if carpeta then r.usar:Show(); r.usar:SetText(motivo and T("Usar aquí", "Use here") or T("Cedérselo", "Yield")) else r.usar:Hide() end
            r.n:SetWidth(w - 36 - (carpeta and 78 or 0)); r.d:SetWidth(w - 36 - (carpeta and 78 or 0))
            r.d:SetText(motivo and ("|cffd9904a" .. motivo .. "|r") or m.desc)
            r:Show()
        end
        for i = #pag.mods + 1, #p.filas do p.filas[i]:Hide() end
    end
end

function Paginas.ayuda(p)
    local t = Linea(p, 12, COL.text, 0, 0, MID, 30); t:SetText(T("Lo que más se pregunta. Lo tendrás siempre en |cffffd100/cen|r, página «Ayuda», con un botón para cada cosa.", "The most asked things. You will always find them in |cffffd100/cen|r, Help page, with a button for each."))
    local f = CreateFrame("Frame", nil, p); f:SetPoint("TOPLEFT", 0, -34); f:SetWidth(MID); f:SetHeight(400)
    C.Ayuda:Pintar(f, MID, nil, true)
end

function Paginas.listo(p)
    p.t = Linea(p, 20, COL.gold, 0, -4, MID); p.t:SetText(T("Así va a quedar", "This is how it will look"))
    p.card = Tarjeta(p, MID, 270); p.card:SetPoint("TOPLEFT", 0, -40)
    p.b = Linea(p.card, 12, COL.text, 16, -14, MID - 32, 244); p.b:SetSpacing(5)
    p.g = K:Button(p, T("INSTALAR Y RECARGAR", "INSTALL AND RELOAD"), MID, 44, "red"); p.g:SetPoint("TOPLEFT", 0, -324)
    p.g:SetScript("OnClick", function() I:Aplicar() end)
    p.n = Linea(p, 11, COL.muted, 0, -380, MID, 44); p.n:SetText(T("Antes se guarda una copia de tu perfil y de las piezas activas. Si no te convence: |cffffd100/cen deshacer|r.", "Your profile and active pieces are saved first. If you do not like it: |cffffd100/cen undo|r."))
    p.Refresh = function()
        local e, a = I.e, {}
        local function l(k, v) a[#a + 1] = "|cffc8a45a" .. k .. "|r   " .. v end
        local existe = P:Exists(I:Destino())
        l(T("Perfil", "Profile"), I:Destino() .. " |cff9a9284(" .. (e.plantilla == "actual" and T("el que usas", "the one you use") or not existe and T("nuevo", "new") or e.cero and T("empieza de cero", "starts from scratch") or T("ya lo tenías: conserva tus cambios", "you already had it: keeps your changes")) .. ")|r")
        if CUI() and e.mods["addon:Centinela_UI"] then for _, d in ipairs(CUI().DESIGNS) do if d.key == e.diseno then l(T("Diseño", "Design"), d.text) end end end
        local on, n = I:Cuenta(); l(T("Módulos", "Modules"), string.format(T("%d encendidos de %d", "%d on out of %d"), on, n))
        local si, no = {}, {}
        for _, x in ipairs(C.CATALOG) do if x.key ~= "suite" and C:AddonState(x.addon) ~= "missing" then local t = e.mods["addon:" .. x.addon] and si or no; t[#t + 1] = x.title end end
        l(T("Piezas", "Pieces"), #si > 0 and table.concat(si, ", ") or T("ninguna", "none"))
        if #no > 0 then l(T("Se apagan", "Turned off"), table.concat(no, ", ")) end
        local ced, ya = {}, {}
        for _, pag in ipairs(M.PAGINAS) do for _, m in ipairs(pag.mods) do local mot, c = I:Bloqueo(m); if mot and c and not ya[m.id] then ya[m.id] = true; ced[#ced + 1] = m.nombre .. " (" .. mot:gsub("^Lo lleva ", ""):gsub("^Handled by ", "") .. ")" end end end
        if #ced > 0 then l(T("En pausa", "Paused"), table.concat(ced, ", ")) end
        for _, x in ipairs(PIEZAS) do if Estrena(e, x) then a[#a + 1] = "|cffd9904a" .. T("Se enciende una pieza que estaba apagada: tras recargar, el instalador vuelve para que elijas sus módulos.", "A piece that was off is being enabled: after reloading, the installer comes back so you can choose its modules.") .. "|r"; break end end
        p.b:SetText(table.concat(a, "\n"))
    end
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
function I:Info(m)
    local f = self.info
    if m then
        f.t:SetText(m.nombre); f.d:SetText(m.desc)
    else
        local on, n = self:Cuenta()
        f.t:SetText(self:Destino()); f.d:SetText(string.format(T("%d de %d módulos encendidos", "%d of %d modules on"), on, n))
    end
end

function I:Build()
    if self.frame then return self.frame end
    local f = K:Window("CentinelaInstallerFrame", W, H, L.INST_TITLE)
    f:SetFrameStrata("DIALOG"); self.frame = f
    local c = f.content
    local izq = CreateFrame("Frame", nil, c); izq:SetPoint("TOPLEFT", 0, 0); izq:SetPoint("BOTTOMLEFT", 0, 0); izq:SetWidth(LEFT)
    K:Backdrop(izq, { 0.05, 0.045, 0.04, 0.9 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.3 })
    local function nav(alto, tam, x, fn)
        local b = CreateFrame("Button", nil, izq); b:SetWidth(LEFT - 4); b:SetHeight(alto)
        b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetTexture(C.WHITE); b.bg:SetAllPoints(b); b.bg:SetVertexColor(1, 0.82, 0, 0.1)
        local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.07); hl:SetAllPoints(b)
        b.n = K:Text(b, tam); b.n:SetPoint("LEFT", x, 0); b.n:SetWidth(LEFT - x - 40); b.n:SetHeight(tam + 1)
        b.c = K:Text(b, 10, COL.muted); b.c:SetPoint("RIGHT", -8, 0); b.c:SetJustifyH("RIGHT")
        b:SetScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn"); fn() end)
        return b
    end
    self.nav, self.subnav = {}, {}
    for i, s in ipairs(PASOS) do local b = nav(30, 13, 12, function() I:Go(i) end); b.n:SetText(i .. "   " .. s[2]); self.nav[i] = b end
    self.nuevaSub = function(i) local b = nav(22, 11, 30, function() I.sub = i; I:Go(4) end); self.subnav[i] = b; return b end

    local der = CreateFrame("Frame", nil, c); der:SetPoint("TOPRIGHT", -4, 0); der:SetWidth(RIGHT - 6); der:SetHeight(400)
    self.mini = Mini(der); self.mini:SetPoint("TOPLEFT", 0, 0)
    self.info = Tarjeta(der, 208, 76); self.info:SetPoint("TOPLEFT", 0, -126)
    self.info.t = Linea(self.info, 12, COL.gold, 10, -9, 188, 13); self.info.d = Linea(self.info, 11, COL.text, 10, -26, 188, 44)
    local tip = Linea(der, 10, COL.muted, 2, -210, 204, 60); tip:SetText(T("Vista previa: pasa el ratón por un módulo para ver dónde va. Se enciende y se apaga con lo que eliges.", "Preview: hover a module to see where it goes. It lights up with what you choose."))

    self.pages = {}
    for i, s in ipairs(PASOS) do
        local p = CreateFrame("Frame", nil, c); p:SetPoint("TOPLEFT", LEFT + 12, 0); p:SetWidth(MID); p:SetPoint("BOTTOM", 0, 42); p:Hide()
        Paginas[s[1]](p); self.pages[i] = p
    end
    local pie = K:Divider(c); pie:SetPoint("BOTTOMLEFT", LEFT + 12, 38); pie:SetPoint("BOTTOMRIGHT", -4, 38)
    self.skip = K:Button(c, L.INST_SKIP, 110, 26, "dark"); self.skip:SetPoint("BOTTOMLEFT", LEFT + 12, 4); self.skip:SetScript("OnClick", function() I:Finish(true) end)
    self.back = K:Button(c, L.INST_BACK, 110, 26, "dark"); self.back:SetPoint("BOTTOMRIGHT", -132, 4); self.back:SetScript("OnClick", function() I:Mover(-1) end)
    self.next = K:Button(c, L.INST_NEXT, 122, 26, "red"); self.next:SetPoint("BOTTOMRIGHT", -4, 4); self.next:SetScript("OnClick", function() I:Mover(1) end)
    return f
end

function I:Mover(d)
    if self.step == 4 and M.PAGINAS[self.sub + d] then self.sub = self.sub + d; self:Go(4) return end
    if self.step + d == 4 then self.sub = d > 0 and 1 or #M.PAGINAS end
    self:Go(self.step + d)
end

function I:Refrescar(resalta)
    local p = self.pages[self.step]; if p.Refresh then p.Refresh() end
    self.mini:Pintar(resalta); self:Info(resalta and M.POR_ID[resalta])
    for i, pag in ipairs(M.PAGINAS) do local b = self.subnav[i]; if b then local on, n = self:Cuenta(pag); b.c:SetText(on .. "/" .. n) end end
end

function I:Go(step)
    step = math.max(1, math.min(#PASOS, step)); self.step = step
    local y = -8
    for i, b in ipairs(self.nav) do
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 2, y); y = y - 32
        local col = i == step and COL.gold or i < step and COL.good or COL.muted
        b.n:SetTextColor(col[1], col[2], col[3]); if i == step then b.bg:Show() else b.bg:Hide() end
        if i == 4 then
            for j, pag in ipairs(M.PAGINAS) do
                local s = self.subnav[j] or self.nuevaSub(j)
                if step == 4 then
                    s:ClearAllPoints(); s:SetPoint("TOPLEFT", 2, y); y = y - 23
                    s.n:SetText(pag.titulo); local k = j == self.sub and COL.gold or COL.text; s.n:SetTextColor(k[1], k[2], k[3])
                    if j == self.sub then s.bg:Show() else s.bg:Hide() end
                    s:Show()
                else s:Hide() end
            end
            if step == 4 then y = y - 6 end
        end
    end
    for i, p in ipairs(self.pages) do if i == step then p:Show() else p:Hide() end end
    if step == 1 then self.back:Disable() else self.back:Enable() end
    if step == #PASOS then self.next:Hide() else self.next:Show() end
    self:Refrescar()
end

function I:Show(paso, seguir)
    if InCombatLockdown() then C:Print(L.INST_COMBAT) return end
    self.e = { plantilla = "actual", personal = false, cero = false, forzar = {}, mods = {} }
    if seguir then
        self.e.nuevas = {}
        for x in pairs(seguir.piezas) do
            if x == "Centinela_UI" then self.e.nuevas.ui, self.e.nuevas.pz = true, true
            elseif x == "Centinela_BossMods" then self.e.nuevas.bm = true elseif x == "Centinela_Banda" then self.e.nuevas.banda = true end
        end
        -- con un perfil que ya existía no se imponen los ajustes de la casa
        if seguir.cero and PL.POR_ID[seguir.plantilla] then self.e.plantilla, self.e.personal = seguir.plantilla, seguir.personal else self.e.nuevas = nil end
    elseif not C.db.global.installed then self.e.plantilla = PL:Sugerida() end
    self:Cargar()
    self:Build()
    self.sub = 1
    if seguir and seguir.piezas.Centinela_UI then for i, p in ipairs(M.PAGINAS) do if p.id == "barras" then self.sub = i end end end
    self.frame:SetScale(math.max(0.6, math.min(1, (UIParent:GetHeight() - 20) / H, (UIParent:GetWidth() - 20) / W)))
    self.frame:Show()
    self:Go(paso or 1)
end

function I:Finish(skipped)
    C.db.global.installed = true
    self.frame:Hide()
    if skipped then C:Print(L.INST_SKIPPED) end
end

--- Al entrar: si se encendió una pieza que estaba apagada, falta elegir lo suyo
C:Listen("PLAYER_LOGIN", function()
    C:After(3, function()
        local s = C.db and C.db.global.seguir
        if type(s) ~= "table" or type(s.piezas) ~= "table" or InCombatLockdown() then return end
        C.db.global.seguir = nil
        I:Show(4, s)
        C:Print(T("la pieza nueva ya está encendida. Elige sus módulos e instala para terminar.", "the new piece is on. Choose its modules and install to finish."))
    end)
end)
