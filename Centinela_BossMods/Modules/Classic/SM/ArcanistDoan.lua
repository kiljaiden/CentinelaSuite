-- Centinela 6: SM_ArcanistDoan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/ArcanistDoan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_ArcanistDoan", "SM", function()
local mod = C:NewMod("SM_ArcanistDoan")
mod:SetInstance("SM", "biblioteca")

local warn1 = mod:NewAnnounce("target", 13323)
local warn2 = mod:NewAnnounce("cast", 8988)
local warn3 = mod:NewAnnounce("spell", 9433, { default = false })
local spec4 = mod:NewSpecial("run", 9435)
local timer5 = mod:NewTimer("cd", 15.5, 8988)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(9.9 - delay)
end

mod:On("SPELL_CAST_START", { 9435 }, function(self, args)
    spec4:Show()
end)

mod:On("SPELL_CAST_START", { 8988 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
    if args:IsSrcTypeHostile() then timer5:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 9433 }, function(self, args)
    if args:IsSrcTypeHostile() then warn3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 13323 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)
