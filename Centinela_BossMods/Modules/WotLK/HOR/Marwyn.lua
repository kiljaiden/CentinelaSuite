-- Centinela 6: HOR_Marwyn (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- HoR: Marwyn
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOR_Marwyn", "HOR", function()
local mod = C:NewMod("HOR_Marwyn")
mod:SetInstance("HOR", "oleadas")
local WELL      = { 72362, 72389 }
local FLESH     = { 72363, 72436 }
local SUFFERING = { 72368, 72369 }

local warnWell      = mod:NewAnnounce("spell", 72362)
local warnFlesh     = mod:NewAnnounce("cast", 72363)
local warnSuffering = mod:NewAnnounce("target", 72368)
local specWell      = mod:NewSpecial("move", 72362)
local specSuffering = mod:NewSpecial("dispel", 72368, { default = false })

mod:On("SPELL_CAST_SUCCESS", WELL, function(self) warnWell:Show() end)
mod:On("SPELL_AURA_APPLIED", WELL, function(self, args)
    if args:IsPlayer() then specWell:Show() end
end)
mod:On("SPELL_CAST_START", FLESH, function(self) warnFlesh:Show() end)
mod:On("SPELL_AURA_APPLIED", SUFFERING, function(self, args)
    warnSuffering:Show(args.destName)
    specSuffering:Show(args.destName)
end)
end)
