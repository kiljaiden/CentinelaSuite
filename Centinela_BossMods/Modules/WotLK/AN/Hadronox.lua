-- Centinela 6: AN_Hadronox (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AzjolNerub/Hadronox.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AN_Hadronox", "AN", function()
local mod = C:NewMod("AN_Hadronox")
mod:SetInstance("AN", "profundidades")

local warn1 = mod:NewAnnounce("spell", 53030)
local spec2 = mod:NewSpecial("move", 53400)

mod:On("SPELL_AURA_APPLIED", { 53030, 59417 }, function(self, args)
    if args:IsPlayer() then warn1:Show() end
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 53400, 59419 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec2_Show", 3) then spec2:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 53400, 59419 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec2_Show", 3) then spec2:Show() end
end)
end)
