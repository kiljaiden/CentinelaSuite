-- Centinela 6: GD_Colossus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/Gundrak/BloodstoneAnnihilator.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GD_Colossus", "GD", function()
local mod = C:NewMod("GD_Colossus")
mod:SetInstance("GD", "santuarios")

local warn1 = mod:NewAnnounce("spell", 54878)
local warn2 = mod:NewAnnounce("spell", 54850)
local spec3 = mod:NewSpecial("move", 59451)

mod:On("SPELL_CAST_START", { 54850 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_START", { 54878 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 59451 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2) then spec3:Show() end
end)
end)
