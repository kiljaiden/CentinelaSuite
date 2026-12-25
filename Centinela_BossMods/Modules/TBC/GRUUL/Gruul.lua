-- Centinela 6: GRUUL_Gruul (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Gruul/Gruul.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GRUUL_Gruul", "GRUUL", function()
local mod = C:NewMod("GRUUL_Gruul")
mod:SetInstance("GRUUL", "guarida")

local warn1 = mod:NewAnnounce("stack", 36300)
local warn2 = mod:NewAnnounce("spell", 33525)
local warn3 = mod:NewAnnounce("spell", 33654)
local warn4 = mod:NewAnnounce("spell", 36297)
local spec5 = mod:NewSpecial("move", 36240)
local spec6 = mod:NewSpecial("run", 33654)
local timer7 = mod:NewTimer("next", 30, 36300)
local timer8 = mod:NewTimer("cd", 74, 33525)
local timer9 = mod:NewTimer("next", 10, 33654)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(30 - delay)
    timer8:Start(40 - delay)
end

mod:On("SPELL_CAST_START", { 33525 }, function(self, args)
    warn2:Show()
    timer9:Start()
    timer8:Start()
    spec6:Schedule(3)
end)

mod:On("SPELL_CAST_START", { 33654 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 36297 }, function(self, args)
    warn4:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 36300 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 36240 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 36300 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 36240 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)
end)
