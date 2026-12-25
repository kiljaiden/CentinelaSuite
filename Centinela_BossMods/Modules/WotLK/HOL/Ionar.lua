-- Centinela 6: HOL_Ionar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfLightning/Ionar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOL_Ionar", "HOL", function()
local mod = C:NewMod("HOL_Ionar")
mod:SetInstance("HOL", "relampagos")

local warn1 = mod:NewAnnounce("spell", 52770)
local warn2 = mod:NewAnnounce("target", 52658)
local spec3 = mod:NewSpecial("run", 52658)
local timer4 = mod:NewTimer("target", 10, 52658)

mod:On("SPELL_AURA_APPLIED", { 52658, 59795 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_CAST_START", { 52770 }, function(self, args)
    warn1:Show()
end)
end)
