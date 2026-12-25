--[[ Centinela Damage Meter - textos (base en inglés; las claves son el texto inglés) ]]
local _, NS = ...

-- clave que falta = la propia clave (el texto en inglés)
NS.L = setmetatable({}, { __index = function(_, k) return k end })

local env = { FALLING = "Falling", DROWNING = "Drowning", FATIGUE = "Fatigue", FIRE = "Fire", LAVA = "Lava", SLIME = "Slime",
              HPS = "HPS" }
for k, v in pairs(env) do rawset(NS.L, k, v) end
