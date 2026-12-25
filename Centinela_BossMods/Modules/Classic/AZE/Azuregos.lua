-- Centinela 6: AZE_Azuregos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/Azuregos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_Azuregos", "AZE", function()
local mod = C:NewMod("AZE_Azuregos")
mod:SetInstance("AZE")
mod:SetYells({
    enUS = { Pull = "This place is under my protection. The mysteries of the arcane shall remain inviolate." },
    esES = { Pull = "Este lugar está bajo mi protección. Los misterios arcanos no serán mancillados." },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("spell", 21099)
local spec2 = mod:NewSpecial("spell", 21147)
local spec3 = mod:NewSpecial("spell", 22067)

mod:On("SPELL_CAST_START", { 21099 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 22067 }, function(self, args)
    spec3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 21147 }, function(self, args)
    if self:Throttle("spec2_Show", 5) then spec2:Show() end
end)
end)
