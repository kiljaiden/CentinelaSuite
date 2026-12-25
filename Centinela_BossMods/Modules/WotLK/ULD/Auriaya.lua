-- Centinela 6: ULD_Auriaya (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Auriaya.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Auriaya", "ULD", function()
local mod = C:NewMod("ULD_Auriaya")
mod:SetInstance("ULD", "antecamara")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 64396)
local warn2 = mod:NewAnnounce("soon", 64386)
local spec3 = mod:NewSpecial("spell", 64386)
local spec4 = mod:NewSpecial("interrupt", 64389)
local spec5 = mod:NewSpecial("move", 64675)
local spec6 = mod:NewSpecial("move", 64688)
local timer7 = mod:NewTimer("next", 30, 64447)
local timer8 = mod:NewTimer("cast", C.CastTime(64386), 64386)
local timer9 = mod:NewTimer("cd", 27.7, 64386)
local timer10 = mod:NewTimer("cd", 31.8, 64396)
local timer11 = mod:NewTimer("cd", 27.2, 64688)
local timer12 = mod:NewTimer("cast", C.CastTime(64688), 64688)

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(34.9 - delay)
    timer11:Start(63 - delay)
    timer7:Start(59.9 - delay)
end

mod:On("SPELL_CAST_START", { 64678, 64389 }, function(self, args)
    spec4:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 64386 }, function(self, args)
    spec3:Show()
    timer8:Start()
    warn2:Schedule(34)
end)

mod:On("SPELL_CAST_START", { 64688, 64422 }, function(self, args)
    spec6:Show()
    timer12:Start()
    timer11:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64396 }, function(self, args)
    warn1:Show((args and args.destName))
    timer10:Start()
end)

mod:On("SPELL_DAMAGE", { 64459, 64675 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 3) then spec5:Show() end
end)

mod:On("SPELL_MISSED", { 64459, 64675 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 3) then spec5:Show() end
end)
end)
