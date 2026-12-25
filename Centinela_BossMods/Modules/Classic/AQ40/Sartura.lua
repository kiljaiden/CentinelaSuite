-- Centinela 6: AQ40_Sartura (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Sartura.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Sartura", "AQ40", function()
local mod = C:NewMod("AQ40_Sartura")
mod:SetInstance("AQ40", "templo")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("spell", 8269)
local warn2 = mod:NewAnnounce("spell", 26083)
local spec3 = mod:NewSpecial("run", 26083, { default = false })

mod:On("SPELL_CAST_SUCCESS", { 26083 }, function(self, args)
    if args:IsSrcTypeHostile() and self:Throttle("spec3_Show", 4) then spec3:Show() end
    if args:IsSrcTypeHostile() and self:Throttle("warn2_Show", 4) then warn2:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 8269 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)
end)
