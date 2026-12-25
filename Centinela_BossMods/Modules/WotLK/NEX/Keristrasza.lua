-- Centinela 6: NEX_Keristrasza (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheNexus/Keristrasza.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NEX_Keristrasza", "NEX", function()
local mod = C:NewMod("NEX_Keristrasza")
mod:SetInstance("NEX", "corazon")

local warn1 = mod:NewAnnounce("target", 50997)
local warn2 = mod:NewAnnounce("spell", 48179)
local warn3 = mod:NewAnnounce("spell", 8599, { default = C.RoleFilter("tank", "healer") })
local timer4 = mod:NewTimer("target", 10, 50997, { default = C.RoleFilter("healer") })
local timer5 = mod:NewTimer("cd", 25, 50997)
local timer6 = mod:NewTimer("active", 10, 48179)
local timer7 = mod:NewTimer("cd", 25, 48179)

mod:On("SPELL_CAST_SUCCESS", { 50997 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 8599 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 48179 }, function(self, args)
    warn2:Show()
    timer6:Start()
    timer7:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 50997 }, function(self, args)
    timer4:Stop()
end)
end)
