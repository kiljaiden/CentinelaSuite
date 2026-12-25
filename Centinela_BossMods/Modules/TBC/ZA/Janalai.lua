-- Centinela 6: ZA_Janalai (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Jan'alai.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Janalai", "ZA", function()
local mod = C:NewMod("ZA_Janalai")
mod:SetInstance("ZA", "avatares")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellAdds = "Where ma hatcha? Get to work on dem eggs!", YellBomb = "I burn ya now!" },
    esES = { YellAdds = "¿Dónde está mi criador? ¡A por los huevos!", YellBomb = "¡Ahora os quemaré!" },
})

local warn1 = mod:NewAnnounce("soon", 43962)
local spec2 = mod:NewSpecial("spell", 43962)
local spec3 = mod:NewSpecial("spell", 42630)
local timer4 = mod:NewTimer("cast", 12, 42630)
local timer5 = mod:NewTimer("next", 89.9, 43962)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(10 - delay)
end

mod:OnYell("YellAdds", function(self)
    local args = nil
    spec2:Show()
    warn1:Schedule(82)
    timer5:Start()
end)

mod:OnYell("YellBomb", function(self)
    local args = nil
    spec3:Show()
    timer4:Start()
end)
end)
