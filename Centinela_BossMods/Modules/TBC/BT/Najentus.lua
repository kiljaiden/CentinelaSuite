-- Centinela 6: BT_Najentus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/Najentus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_Najentus", "BT", function()
local mod = C:NewMod("BT_Najentus")
mod:SetInstance("BT", "bajos")
mod:SetBerserk(300)

local warn1 = mod:NewAnnounce("spell", 39872)
local warn2 = mod:NewAnnounce("soon", 39872)
local warn3 = mod:NewAnnounce("target", 39837)
local spec4 = mod:NewSpecial("taunt", 39837)
local say5 = mod:NewSay(39837)
local timer6 = mod:NewTimer("next", 60, 39872)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(60 - delay)
    warn2:Schedule(50 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 39872 }, function(self, args)
    warn1:Show()
    warn2:Schedule(50)
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 39837 }, function(self, args)
    warn3:Show((args and args.destName))
    if args:IsPlayer() then say5:Say() end
    if not args:IsPlayer() then spec4:Show(args and args.destName) end
end)
end)
