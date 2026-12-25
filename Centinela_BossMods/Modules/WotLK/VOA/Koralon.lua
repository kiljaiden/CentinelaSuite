-- Centinela 6: VOA_Koralon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-VoA/Koralon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VOA_Koralon", "VOA", function()
local mod = C:NewMod("VOA_Koralon")
mod:SetInstance("VOA", "camara")
mod:SetBerserk(300)

local warn1 = mod:NewAnnounce("spell", 66665)
local warn2 = mod:NewAnnounce("spell", 66725)
local warn3 = mod:NewAnnounce("soon", 66725)
local warn4 = mod:NewAnnounce("stack", 66721, { default = C.RoleFilter("tank", "healer") })
local spec5 = mod:NewSpecial("move", 66684)
local timer6 = mod:NewTimer("next", 47, 66725)
local timer7 = mod:NewTimer("next", 20, 66721)
local timer8 = mod:NewTimer("active", 4.5, 66665)
local timer9 = mod:NewTimer("cd", 45, 66665)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(44.9 - delay)
    warn3:Schedule(5)
    timer9:Start(12.4 - delay)
    timer7:Start()
end

mod:On("SPELL_CAST_START", { 67328, 66665 }, function(self, args)
    warn1:Show()
    timer8:Start()
    timer9:Start()
end)

mod:On("SPELL_CAST_START", { 66725, 68161 }, function(self, args)
    warn2:Show()
    timer6:Start()
    warn3:Schedule(42)
end)

mod:On("SPELL_AURA_APPLIED", { 66684, 67332 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66721 }, function(self, args)
    warn4:Show(args and args.destName, args and args.amount or 1)
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 66684, 67332 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 66721 }, function(self, args)
    warn4:Show(args and args.destName, args and args.amount or 1)
    timer7:Start()
end)
end)
