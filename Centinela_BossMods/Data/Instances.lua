--[[
    Centinela Boss Mods - base de datos de bandas y mazmorras (las listas: Data\Jefes_<expansion>.lua)

    Cada jefe:
      id        clave unica del modulo ("ICC_Marrowgar")
      name      { "English", "Español" }
      mobs      ids de criatura que identifican el encuentro (deteccion)
      killMobs  (opcional) ids que deben morir para la victoria (por defecto: mobs)
      kill      "all" (por defecto) | "any" | "event" (el jefe no muere: se rinde, se vuelve amistoso...)
      friendly  true si el "jefe" es un PNJ amistoso (Valithria)
      trash     true: morralla (sin deteccion propia)

    Todo jefe tiene, como minimo, deteccion de combate + estadisticas (modulo generico). Los modulos de
    Modules\ anaden avisos, temporizadores, paneles y circulos.
    La clave de instancia ("ICC") es la misma en C:DeclareMod, mod:SetInstance y C.Secciones.
]]
local C = Centinela

C.DB = { instances = {}, instanceList = {}, bosses = {}, byCID = {}, altByCID = {} }
C.Secciones = C.Secciones or {}
C.BOSS_SKIP, C.BOSS_ART = {}, {}
-- Version antigua de una instancia rehecha (Naxxramas y Onyxia de 40) que convive con la actual
C.BOSS_ALT = { Classic = { NAXX40 = "NAXX", ONY40 = "ONY" } }
C.BOSS_EXPANSIONS = { "WotLK", "TBC", "Classic" }

function C:AddInstance(key, kind, name, sizes, bosses, extra)
    local exp = C.BOSS_PACK
    if C.BOSS_SKIP[exp] and C.BOSS_SKIP[exp][key] then return end
    local alt = C.BOSS_ALT[exp] and C.BOSS_ALT[exp][key]
    if alt then name = { name[1] .. " (Classic)", name[2] .. " (Classic)" } end
    local inst = { alt = alt, key = key, type = kind, name = name, sizes = sizes, bosses = bosses,
                   world = extra and extra.world, map = extra and extra.map, expansion = exp }
    local index = alt and C.DB.altByCID or C.DB.byCID
    for i, boss in ipairs(bosses) do
        boss.instance = key
        boss.order = i
        C.DB.bosses[boss.id] = boss
        for _, cid in ipairs(boss.mobs or {}) do index[cid] = index[cid] or boss.id end
    end
    C.DB.instances[key] = inst
    C.DB.instanceList[#C.DB.instanceList + 1] = inst
end
