-- Centinela 6: MGT_Kaelthas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/MagistersTerrace/Kael'thas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MGT_Kaelthas", "MGT", function()
local mod = C:NewMod("MGT_Kaelthas")
mod:SetInstance("MGT", "tramo2")
mod:SetYells({
    enUS = { KaelP2 = "I'll turn your world... upside... down." },
    esES = { KaelP2 = "Pondré vuestro mundo... cabeza... abajo." },
})

local warn1 = mod:NewAnnounce("spell", 46165)
local warn2 = mod:NewAnnounce("spell", 44224)
local spec3 = mod:NewSpecial("interrupt", 36819)
local spec4 = mod:NewSpecial("switch", 44194, { default = C.RoleFilter("tank", "dps") })
local timer5 = mod:NewTimer("cast", 4, 36819)
local timer6 = mod:NewTimer("next", 60, 46165)
local timer7 = mod:NewTimer("cd", 45, 44194)
local timer8 = mod:NewTimer("active", 35, 44194)
local timer9 = mod:NewTimer("next", 13.5, 44194)

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsHeroic()) then timer6:Start(60 - delay) end
end

mod:On("SPELL_CAST_START", { 36819 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_CAST_START", { 44224 }, function(self, args)
    warn2:Show()
    timer8:Start()
    timer6:Stop()
    timer7:Stop()
end)

mod:On("SPELL_CAST_SUCCESS", { 44194 }, function(self, args)
    spec4:Show()
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 46165 }, function(self, args)
    warn1:Show()
    timer6:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 46165 }, function(self, args)
    spec3:Show(args and args.sourceName)
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 47109 }, function(self, args)
    timer6:Stop()
    timer7:Stop()
end)

mod:OnYell("KaelP2", function(self)
    local args = nil
    timer6:Stop()
    timer7:Stop()
end)
end)
