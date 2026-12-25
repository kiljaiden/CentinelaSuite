-- Centinela 6: BWL_Vaelastrasz (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Vaelastrasz.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Vaelastrasz", "BWL", function()
local mod = C:NewMod("BWL_Vaelastrasz")
mod:SetInstance("BWL", "criadero")

local warn1 = mod:NewAnnounce("cast", 23461)
local warn2 = mod:NewAnnounce("target", 18173)
local spec3 = mod:NewSpecial("you", 18173)
local spec4 = mod:NewSpecial("run", 18173)
local say5 = mod:NewSay(18173)
local timer6 = mod:NewTimer("cd", 15.05, 18173)
local timer7 = mod:NewTimer("target", 20, 18173)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(16.97 - delay)
end

mod:On("SPELL_CAST_START", { 23461 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 18173 }, function(self, args)
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 18173 }, function(self, args)
    timer7:Start(nil, args and args.destName)
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then say5:Say() end
    if args:IsPlayer() then spec4:Schedule(15) end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 18173 }, function(self, args)
    timer7:Stop(args and args.destName)
end)
end)
