--[[
    Centinela Marcos de Banda - clics para lanzar
    Cada combinación (modificador + botón del ratón) hace una acción sobre la unidad del marco:
    seleccionar, menú, lanzar un hechizo o una macro. Se aplica fuera de combate (atributos seguros).
]]
local _, NS = ...
local B = NS.B

local K = { usados = {} }
B.Clics = K

K.MODS = {
    { value = "", text = "Sin tecla" },
    { value = "shift-", text = "Mayús" },
    { value = "ctrl-", text = "Ctrl" },
    { value = "alt-", text = "Alt" },
    { value = "alt-ctrl-", text = "Ctrl + Alt" },
    { value = "alt-shift-", text = "Alt + Mayús" },
    { value = "ctrl-shift-", text = "Ctrl + Mayús" },
}
K.BOTONES = {
    { value = "1", text = "Izquierdo" }, { value = "2", text = "Derecho" }, { value = "3", text = "Central" },
    { value = "4", text = "Botón 4" }, { value = "5", text = "Botón 5" },
}
K.TIPOS = {
    { value = "target", text = "Seleccionar" },
    { value = "menu", text = "Menú de la unidad" },
    { value = "spell", text = "Lanzar hechizo" },
    { value = "macro", text = "Macro (texto)" },
    { value = "none", text = "Nada" },
}

function K:AplicarBoton(b)
    if InCombatLockdown() then return end
    for attr in pairs(self.usados) do b:SetAttribute(attr, nil) end
    local p = B:P()
    if not p then return end
    for clave, c in pairs(p.clics) do
        if type(c) == "table" then
            local mod, btn = clave:match("^(.-)|(%d)$")
            if mod and btn then
                local tipo = c.tipo or "none"
                if tipo == "target" or tipo == "menu" then
                    b:SetAttribute(mod .. "type" .. btn, tipo)
                elseif tipo == "spell" and c.valor and c.valor ~= "" then
                    b:SetAttribute(mod .. "type" .. btn, "spell")
                    b:SetAttribute(mod .. "spell" .. btn, c.valor)
                elseif tipo == "macro" and c.valor and c.valor ~= "" then
                    b:SetAttribute(mod .. "type" .. btn, "macro")
                    b:SetAttribute(mod .. "macrotext" .. btn, c.valor)
                end
            end
        end
    end
end

function K:Aplicar()
    B:FueraDeCombate("clics", function()
        local p = B:P()
        if not p then return end
        local nuevos = {}
        for clave in pairs(p.clics) do
            local mod, btn = clave:match("^(.-)|(%d)$")
            if mod then
                nuevos[mod .. "type" .. btn] = true
                nuevos[mod .. "spell" .. btn] = true
                nuevos[mod .. "macrotext" .. btn] = true
            end
        end
        -- primero se borran los de antes, luego se ponen los nuevos
        for _, b in ipairs(B.Marcos.botones) do K:AplicarBoton(b) end
        for a in pairs(nuevos) do K.usados[a] = true end
    end)
end

-- Para las opciones: lista ordenada
function K:Lista()
    local p = B:P()
    local out = {}
    for clave, c in pairs(p and p.clics or {}) do
        local mod, btn = clave:match("^(.-)|(%d)$")
        if mod and type(c) == "table" and c.tipo ~= "none" then
            out[#out + 1] = { clave = clave, mod = mod, btn = btn, tipo = c.tipo, valor = c.valor }
        end
    end
    table.sort(out, function(a, b) if a.btn ~= b.btn then return a.btn < b.btn end return a.mod < b.mod end)
    return out
end

function K:Poner(mod, btn, tipo, valor)
    local p = B:P()
    p.clics[(mod or "") .. "|" .. btn] = { tipo = tipo, valor = valor or "" }
    self:Aplicar()
end

function K:Quitar(clave)
    local p = B:P()
    -- se guarda «nada» para que no vuelva el valor por defecto
    p.clics[clave] = { tipo = "none", valor = "" }
    self:Aplicar()
end
