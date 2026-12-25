--[[
    Centinela Marcos de Banda - páginas del centro de control
      Marcos de Banda (general) · Disposición (+ una página por tamaño) · Aspecto · Indicadores (+ una por indicador,
      con su lista de estados y prioridades) · Estados (colores y umbrales) · Estados propios · Debuffs de banda · Clics
]]
local _, NS = ...
local B = NS.B
local L = NS.L
local E = B.Estados
local C = Centinela
local K = C.Kit
local COL = K.COLORS

local W = 620

-- Cambios que tocan las cabeceras seguras: se rehace todo; el resto solo se repinta
local function Rehacer(ruta)
    ruta = ruta or ""
    if ruta:find("^banda%.tamanos") or ruta:find("orientacion") or ruta:find("esquina") or ruta:find("espacio")
        or ruta:find("escala") or ruta == "banda.activo" or ruta:find("ordenNombre") then
        B:Reconfigurar()
    else
        B:Repintar()
    end
end

local PUNTOS = {
    { value = "TOPLEFT", text = "Arriba izquierda" }, { value = "TOP", text = "Arriba" }, { value = "TOPRIGHT", text = "Arriba derecha" },
    { value = "LEFT", text = "Izquierda" }, { value = "CENTER", text = "Centro" }, { value = "RIGHT", text = "Derecha" },
    { value = "BOTTOMLEFT", text = "Abajo izquierda" }, { value = "BOTTOM", text = "Abajo" }, { value = "BOTTOMRIGHT", text = "Abajo derecha" },
}
local DIRS = { { value = "RIGHT", text = "Hacia la derecha" }, { value = "LEFT", text = "Hacia la izquierda" },
    { value = "UP", text = "Hacia arriba" }, { value = "DOWN", text = "Hacia abajo" } }

-------------------------------------------------------------------------------
-- Selector de color
-------------------------------------------------------------------------------
local function ElegirColor(get, set)
    local r, g, b, a = B.Color(get())
    local function Aplicar(prev)
        local nr, ng, nb, na
        if prev then nr, ng, nb, na = prev.r, prev.g, prev.b, prev.a
        else nr, ng, nb = ColorPickerFrame:GetColorRGB(); na = 1 - (OpacitySliderFrame:GetValue() or 0) end
        set({ r = nr, g = ng, b = nb, a = na })
    end
    ColorPickerFrame.hasOpacity = true
    ColorPickerFrame.opacity = 1 - (a or 1)
    ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }
    ColorPickerFrame.func = function() Aplicar() end
    ColorPickerFrame.opacityFunc = function() Aplicar() end
    ColorPickerFrame.cancelFunc = function(prev) Aplicar(prev or ColorPickerFrame.previousValues) end
    ColorPickerFrame:SetColorRGB(r, g, b)
    ColorPickerFrame:Hide()
    ShowUIPanel(ColorPickerFrame)
    ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
end

local function Muestra(parent)
    local sw = CreateFrame("Button", nil, parent)
    sw:SetWidth(18); sw:SetHeight(18)
    K:Backdrop(sw, { 1, 1, 1, 1 }, { 0, 0, 0, 1 })
    return sw
end

