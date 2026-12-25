--[[
    Centinela Suite 6 - Bases de datos y perfiles
      C:NewDB(svName, defaults) -> db   (db.profile, db.global, db.char, db.sv)
      C:BindDB(clave, db)               (las rutas "clave.a.b" de las páginas buscan aquí)
      C.Profiles                        (perfiles compartidos por toda la suite)
    Cada variable guardada: { profiles = { [nombre] = {...} }, global = {...}, char = { [personaje] = {...} } }
    Qué perfil usa cada personaje lo guarda la Suite en CentinelaDB.profileKeys.
    Al salir se quitan los valores iguales a los de por defecto (guardado ligero).
]]
local C = Centinela
local L = C.L

local DEFAULT_PROFILE = "Perfil Básico"
local OLD_DEFAULT = "Don Arequipa"      -- así se llamaba hasta la 6.8
C.DEFAULT_PROFILE = DEFAULT_PROFILE

local P = {}
C.Profiles = P

local dbs = {}        -- lista de db en orden de creación
local bySV = {}       -- svName -> db
local bound = {}      -- clave -> db
local ext = {}        -- bases que no crea C:NewDB (la de la interfaz): svName -> adaptador
C.boundDB = bound

-------------------------------------------------------------------------------
-- Valores por defecto
-------------------------------------------------------------------------------
local function Fill(dst, def)
    for k, v in pairs(def) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            Fill(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end
C.FillDefaults = Fill

local function Strip(dst, def)
    if type(dst) ~= "table" or type(def) ~= "table" then return end
    for k, v in pairs(def) do
        local cur = dst[k]
        if type(v) == "table" then
            if type(cur) == "table" then
                Strip(cur, v)
                if next(cur) == nil then dst[k] = nil end
            end
        elseif cur == v then
            dst[k] = nil
        end
    end
end
C.StripDefaults = Strip

local function SplitDefaults(defaults)
    defaults = defaults or {}
    local structured = false
    for k, v in pairs(defaults) do
        if (k == "profile" or k == "global" or k == "char") and type(v) == "table" then
            structured = true
        else
            structured = false
            break
        end
    end
    if structured then
        return defaults.profile or {}, defaults.global or {}, defaults.char or {}
    end
    return defaults, {}, {}
end

-------------------------------------------------------------------------------
-- Perfil activo
-------------------------------------------------------------------------------
local function SuiteSV()
    if type(_G.CentinelaDB) ~= "table" then _G.CentinelaDB = {} end
    local sv = _G.CentinelaDB
    if type(sv.profileKeys) ~= "table" then sv.profileKeys = {} end
    return sv
end

-- (6.9) «Don Arequipa» pasa a llamarse «Perfil Básico». Si ya hubiera uno con ese nombre no se pisa.
function P.Rename(profiles)
    if type(profiles) == "table" and profiles[OLD_DEFAULT] ~= nil and profiles[DEFAULT_PROFILE] == nil then
        profiles[DEFAULT_PROFILE], profiles[OLD_DEFAULT] = profiles[OLD_DEFAULT], nil
    end
end
local function RenameKeys(sv)
    for ch, n in pairs(sv.profileKeys) do if n == OLD_DEFAULT then sv.profileKeys[ch] = DEFAULT_PROFILE end end
    for _, list in pairs(type(sv.pendingImports) == "table" and sv.pendingImports or {}) do P.Rename(list) end
end

function P:Current()
    local sv = SuiteSV()
    local name = sv.profileKeys[C.CHARKEY]
    if type(name) ~= "string" or name == "" or name == OLD_DEFAULT then name = DEFAULT_PROFILE end
    return name
end

local DB = {}
DB.__index = DB

local function Activate(db, name)
    local sv = db.sv
    if type(sv.profiles[name]) ~= "table" then sv.profiles[name] = {} end
    db.profile = Fill(sv.profiles[name], db.defaults.profile)
    db.profileName = name
end

function DB:GetProfileName() return self.profileName end

function DB:ResetProfile()
    local sv = self.sv
    sv.profiles[self.profileName] = {}
    self.profile = Fill(sv.profiles[self.profileName], self.defaults.profile)
    if self.OnProfileChanged then pcall(self.OnProfileChanged, self, self.profileName) end
end

function C:NewDB(svName, defaults)
    if bySV[svName] then return bySV[svName] end
    local sv = _G[svName]
    if type(sv) ~= "table" then sv = {}; _G[svName] = sv end
    if type(sv.profiles) ~= "table" then sv.profiles = {} end
    P.Rename(sv.profiles)
    if type(sv.global) ~= "table" then sv.global = {} end
    if type(sv.char) ~= "table" then sv.char = {} end
    if type(sv.char[C.CHARKEY]) ~= "table" then sv.char[C.CHARKEY] = {} end
    -- perfiles importados antes de que este addon estuviera cargado
    local pend = C.pendingImports and C.pendingImports[svName]
    if type(pend) == "table" then
        for n, prof in pairs(pend) do sv.profiles[n] = prof end
        C.pendingImports[svName] = nil
    end
    local pdef, gdef, cdef = SplitDefaults(defaults)
    local db = setmetatable({
        svName = svName, sv = sv,
        defaults = { profile = pdef, global = gdef, char = cdef },
    }, DB)
    db.global = Fill(sv.global, gdef)
    db.char = Fill(sv.char[C.CHARKEY], cdef)
    Activate(db, P:Current())
    dbs[#dbs + 1] = db
    bySV[svName] = db
    return db
end

function C:BindDB(key, db)
    if type(key) == "string" and type(db) == "table" then bound[key] = db end
end

function C:GetDB(svName) return bySV[svName] end

-- Guardado ligero al salir
local logout = CreateFrame("Frame")
logout:RegisterEvent("PLAYER_LOGOUT")
logout:SetScript("OnEvent", function()
    for _, db in ipairs(dbs) do
        for _, prof in pairs(db.sv.profiles) do
            if type(prof) == "table" then Strip(prof, db.defaults.profile) end
        end
        Strip(db.sv.global, db.defaults.global)
        for _, ch in pairs(db.sv.char) do
            if type(ch) == "table" then Strip(ch, db.defaults.char) end
        end
    end
end)

-------------------------------------------------------------------------------
-- Rutas "clave.a.b" sobre el perfil de la db enlazada
-------------------------------------------------------------------------------
local function Split(path)
    local parts = {}
    for p in tostring(path):gmatch("[^%.]+") do
        parts[#parts + 1] = tonumber(p) or p
    end
    return parts
end

function C:GetPath(path)
    local parts = Split(path)
    local db = bound[parts[1]]
    if not db or not db.profile then return nil, false end
    local t = db.profile
    for i = 2, #parts - 1 do
        t = t[parts[i]]
        if type(t) ~= "table" then return nil, true end
    end
    if #parts < 2 then return nil, true end
    return t[parts[#parts]], true
end

function C:SetPath(path, value)
    local parts = Split(path)
    local db = bound[parts[1]]
    if not db or not db.profile or #parts < 2 then return false end
    local t = db.profile
    for i = 2, #parts - 1 do
        if type(t[parts[i]]) ~= "table" then t[parts[i]] = {} end
        t = t[parts[i]]
    end
    t[parts[#parts]] = value
    return true
end

-------------------------------------------------------------------------------
-- Gestión de perfiles (toda la suite a la vez)
-------------------------------------------------------------------------------
local function Changed()
    local name = P:Current()
    for _, db in ipairs(dbs) do
        Activate(db, name)
        if db.OnProfileChanged then
            local ok, err = pcall(db.OnProfileChanged, db, name)
            if not ok then geterrorhandler()(err) end
        end
    end
    C:Fire("CENTINELA_PROFILE_CHANGED", name)
end

function P:List()
    local seen, list = {}, {}
    local function add(n) if type(n) == "string" and not seen[n] then seen[n] = true; list[#list + 1] = n end end
    add(DEFAULT_PROFILE)
    add(P:Current())
    for _, db in ipairs(dbs) do
        for n in pairs(db.sv.profiles) do add(n) end
    end
    for _, x in pairs(ext) do for n in pairs(x.profiles() or {}) do add(n) end end
    table.sort(list, function(a, b) return a:lower() < b:lower() end)
    return list
end

function P:Exists(name)
    for _, n in ipairs(P:List()) do if n == name then return true end end
    return false
end

function P:Set(name)
    name = strtrim(tostring(name or ""))
    if name == "" then return false end
    if name == OLD_DEFAULT then name = DEFAULT_PROFILE end   -- la guardan otros addons (JaidenUI+) con el nombre viejo
    SuiteSV().profileKeys[C.CHARKEY] = name
    Changed()
    return true
end

P.New = P.Set

-- Copia el perfil «from» sobre el activo
function P:CopyFrom(from)
    if from == OLD_DEFAULT then from = DEFAULT_PROFILE end
    if not from or from == P:Current() then return false end
    for _, db in ipairs(dbs) do
        local src = db.sv.profiles[from]
        db.sv.profiles[db.profileName] = C.CopyTable(type(src) == "table" and src or {})
    end
    for _, x in pairs(ext) do x.put((x.profiles() or {})[from]) end
    Changed()
    return true
end

function P:Delete(name)
    if not name or name == P:Current() then return false end
    for _, db in ipairs(dbs) do db.sv.profiles[name] = nil end
    for _, x in pairs(ext) do local t = x.profiles(); if t then t[name] = nil end end
    local keys = SuiteSV().profileKeys
    for ch, n in pairs(keys) do if n == name then keys[ch] = nil end end
    return true
end

function P:Reset()
    for _, db in ipairs(dbs) do db.sv.profiles[db.profileName] = {} end
    for _, x in pairs(ext) do x.put(nil) end
    Changed()
end

-------------------------------------------------------------------------------
-- (6.9) Bases con su propio sistema de perfiles (la interfaz usa AceDB). Copiar, restablecer, borrar, exportar e
-- importar un perfil las incluye. Adaptador: profiles() -> { [nombre] = datos }, defaults() -> valores de serie,
-- put(datos o nil): deja el perfil activo exactamente con esos datos (nil = de serie)
-------------------------------------------------------------------------------
function P:RegisterExternal(svName, adapter)
    ext[svName] = adapter
    local pend = C.pendingImports and C.pendingImports[svName]
    if type(pend) == "table" then
        for n, prof in pairs(pend) do if n == P:Current() then adapter.put(prof) else adapter.profiles()[n] = prof end end
        C.pendingImports[svName] = nil
    end
end

-- Datos de un perfil y valores de serie de una base; nil si ese addon no está cargado
function P:Raw(svName, name)
    name = name or P:Current()
    if bySV[svName] then return bySV[svName].sv.profiles[name] or {}, bySV[svName].defaults.profile end
    if ext[svName] then return (ext[svName].profiles() or {})[name] or {}, ext[svName].defaults() or {} end
end

-- Copia ligera (solo lo distinto de serie) de un perfil en todas las bases cargadas
function P:Snapshot(name)
    name = name or P:Current()
    local data = { v = 6, name = name, dbs = {} }
    local function add(svName)
        local prof, def = P:Raw(svName, name)
        local copy = C.CopyTable(prof); Strip(copy, def); data.dbs[svName] = copy
    end
    for svName in pairs(bySV) do add(svName) end
    for svName in pairs(ext) do add(svName) end
    return data
end

-- Personajes que usan un perfil
function P:Users(name)
    local out = {}
    for ch, n in pairs(SuiteSV().profileKeys) do if n == name then out[#out + 1] = ch end end
    table.sort(out)
    return out
end

-------------------------------------------------------------------------------
-- Exportar / importar como texto: "CEN6:" .. código .. ":" .. suma
-- Serialización propia y analizador propio: nunca se ejecuta código del texto pegado.
-------------------------------------------------------------------------------
local function Serialize(v, out)
    local t = type(v)
    if t == "number" then
        if v == math.floor(v) and v > -1e15 and v < 1e15 then out[#out + 1] = "n" .. string.format("%d", v) .. ";"
        else out[#out + 1] = "n" .. string.format("%.6g", v) .. ";" end
    elseif t == "string" then
        out[#out + 1] = "s" .. #v .. ":" .. v
    elseif t == "boolean" then
        out[#out + 1] = v and "t" or "f"
    elseif t == "table" then
        out[#out + 1] = "{"
        for k, val in pairs(v) do
            local kt, vt = type(k), type(val)
            if (kt == "string" or kt == "number") and (vt == "string" or vt == "number" or vt == "boolean" or vt == "table") then
                Serialize(k, out)
                Serialize(val, out)
            end
        end
        out[#out + 1] = "}"
    end
end

local MAX_DEPTH = 40
local function Deserialize(s, pos, depth)
    if depth > MAX_DEPTH then return nil, "depth" end
    local c = s:sub(pos, pos)
    if c == "n" then
        local stop = s:find(";", pos + 1, true)
        if not stop then return nil, "number" end
        local n = tonumber(s:sub(pos + 1, stop - 1))
        if not n then return nil, "number" end
        return n, stop + 1
    elseif c == "s" then
        local colon = s:find(":", pos + 1, true)
        local len = colon and tonumber(s:sub(pos + 1, colon - 1))
        if not len or len < 0 or colon + len > #s then return nil, "string" end
        return s:sub(colon + 1, colon + len), colon + len + 1
    elseif c == "t" then return true, pos + 1
    elseif c == "f" then return false, pos + 1
    elseif c == "{" then
        local t = {}
        pos = pos + 1
        while true do
            if pos > #s then return nil, "table" end
            if s:sub(pos, pos) == "}" then return t, pos + 1 end
            local k, v
            k, pos = Deserialize(s, pos, depth + 1)
            if k == nil or type(k) == "table" or type(k) == "boolean" then return nil, "key" end
            v, pos = Deserialize(s, pos, depth + 1)
            if v == nil then return nil, pos end
            t[k] = v
        end
    end
    return nil, "token"
end

local function Checksum(s)
    local sum = 0
    for i = 1, #s do sum = (sum * 31 + s:byte(i)) % 16777213 end
    return string.format("%06x", sum)
end

-- LZW con códigos de 9 a 13 bits escritos en 64 símbolos seguros (A-Z a-z 0-9 - _), Lua 5.1 puro
local ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local ALPHA_INV = {}
for i = 1, 64 do ALPHA_INV[ALPHA:byte(i)] = i - 1 end
local MAX_CODE, FIRST = 8191, 257

local function Compress(s)
    local dict, nextCode, width = {}, FIRST, 9
    for i = 0, 255 do dict[string.char(i)] = i end
    local out, acc, nbits, pow = {}, 0, 0, 1
    local function Emit(code)
        acc = acc + code * pow
        nbits = nbits + width
        pow = pow * 2 ^ width
        while nbits >= 6 do
            local v = acc % 64
            out[#out + 1] = ALPHA:sub(v + 1, v + 1)
            acc = (acc - v) / 64
            pow = pow / 64
            nbits = nbits - 6
        end
    end
    local w = ""
    for i = 1, #s do
        local c = s:sub(i, i)
        local wc = w .. c
        if dict[wc] then
            w = wc
        else
            Emit(dict[w])
            if nextCode <= MAX_CODE then
                dict[wc] = nextCode
                nextCode = nextCode + 1
                if nextCode > 2 ^ width and width < 13 then width = width + 1 end
            else
                Emit(256)
                dict, nextCode, width = {}, FIRST, 9
                for j = 0, 255 do dict[string.char(j)] = j end
            end
            w = c
        end
    end
    if w ~= "" then Emit(dict[w]) end
    if nbits > 0 then out[#out + 1] = ALPHA:sub(acc % 64 + 1, acc % 64 + 1) end
    return table.concat(out)
end

local function Decompress(text)
    local pos, acc, nbits = 1, 0, 0
    local function Read(width)
        local pow = 2 ^ nbits
        while nbits < width do
            local b = text:byte(pos)
            if not b then return nil end
            local v = ALPHA_INV[b]
            if not v then return nil end
            acc = acc + v * pow
            pow = pow * 64
            nbits = nbits + 6
            pos = pos + 1
        end
        local m = 2 ^ width
        local code = acc % m
        acc = (acc - code) / m
        nbits = nbits - width
        return code
    end
    local dict, nextCode, width
    local function Reset()
        dict, nextCode, width = {}, FIRST, 9
        for i = 0, 255 do dict[i] = string.char(i) end
    end
    Reset()
    local out, prev = {}, nil
    while true do
        local code = Read(width)
        if not code then break end
        if code == 256 then
            Reset(); prev = nil
        else
            local entry
            if dict[code] then entry = dict[code]
            elseif code == nextCode and prev then entry = prev .. prev:sub(1, 1)
            else return nil end
            out[#out + 1] = entry
            if prev and nextCode <= MAX_CODE then
                dict[nextCode] = prev .. entry:sub(1, 1)
                nextCode = nextCode + 1
            end
            prev = entry
            if nextCode + 1 > 2 ^ width and width < 13 then width = width + 1 end
        end
        if pos > #text and nbits < width then break end
    end
    return table.concat(out)
end
P._Compress, P._Decompress, P._Serialize, P._Deserialize = Compress, Decompress, Serialize, Deserialize

function P:Export(name)
    name = name or P:Current()
    local data = P:Snapshot(name)
    local out = {}
    Serialize(data, out)
    local raw = table.concat(out)
    return "CEN6:" .. Compress(raw) .. ":" .. Checksum(raw)
end

-- Texto -> datos, o nil y error
function P:Decode(text)
    text = tostring(text or ""):gsub("%s", "")
    text = text:gsub("^[\"'`]+", ""):gsub("[\"'`]+$", "")
    local body, sum = text:match("^CEN6:([%w%-_]+):(%x+)$")
    if not body then
        if text:find("^CEN6:") then return nil, L.PROF_ERR_CUT end
        return nil, L.PROF_ERR_FORMAT
    end
    local raw = Decompress(body)
    if not raw or Checksum(raw) ~= sum then return nil, L.PROF_ERR_DAMAGED end
    local ok, data = pcall(Deserialize, raw, 1, 0)
    if not ok or type(data) ~= "table" or type(data.dbs) ~= "table" then return nil, L.PROF_ERR_DAMAGED end
    return data
end

-- Importa el texto como perfil «name» (por defecto, el nombre que trae). Devuelve nombre o nil, error.
function P:Import(text, name)
    local data, err = P:Decode(text)
    if not data then return nil, err end
    return P:Restore(data, name)
end

-- Deja el perfil «name» con los datos de P:Snapshot o de un texto importado
function P:Restore(data, name)
    name = strtrim(tostring(name or data.name or ""))
    if name == "" then name = L.PROF_IMPORTED end
    for svName, prof in pairs(data.dbs) do
        if type(prof) == "table" then
            local db = bySV[svName]
            if db then
                db.sv.profiles[name] = prof
            elseif ext[svName] then
                if name == P:Current() then ext[svName].put(prof) else ext[svName].profiles()[name] = prof end
            else
                -- addon no cargado: se guarda y se aplica cuando cargue
                local g = SuiteSV()
                g.pendingImports = type(g.pendingImports) == "table" and g.pendingImports or {}
                g.pendingImports[svName] = g.pendingImports[svName] or {}
                g.pendingImports[svName][name] = prof
                C.pendingImports = g.pendingImports
            end
        end
    end
    if name == P:Current() then Changed() end
    return name
end

-- Los importados pendientes viven en CentinelaDB.pendingImports
function P:InitPending()
    local g = SuiteSV()
    RenameKeys(g)
    if type(g.pendingImports) == "table" then C.pendingImports = g.pendingImports end
end
