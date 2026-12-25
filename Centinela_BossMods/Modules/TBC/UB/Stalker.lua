-- Centinela 6: UB_Stalker (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Underbog/Stalker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UB_Stalker", "UB", function()
local mod = C:NewMod("UB_Stalker")
mod:SetInstance("UB", "tramo2")

local warn1 = mod:NewAnnounce("target", 31715)
local warn2 = mod:NewAnnounce("target", 31704)
local spec3 = mod:NewSpecial("run", 31715)

mod:On("SPELL_AURA_APPLIED", { 31704 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 31715 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)
end)
