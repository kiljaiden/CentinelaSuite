-- Centinela 6: DTK_Trollgore (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/DrakTharon/Trollgore.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DTK_Trollgore", "DTK", function()
local mod = C:NewMod("DTK_Trollgore")
mod:SetInstance("DTK", "fortaleza")
mod:SetYells({
    enUS = { YellExplosion = "Corpse go boom!" },
    esES = { YellExplosion = "¡Cueh'po háse bum!" },
})

local warn1 = mod:NewAnnounce("spell", 59803)
local timer2 = mod:NewTimer("cd", 16, 49555)
local timer3 = mod:NewTimer("next", 15, 59803)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(3)
    timer3:Start()
end

mod:On("SPELL_CAST_START", { 49555 }, function(self, args)
    timer2:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 59803 }, function(self, args)
    if self:Throttle("warn1_Show", 1) then warn1:Show() end
    if self:Throttle("timer3_Start", 1) then timer3:Start() end
end)

mod:OnEmote("YellExplosion", function(self)
    local args = nil
    timer2:Start()
end)
end)
