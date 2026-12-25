-- Centinela 6: KARA_TerestianIllhoof (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/TerestianIllhoof.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_TerestianIllhoof", "KARA", function()
local mod = C:NewMod("KARA_TerestianIllhoof")
mod:SetInstance("KARA", "biblioteca")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 30065)
local warn2 = mod:NewAnnounce("spell", 30066)
local warn3 = mod:NewAnnounce("target", 30115)
local spec4 = mod:NewSpecial("you", 30115)
local say5 = mod:NewSay(30115)
local timer6 = mod:NewTimer("active", 31, 30065)
local timer7 = mod:NewTimer("target", 30, 30115)
local timer8 = mod:NewTimer("cd", 40.4, 30115)

mod:On("SPELL_AURA_APPLIED", { 30115 }, function(self, args)
    timer7:Start(nil, args and args.destName)
    timer8:Start()
    if args:IsPlayer() then spec4:Show() end
    if args:IsPlayer() then say5:Say() end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 30065 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 30115 }, function(self, args)
    timer7:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 30066 }, function(self, args)
    warn2:Show()
end)
end)
