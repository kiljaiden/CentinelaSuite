-- Centinela 6: AN_Krikthir (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AzjolNerub/Krikthir.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AN_Krikthir", "AN", function()
local mod = C:NewMod("AN_Krikthir")
mod:SetInstance("AN", "puerta")

local warn1 = mod:NewAnnounce("spell", 52592)
local spec2 = mod:NewSpecial("you", 52592)
local timer3 = mod:NewTimer("cd", 10, 52592)

mod:On("SPELL_CAST_START", { 52592, 59368 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 52592, 59368 }, function(self, args)
    timer3:Start()
    if args:IsPlayer() then spec2:Show() end
end)
end)
