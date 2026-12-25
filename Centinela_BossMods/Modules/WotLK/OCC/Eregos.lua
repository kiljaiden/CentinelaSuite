-- Centinela 6: OCC_Eregos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheOculus/LeyGuardianEregos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OCC_Eregos", "OCC", function()
local mod = C:NewMod("OCC_Eregos")
mod:SetInstance("OCC", "eregos")

local warn1 = mod:NewAnnounce("spell", 51162)
local warn2 = mod:NewAnnounce("ended", 51162)
local warn3 = mod:NewAnnounce("spell", 51170)
local timer4 = mod:NewTimer("active", 12, 51170)
local timer5 = mod:NewTimer("active", 18, 51162)

mod:On("SPELL_AURA_APPLIED", { 51162 }, function(self, args)
    warn1:Show()
    warn2:Schedule(18)
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 51170 }, function(self, args)
    warn3:Show()
    timer4:Start()
end)
end)
