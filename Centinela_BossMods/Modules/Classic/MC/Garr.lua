-- Centinela 6: MC_Garr (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Garr.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Garr", "MC", function()
local mod = C:NewMod("MC_Garr")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19492)
local warn2 = mod:NewAnnounce("target", 15732, { default = false })
local timer3 = mod:NewTimer("cd", 15.7, 19492)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(10 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 15732 }, function(self, args)
    warn2:CombinedShow(1, args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 19492 }, function(self, args)
    warn1:Show()
    timer3:Start()
end)
end)
