-- Centinela 6: VOA_Archavon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-VoA/Archavon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VOA_Archavon", "VOA", function()
local mod = C:NewMod("VOA_Archavon")
mod:SetInstance("VOA", "camara")
mod:SetBerserk(300)
mod:SetYells({
    enUS = { TankSwitch = "lunges for (%S+)!" },
    esES = { TankSwitch = "se abalanza sobre (%S+)" },
})

local warn1 = mod:NewAnnounce("target", 58678)
local warn2 = mod:NewAnnounce("spell", 60894)
local warn3 = mod:NewAnnounce("spell", 60880)
local warn4 = mod:NewAnnounce("soon", 60880)
local timer5 = mod:NewTimer("next", 45, 60880)
local timer6 = mod:NewTimer("target", 4, 58678)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(49.4 - delay)
    warn4:Schedule(40 - delay)
end

mod:On("SPELL_CAST_START", { 58663, 60880 }, function(self, args)
    warn3:Show()
    timer5:Start()
    warn4:Schedule(40)
end)

mod:On("SPELL_CAST_SUCCESS", { 58963, 60895 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 58678, 58941 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)
end)
