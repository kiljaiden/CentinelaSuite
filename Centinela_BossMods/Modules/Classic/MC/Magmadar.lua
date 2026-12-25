-- Centinela 6: MC_Magmadar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Magmadar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Magmadar", "MC", function()
local mod = C:NewMod("MC_Magmadar")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19408)
local warn2 = mod:NewAnnounce("target", 19451)
local warn3 = mod:NewAnnounce("target", 19428, { default = false })
local spec4 = mod:NewSpecial("dispel", 19451)
local timer5 = mod:NewTimer("cd", 30, 19408)
local timer6 = mod:NewTimer("active", 8, 19451)

mod:On("SPELL_AURA_APPLIED", { 19451 }, function(self, args)
    spec4:Show(args and args.destName)
    warn2:Show((args and args.destName))
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 19428 }, function(self, args)
    warn3:CombinedShow(0.5, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 19451 }, function(self, args)
    timer6:Stop()
end)

mod:On("SPELL_CAST_SUCCESS", { 19408 }, function(self, args)
    warn1:Show()
    timer5:Start()
end)
end)
