-- Centinela 6: SM_Herod (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/Herod.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_Herod", "SM", function()
local mod = C:NewMod("SM_Herod")
mod:SetInstance("SM", "arsenal")

local warn1 = mod:NewAnnounce("target", 8269)
local spec2 = mod:NewSpecial("run", 8989)
local timer3 = mod:NewTimer("cd", 18, 8989)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(10.5 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 8269 }, function(self, args)
    spec2:Show()
    timer3:Start()
    warn1:Show((args and args.destName))
end)
end)
