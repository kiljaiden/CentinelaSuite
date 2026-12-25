-- Centinela 6: MECH_Gyrokill (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Mechanar/Gyrokill.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MECH_Gyrokill", "MECH", function()
local mod = C:NewMod("MECH_Gyrokill")
mod:SetInstance("MECH", "vigias")

local warn1 = mod:NewAnnounce("target", 35322)
local spec2 = mod:NewSpecial("dispel", 35322)
local timer3 = mod:NewTimer("active", 15, 35322)

mod:On("SPELL_AURA_APPLIED", { 39193, 35322 }, function(self, args)
    timer3:Start()
    spec2:Show(args and args.destName)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 39193, 35322 }, function(self, args)
    timer3:Stop()
end)
end)
