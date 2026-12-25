-- Centinela 6: BT_Supremus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/Supremus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_Supremus", "BT", function()
local mod = C:NewMod("BT_Supremus")
mod:SetInstance("BT", "bajos")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { PhaseKite = "The ground begins to crack open!", PhaseTank = "punches the ground in anger!" },
    esES = { PhaseKite = "El suelo comienza a abrirse.", PhaseTank = "golpea el suelo enfadado!" },
})

local spec1 = mod:NewSpecial("move", 40265)
local timer2 = mod:NewTimer("cd", 20, 40265)
local spec3 = mod:NewSpecial("move", 42052)
local spec4 = mod:NewSpecial("run", 41295)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(10 - delay)
end

mod:On("SPELL_DAMAGE", { 40265 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec1_Show", 4) then spec1:Show() end
end)

mod:On("SPELL_DAMAGE", { 42052 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 4) then spec3:Show() end
end)

mod:On("SPELL_MISSED", { 40265 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec1_Show", 4) then spec1:Show() end
end)

mod:On("SPELL_MISSED", { 42052 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 4) then spec3:Show() end
end)

mod:OnEmote("PhaseKite", function(self)
    local args = nil
    spec4:Show()
end)
end)
