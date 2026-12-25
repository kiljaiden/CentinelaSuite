-- Centinela 6: AQ40_Skeram (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Skeram.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Skeram", "AQ40", function()
local mod = C:NewMod("AQ40_Skeram")
mod:SetInstance("AQ40", "templo")
mod:SetYells({
    enUS = { YellKillSkeram = "You only delay the inevitable!" },
    esES = { YellKillSkeram = "¡Únicamente estáis aplazando lo inevitable!" },
})
mod:SetKillYell("YellKillSkeram")

local warn1 = mod:NewAnnounce("spell", 20449)
local warn2 = mod:NewAnnounce("spell", 747)

mod:On("SPELL_CAST_SUCCESS", { 20449, 4801, 8195 }, function(self, args)
    if args:IsSrcTypeHostile() and self:Throttle("warn1_Show", 3) then warn1:Show() end
end)

mod:On("SPELL_SUMMON", { 747 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
end)
end)