-------------------------------------------------------------------------------
-- Editor de estados de un indicador (lista con casilla, color y flechas de prioridad)
-------------------------------------------------------------------------------
local function Compatibles(ind)
    local cap = B.ACEPTA[ind.tipo]
    local c = B:P().indicadores[ind.key]
    local out = {}
    for _, d in ipairs(E.lista) do
        if d.capac and d.capac[cap] then
            local asignado = c.estados[d.key]
            if not d.clase or d.clase == B.CLASE or asignado then out[#out + 1] = d end
        end
    end
    return out
end

local function Ordenados(ind)
    local c = B:P().indicadores[ind.key]
    local lista = Compatibles(ind)
    table.sort(lista, function(a, b)
        local pa, pb = c.estados[a.key], c.estados[b.key]
        pa = pa and tonumber(pa) or nil; pb = pb and tonumber(pb) or nil
        if pa and pb then if pa ~= pb then return pa > pb end return a.key < b.key end
        if pa then return true end
        if pb then return false end
        if (a.grupo or "") ~= (b.grupo or "") then return (a.grupo or "") < (b.grupo or "") end
        return a.nombre < b.nombre
    end)
    return lista
end

local function Activos(c)
    local t = {}
    for k, v in pairs(c.estados) do if v then t[#t + 1] = { k = k, p = tonumber(v) or 0 } end end
    table.sort(t, function(a, b) if a.p ~= b.p then return a.p > b.p end return a.k < b.k end)
    return t
end

-- Renumera las prioridades (100, 90, 80...) en el orden dado
local function Renumerar(c, orden)
    for i, k in ipairs(orden) do c.estados[k] = math.max(1, 100 - (i - 1) * 10) end
end

local function Mover(c, key, paso)
    local act = Activos(c)
    local orden = {}
    for i, x in ipairs(act) do orden[i] = x.k end
    for i, k in ipairs(orden) do
        if k == key then
            local j = i + paso
            if j >= 1 and j <= #orden then orden[i], orden[j] = orden[j], orden[i] end
            break
        end
    end
    Renumerar(c, orden)
end

local function EditorEstados(ind)
    return function(parent)
        local filas = {}
        local FILA = 24
        local titulo = K:Text(parent, 11, COL.muted)
        titulo:SetPoint("TOPLEFT", 0, 0)
        titulo:SetWidth(W)
        titulo:SetText("Marca los estados que quieres en este indicador. Si hay varios activos a la vez, gana el de más arriba (usa las flechas para ordenar).")
        local y0 = -32

        local function Pintar()
            local c = B:P().indicadores[ind.key]
            local lista = Ordenados(ind)
            local act = Activos(c)
            for i, d in ipairs(lista) do
                local f = filas[i]
                if not f then
                    f = CreateFrame("Frame", nil, parent)
                    f:SetWidth(W); f:SetHeight(FILA - 2)
                    f:SetPoint("TOPLEFT", 0, y0 - (i - 1) * FILA)
                    f.bg = f:CreateTexture(nil, "BACKGROUND")
                    f.bg:SetAllPoints(f); f.bg:SetTexture(B.WHITE)
                    f.check = K:Check(f, "", function() return f.d and B:P().indicadores[ind.key].estados[f.d.key] and true or false end, function(v)
                        local cc = B:P().indicadores[ind.key]
                        if v then
                            local min = 101
                            for _, x in ipairs(Activos(cc)) do if x.p < min then min = x.p end end
                            cc.estados[f.d.key] = (min == 101) and 50 or math.max(1, min - 5)
                        else
                            cc.estados[f.d.key] = false
                        end
                        Rehacer(); parent.Refresh()
                    end)
                    f.check:SetPoint("LEFT", 4, 0)
                    f.check:SetWidth(330)
                    f.grupo = K:Text(f, 11, COL.muted)
                    f.grupo:SetPoint("LEFT", 340, 0)
                    f.sw = Muestra(f)
                    f.sw:SetPoint("LEFT", 450, 0)
                    f.sw:SetScript("OnClick", function()
                        local cfg = E:Cfg(f.d.key)
                        ElegirColor(function() return cfg.color end, function(col) cfg.color = col; Rehacer(); parent.Refresh() end)
                    end)
                    f.arriba = K:Button(f, "", 26, 20, "dark")
                    f.arriba:SetPoint("LEFT", 480, 0)
                    f.abajo = K:Button(f, "", 26, 20, "dark")
                    f.abajo:SetPoint("LEFT", f.arriba, "RIGHT", 4, 0)
                    for _, bt in ipairs({ f.arriba, f.abajo }) do
                        local fl = bt:CreateTexture(nil, "OVERLAY")
                        fl:SetWidth(16); fl:SetHeight(16); fl:SetPoint("CENTER")
                        fl:SetTexture(bt == f.arriba and "Interface\\ChatFrame\\UI-ChatIcon-ScrollUp-Up" or "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
                        fl:SetTexCoord(0.2, 0.8, 0.2, 0.8)
                    end
                    f.arriba:SetScript("OnClick", function() Mover(B:P().indicadores[ind.key], f.d.key, -1); Rehacer(); parent.Refresh() end)
                    f.abajo:SetScript("OnClick", function() Mover(B:P().indicadores[ind.key], f.d.key, 1); Rehacer(); parent.Refresh() end)
                    f.prio = K:Text(f, 11, COL.gold)
                    f.prio:SetPoint("LEFT", f.abajo, "RIGHT", 8, 0)
                    filas[i] = f
                end
                f.d = d
                local on = c.estados[d.key] and true or false
                f.check.label:SetText(d.nombre)
                f.check:Refresh()
                f.grupo:SetText(d.grupo or "")
                f.bg:SetVertexColor(1, 0.82, 0, on and 0.06 or 0)
                local cfg = E:Cfg(d.key)
                if cfg.color then
                    f.sw:Show(); f.sw.cenBackdrop:SetColors({ B.Color(cfg.color) })
                else
                    f.sw:Hide()
                end
                if on then
                    f.arriba:Show(); f.abajo:Show()
                    local pos
                    for k, x in ipairs(act) do if x.k == d.key then pos = k end end
                    f.prio:SetText(pos and ("#" .. pos) or "")
                else
                    f.arriba:Hide(); f.abajo:Hide(); f.prio:SetText("")
                end
                f:Show()
            end
            for i = #lista + 1, #filas do filas[i]:Hide() end
        end
        parent.Refresh = function() Pintar() end
        Pintar()
        return 40 + (#Compatibles(ind) + 6) * FILA
    end
end

-------------------------------------------------------------------------------
-- Caja de texto con botón de guardar
-------------------------------------------------------------------------------
local function CajaTexto(titulo, ayuda, get, set, alto)
    return function(parent)
        local t = K:Text(parent, 12)
        t:SetPoint("TOPLEFT", 0, 0)
        t:SetText(titulo)
        local h = K:Text(parent, 11, COL.muted)
        h:SetPoint("TOPLEFT", 0, -18); h:SetWidth(W)
        h:SetText(ayuda or "")
        local hh = math.ceil(h:GetStringHeight()) + 24
        local area
        if (alto or 26) > 30 then
            area = K:TextArea(parent)
            area:SetWidth(W); area:SetHeight(alto)
        else
            area = K:EditBox(parent, 420, 26)
        end
        area:SetPoint("TOPLEFT", 0, -hh)
        local ok = K:Button(parent, "Guardar", 110, 26, "red")
        if (alto or 26) > 30 then ok:SetPoint("TOPLEFT", area, "BOTTOMLEFT", 0, -6) else ok:SetPoint("LEFT", area, "RIGHT", 8, 0) end
        ok:SetScript("OnClick", function()
            set(area:GetText() or "")
            if area.ClearFocus then area:ClearFocus() end
            if area.edit then area.edit:ClearFocus() end
            Rehacer()
        end)
        parent.Refresh = function() area:SetText(get() or "") end
        parent.Refresh()
        return hh + (alto or 26) + ((alto or 26) > 30 and 40 or 6)
    end
end

-------------------------------------------------------------------------------
-- Estados propios
-------------------------------------------------------------------------------
local function PaginaPropios(parent)
    local y = 0
    local intro = K:Text(parent, 12, COL.muted)
    intro:SetPoint("TOPLEFT", 0, y); intro:SetWidth(W)
    intro:SetText("Crea tus propios estados de beneficio o perjuicio (como en Grid2): escribe los hechizos por nombre o ID separados por punto y coma. Luego ponlos en el indicador que quieras.")
    y = y - math.ceil(intro:GetStringHeight()) - 12

    local form = { tipo = "buff", mio = true, falta = false, color = { r = 0.3, g = 0.8, b = 1, a = 1 } }
    local nombre = K:EditBox(parent, 220, 26)
    nombre:SetPoint("TOPLEFT", 0, y - 16)
    local ln = K:Text(parent, 11, COL.muted); ln:SetPoint("BOTTOMLEFT", nombre, "TOPLEFT", 0, 2); ln:SetText("Nombre del estado")
    local hech = K:EditBox(parent, 380, 26)
    hech:SetPoint("LEFT", nombre, "RIGHT", 12, 0)
    local lh = K:Text(parent, 11, COL.muted); lh:SetPoint("BOTTOMLEFT", hech, "TOPLEFT", 0, 2); lh:SetText("Hechizos (nombre o ID; separados por ;)")
    y = y - 52
    local tipo = K:Dropdown(parent, "Tipo", { { value = "buff", text = "Beneficio" }, { value = "debuff", text = "Perjuicio" } },
        function() return form.tipo end, function(v) form.tipo = v end)
    tipo:SetWidth(180); tipo:SetPoint("TOPLEFT", 0, y)
    local mio = K:Check(parent, "Solo los que lanzo yo", function() return form.mio end, function(v) form.mio = v end)
    mio:SetPoint("TOPLEFT", 200, y - 18)
    local falta = K:Check(parent, "Avisar cuando FALTA", function() return form.falta end, function(v) form.falta = v end)
    falta:SetPoint("TOPLEFT", 400, y - 18); falta:SetWidth(200)
    y = y - 54
    local sw = Muestra(parent)
    sw:SetPoint("TOPLEFT", 0, y)
    local lsw = K:Text(parent, 12); lsw:SetPoint("LEFT", sw, "RIGHT", 8, 0); lsw:SetText("Color")
    local function PintarSw() sw.cenBackdrop:SetColors({ B.Color(form.color) }) end
    sw:SetScript("OnClick", function() ElegirColor(function() return form.color end, function(c) form.color = c; PintarSw() end) end)
    PintarSw()
    local crear = K:Button(parent, "Crear estado", 160, 26, "red")
    crear:SetPoint("TOPLEFT", 200, y + 4)
    y = y - 40

    local lista = K:Text(parent, 14, COL.gold)
    lista:SetPoint("TOPLEFT", 0, y); lista:SetText("Tus estados")
    local div = K:Divider(parent); div:SetPoint("TOPLEFT", 0, y - 20); div:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 30
    local filas = {}
    local yLista = y

    local function Pintar()
        local p = B:P()
        local ids = {}
        for id in pairs(p.propios) do ids[#ids + 1] = id end
        table.sort(ids)
        for i, id in ipairs(ids) do
            local c = p.propios[id]
            local f = filas[i]
            if not f then
                f = CreateFrame("Frame", nil, parent)
                f:SetWidth(W); f:SetHeight(24)
                f:SetPoint("TOPLEFT", 0, yLista - (i - 1) * 26)
                f.t = K:Text(f, 12); f.t:SetPoint("LEFT", 4, 0); f.t:SetWidth(480); f.t:SetJustifyH("LEFT")
                f.del = K:Button(f, "Borrar", 90, 22, "dark"); f.del:SetPoint("RIGHT", 0, 0)
                filas[i] = f
            end
            f.t:SetText(string.format("|cffffd100%s|r  |cff9a8f7a%s%s%s|r  %s", c.nombre or id,
                c.tipo == "debuff" and "perjuicio" or "beneficio", c.mio and ", míos" or "", c.falta and ", si falta" or "", c.hechizos or ""))
            f.del:SetScript("OnClick", function()
                C:Confirm("¿Borrar el estado «" .. (c.nombre or id) .. "»?", function() E:BorrarPropio(id); Rehacer(); Pintar() end)
            end)
            f:Show()
        end
        for i = #ids + 1, #filas do filas[i]:Hide() end
    end

    crear:SetScript("OnClick", function()
        local n = strtrim(nombre:GetText() or "")
        local h = strtrim(hech:GetText() or "")
        if n == "" or h == "" then B:Print("Pon un nombre y al menos un hechizo."); return end
        local p = B:P()
        local id = 1
        while p.propios[tostring(id)] do id = id + 1 end
        id = tostring(id)
        p.propios[id] = { nombre = n, tipo = form.tipo, hechizos = h, mio = form.mio, falta = form.falta, color = form.color }
        E:PrepararPropios()
        E:Cfg("p_" .. id).color = form.color
        Rehacer()
        nombre:SetText(""); hech:SetText("")
        Pintar()
        B:Print("Estado «" .. n .. "» creado. Añádelo a un indicador en Indicadores.")
    end)
    parent.Refresh = Pintar
    Pintar()
    return -yLista + 26 * 12
end

-------------------------------------------------------------------------------
-- Clics
-------------------------------------------------------------------------------
local function PaginaClics(parent)
    local Kc = B.Clics
    local y = 0
    local intro = K:Text(parent, 12, COL.muted)
    intro:SetPoint("TOPLEFT", 0, y); intro:SetWidth(W)
    intro:SetText("Elige qué hace cada clic sobre un marco: seleccionar, abrir el menú, lanzar un hechizo sobre esa unidad o una macro. Los cambios se aplican al salir de combate.")
    y = y - math.ceil(intro:GetStringHeight()) - 10
    local form = { mod = "", btn = "1", tipo = "spell" }
    local dm = K:Dropdown(parent, "Tecla", Kc.MODS, function() return form.mod end, function(v) form.mod = v end)
    dm:SetWidth(140); dm:SetPoint("TOPLEFT", 0, y)
    local db = K:Dropdown(parent, "Botón", Kc.BOTONES, function() return form.btn end, function(v) form.btn = v end)
    db:SetWidth(120); db:SetPoint("TOPLEFT", 150, y)
    local dt = K:Dropdown(parent, "Acción", Kc.TIPOS, function() return form.tipo end, function(v) form.tipo = v end)
    dt:SetWidth(160); dt:SetPoint("TOPLEFT", 280, y)
    y = y - 52
    local val = K:EditBox(parent, 440, 26)
    val:SetPoint("TOPLEFT", 0, y)
    local lv = K:Text(parent, 11, COL.muted); lv:SetPoint("BOTTOMLEFT", val, "TOPLEFT", 0, 2); lv:SetText("Hechizo (nombre exacto) o texto de la macro")
    local poner = K:Button(parent, "Guardar clic", 150, 26, "red")
    poner:SetPoint("LEFT", val, "RIGHT", 8, 0)
    y = y - 40
    local t = K:Text(parent, 14, COL.gold); t:SetPoint("TOPLEFT", 0, y); t:SetText("Clics configurados")
    local div = K:Divider(parent); div:SetPoint("TOPLEFT", 0, y - 20); div:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 30
    local yLista = y
    local filas = {}
    local function Texto(lista, v)
        for _, o in ipairs(lista) do if o.value == v then return o.text end end
        return v
    end
    local function Pintar()
        local lista = Kc:Lista()
        for i, e in ipairs(lista) do
            local f = filas[i]
            if not f then
                f = CreateFrame("Frame", nil, parent)
                f:SetWidth(W); f:SetHeight(24)
                f:SetPoint("TOPLEFT", 0, yLista - (i - 1) * 26)
                f.t = K:Text(f, 12); f.t:SetPoint("LEFT", 4, 0); f.t:SetWidth(500); f.t:SetJustifyH("LEFT")
                f.del = K:Button(f, "Quitar", 90, 22, "dark"); f.del:SetPoint("RIGHT", 0, 0)
                filas[i] = f
            end
            local quien = (e.mod ~= "" and (Texto(Kc.MODS, e.mod) .. " + ") or "") .. "clic " .. strlower(Texto(Kc.BOTONES, e.btn))
            local que = Texto(Kc.TIPOS, e.tipo) .. ((e.valor and e.valor ~= "") and (": |cffffffff" .. e.valor .. "|r") or "")
            f.t:SetText("|cffffd100" .. quien .. "|r  →  " .. que)
            f.del:SetScript("OnClick", function() Kc:Quitar(e.clave); Pintar() end)
            f:Show()
        end
        for i = #lista + 1, #filas do filas[i]:Hide() end
    end
    poner:SetScript("OnClick", function()
        local v = strtrim(val:GetText() or "")
        if (form.tipo == "spell" or form.tipo == "macro") and v == "" then B:Print("Escribe el hechizo o la macro."); return end
        Kc:Poner(form.mod, form.btn, form.tipo, v)
        val:SetText("")
        Pintar()
    end)
    parent.Refresh = Pintar
    Pintar()
    return -yLista + 26 * 16
end

-------------------------------------------------------------------------------
-- Estados: colores y umbrales
-------------------------------------------------------------------------------
local CAMPOS = {
    color = "color", color1 = "color con amenaza alta", color2 = "color si casi la quitas", color3 = "color con el aggro",
    mascota = "color de las mascotas",
}

local function PaginaEstados(O)
    O:Text("estados", "Colores y umbrales de cada estado. Qué estado sale en cada sitio se elige en Indicadores.")
    local grupos, orden = {}, {}
    for _, d in ipairs(E.lista) do
        if not d.propio and (not d.clase or d.clase == B.CLASE) and d.cfg and next(d.cfg) then
            local g = d.grupo or "Otros"
            if not grupos[g] then grupos[g] = {}; orden[#orden + 1] = g end
            table.insert(grupos[g], d)
        end
    end
    for _, g in ipairs(orden) do
        O:Section("estados", g)
        for _, d in ipairs(grupos[g]) do
            local base = "banda.estados." .. d.key .. "."
            local campos = {}
            for k in pairs(d.cfg) do campos[#campos + 1] = k end
            table.sort(campos)
            for _, k in ipairs(campos) do
                local v = d.cfg[k]
                if type(v) == "table" then
                    O:Color("estados", d.nombre .. ": " .. (CAMPOS[k] or k), base .. k)
                elseif k == "umbral" then
                    O:Slider("estados", d.nombre .. ": umbral (0 a 1)", base .. k, 0, 1, 0.05)
                elseif k == "minimo" then
                    O:Slider("estados", d.nombre .. ": nivel mínimo (1 a 3)", base .. k, 1, 3, 1)
                elseif k == "soloFuera" then
                    O:Toggle("estados", d.nombre .. ": solo fuera de combate", base .. k)
                elseif k == "ocultarLlena" then
                    O:Toggle("estados", d.nombre .. ": ocultar con la vida llena", base .. k)
                elseif k == "colorTipo" then
                    O:Toggle("estados", d.nombre .. ": color según el tipo (magia, maldición...)", base .. k)
                elseif k == "dano" then
                    O:Toggle("estados", d.nombre .. ": mostrar también el de daño", base .. k)
                elseif k == "soloDisipables" then
                    O:Toggle("estados", d.nombre .. ": solo los que puedo disipar", base .. k)
                elseif k == "hechizo" then
                    O:Custom("estados", CajaTexto("Fuera de alcance: hechizo para medir",
                        "Vacío = alcance de grupo del juego (unos 40 m). Pon un hechizo de sanación para medir con su alcance exacto.",
                        function() return E:Cfg("rango").hechizo end, function(t) E:Cfg("rango").hechizo = strtrim(t) end))
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Registro en el centro de control
-------------------------------------------------------------------------------
C:RegisterAddon{
    key = "banda", title = L.TITULO, icon = "Spell_Holy_PrayerOfHealing02", order = 25,
    addon = "Centinela_Banda", version = B.VERSION, desc = L.DESC,
    onChange = function(ruta)
        if ruta == "banda.ocultarBlizzard" then
            if B:P().ocultarBlizzard then B.Marcos:OcultarBlizzard() else C:AskReload() end
            return
        end
        Rehacer(ruta)
    end,
    pages = function(O)
        -- General
        O:Page{ key = "general", title = L.P_GENERAL, icon = "Spell_Holy_PrayerOfHealing02" }
        O:Text("general", "Marcos de banda y grupo al estilo Grid: cada indicador (esquinas, lados, iconos, textos, borde, colores) "
            .. "enseña el estado activo de más prioridad. Ajusta el aspecto con el modo de prueba sin estar en banda.")
        O:Section("general", "Prueba y posición")
        O:Button("general", "Prueba de 5", function() B.Prueba:Alternar(5) end)
        O:Button("general", "Prueba de 10", function() B.Prueba:Alternar(10) end)
        O:Button("general", "Prueba de 25", function() B.Prueba:Alternar(25) end)
        O:Button("general", "Prueba de 40", function() B.Prueba:Alternar(40) end)
        O:Button("general", "Mover (modo edición)", function() C.EditMode:Toggle(true) end)
        O:Section("general", "General")
        O:Toggle("general", "Activar los marcos de banda", "banda.activo")
        O:Toggle("general", "Ocultar los marcos de grupo del juego", "banda.ocultarBlizzard",
            "Para volver a verlos al quitar esta opción hace falta recargar la interfaz.")
        O:Select("general", "Información al pasar el ratón", "banda.tooltip", {
            { value = "siempre", text = "Siempre" }, { value = "fuera", text = "Solo fuera de combate" }, { value = "nunca", text = "Nunca" } })
        O:Slider("general", "Escala", "banda.escala", 0.5, 2, 0.05)
        O:Text("general", "|cff9a8f7aAtajos: /cen banda, /cbanda prueba 25. " .. C.AUTHOR .. "|r")

        -- Disposición
        O:Page{ key = "disposicion", title = L.P_DISP, icon = "INV_Misc_GroupNeedMore" }
        O:Text("disposicion", "Cómo se colocan los marcos. Cada tamaño de grupo tiene su propia disposición, tamaño de marco y grupos.")
        O:Select("disposicion", "Orientación", "banda.orientacion", {
            { value = "vertical", text = "Cada grupo en una columna" }, { value = "horizontal", text = "Cada grupo en una fila" } })
        O:Select("disposicion", "Crecen desde la esquina", "banda.esquina", {
            { value = "TOPLEFT", text = "Arriba izquierda" }, { value = "TOPRIGHT", text = "Arriba derecha" },
            { value = "BOTTOMLEFT", text = "Abajo izquierda" }, { value = "BOTTOMRIGHT", text = "Abajo derecha" } })
        O:Slider("disposicion", "Espacio entre marcos", "banda.espacio", 0, 12, 1)
        O:Slider("disposicion", "Espacio entre grupos", "banda.espacioGrupos", 0, 30, 1)
        O:Toggle("disposicion", "Ordenar por nombre dentro de cada grupo", "banda.ordenNombre")
        local DISP = {
            { value = "grupo", text = L.D_grupo }, { value = "clase", text = L.D_clase }, { value = "rol", text = L.D_rol },
            { value = "nombre", text = L.D_nombre }, { value = "unico", text = L.D_unico },
        }
        for _, tam in ipairs({ "solo", "grupo", "b10", "b25", "b40" }) do
            local pk = "disp_" .. tam
            O:Page{ key = pk, title = L["T_" .. tam], parent = "disposicion", icon = "INV_Misc_GroupLooking" }
            local base = "banda.tamanos." .. tam .. "."
            O:Toggle(pk, "Mostrar los marcos en este tamaño", base .. "mostrar")
            O:Select(pk, "Disposición", base .. "disposicion", DISP)
            O:Slider(pk, "Ancho del marco", base .. "ancho", 30, 160, 1)
            O:Slider(pk, "Alto del marco", base .. "alto", 14, 100, 1)
            if tam ~= "solo" and tam ~= "grupo" then
                O:Slider(pk, "Grupos que se ven (1 a N)", base .. "grupos", 1, 8, 1)
            end
            O:Toggle(pk, "Mostrar mascotas", base .. "mascotas")
            if tam == "b10" or tam == "b25" or tam == "b40" then
                O:Text(pk, "|cff9a8f7aPor rol: los tanques y sanadores salen del buscador de grupos o del tanque principal; el resto va a daño. Si alguien entra en combate, se coloca al salir.|r")
            end
        end

        -- Aspecto
        O:Page{ key = "aspecto", title = L.P_ASPECTO, icon = "INV_Misc_Paintbrush" }
        local A = "banda.aspecto."
        O:Section("aspecto", "Barras")
        O:Select("aspecto", "Textura", A .. "textura", function() return B.Indicadores:ListaTexturas() end)
        O:Toggle("aspecto", "Barra de vida vertical (crece hacia arriba, como Grid)", A .. "vertical")
        O:Toggle("aspecto", "Invertir colores (barra oscura y el color de clase en lo que falta)", A .. "invertir")
        O:Color("aspecto", "Color del fondo", A .. "fondo")
        O:Slider("aspecto", "Grosor del borde", A .. "borde", 0, 4, 1)
        O:Color("aspecto", "Color del borde sin estado", A .. "bordeColor")
        O:Slider("aspecto", "Transparencia fuera de alcance", A .. "alfaRango", 0.05, 1, 0.05)
        O:Section("aspecto", "Poder")
        O:Select("aspecto", "Barra de poder", A .. "poder", {
            { value = "nunca", text = "Nunca" }, { value = "mana", text = "Solo maná" }, { value = "todos", text = "Todos (maná, ira, energía, poder rúnico)" } })
        O:Slider("aspecto", "Alto de la barra de poder", A .. "poderAlto", 1, 10, 1)
        O:Section("aspecto", "Sanación entrante y absorciones")
        O:Toggle("aspecto", "Sanación entrante (necesita LibHealComm, viene con Centinela UI)", A .. "sanacion")
        O:Color("aspecto", "Color de la sanación entrante", A .. "sanacionColor")
        O:Toggle("aspecto", "Escudos de absorción (AbsorbsMonitor)", A .. "absorcion")
        O:Color("aspecto", "Color de las absorciones", A .. "absorcionColor")
        O:Section("aspecto", "Textos e iconos")
        O:Slider("aspecto", "Tamaño de letra", A .. "fuente", 6, 18, 1)
        O:Select("aspecto", "Contorno de la letra", A .. "contorno", {
            { value = "", text = "Sin contorno" }, { value = "OUTLINE", text = "Contorno" }, { value = "THICKOUTLINE", text = "Contorno grueso" } })
        O:Slider("aspecto", "Letras del nombre", A .. "letras", 2, 20, 1)
        O:Slider("aspecto", "Tamaño de los cuadros de esquina", A .. "cuadro", 3, 16, 1)
        O:Toggle("aspecto", "Espiral de tiempo en los iconos", A .. "espiral")
        O:Toggle("aspecto", "Número de acumulaciones en los iconos", A .. "pilas")

        -- Indicadores
        O:Page{ key = "indicadores", title = L.P_IND, icon = "INV_Misc_Gem_Variety_01" }
        for _, ind in ipairs(B.IND) do
            local pk = "ind_" .. ind.key
            O:Page{ key = pk, title = ind.nombre, parent = "indicadores" }
            local base = "banda.indicadores." .. ind.key .. "."
            O:Toggle(pk, "Indicador encendido", base .. "activo")
            if ind.tipo == "texto" or ind.tipo == "icono" or ind.tipo == "iconos" or ind.tipo == "cuadro" then
                O:Select(pk, "Posición", base .. "punto", PUNTOS)
                O:Slider(pk, "Desplazamiento horizontal", base .. "x", -40, 40, 1)
                O:Slider(pk, "Desplazamiento vertical", base .. "y", -40, 40, 1)
            end
            if ind.tipo == "icono" or ind.tipo == "iconos" or ind.tipo == "cuadro" then
                O:Slider(pk, "Tamaño (0 = el general)", base .. "tam", 0, 40, 1)
            end
            if ind.tipo == "iconos" then
                O:Slider(pk, "Iconos como máximo", base .. "max", 1, 8, 1)
                O:Select(pk, "Dirección", base .. "dir", DIRS)
            end
            O:Section(pk, "Estados de este indicador")
            O:Custom(pk, EditorEstados(ind))
        end

        -- Estados
        O:Page{ key = "estados", title = L.P_EST, icon = "Spell_Holy_SealOfWisdom" }
        PaginaEstados(O)

        O:Page{ key = "propios", title = L.P_PERS, icon = "INV_Inscription_Scroll" }
        O:Custom("propios", PaginaPropios)

        -- Debuffs de banda
        O:Page{ key = "debuffs", title = L.P_DEBUFFS, icon = "Spell_Shadow_AbominationExplosion" }
        O:Text("debuffs", "Perjuicios importantes de los jefes con prioridad (idea de Grid2 RaidDebuffs). Salen en el icono central "
            .. "con su tiempo y acumulaciones. Hay listas para Ciudadela, Sagrario Rubí, Prueba del Cruzado, Ulduar, Naxxramas, "
            .. "Ojo de la Eternidad, Sagrario Obsidiana, Archavon, Fuente del Sol, Templo Oscuro, Hyjal, Serpiente, El Ojo y Karazhan.")
        O:Toggle("debuffs", "Activar los debuffs de banda", "banda.debuffsBanda.activo")
        O:Custom("debuffs", function(parent)
            local t = K:Text(parent, 12, COL.gold)
            t:SetPoint("TOPLEFT", 0, 0); t:SetWidth(W)
            parent.Refresh = function()
                local inst = E.instancia
                t:SetText(inst and ("Ahora: |cffffffff" .. inst.nombre .. "|r (" .. (#inst.hechizos / 2) .. " perjuicios)") or "Ahora: fuera de una banda con lista.")
            end
            parent.Refresh()
            return 20
        end)
        O:Custom("debuffs", CajaTexto("Añadir perjuicios", "Nombres o IDs separados por punto y coma. Valen en cualquier sitio.",
            function() return B:P().debuffsBanda.extra end, function(v) B:P().debuffsBanda.extra = v end, 70))
        O:Custom("debuffs", CajaTexto("No mostrar estos", "Nombres o IDs separados por punto y coma.",
            function() return B:P().debuffsBanda.ignorar end, function(v) B:P().debuffsBanda.ignorar = v end, 50))

        -- Clics
        O:Page{ key = "clics", title = L.P_CLICS, icon = "INV_Gauntlets_04" }
        O:Custom("clics", PaginaClics)
    end,
}
