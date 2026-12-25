-- Centinela 6: HOS_Sjonnir (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfStone/SjonnirTheIronshaper.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOS_Sjonnir", "HOS", function()
local mod = C:NewMod("HOS_Sjonnir")
mod:SetInstance("HOS", "tribunal")

local warn1 = mod:NewAnnounce("target", 50834)
local warn2 = mod:NewAnnounce("spell", 50840)
local spec3 = mod:NewSpecial("run", 50834)
local say4 = mod:NewSay(50834)
local timer5 = mod:NewTimer("target", 10, 50834)
local timer6 = mod:NewTimer("cd", 25, 50834)
local timer7 = mod:NewTimer("cd", 25, 50840)

mod:On("SPELL_AURA_APPLIED", { 59848, 50840, 59861, 51849 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 50834, 59846 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then say4:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
    timer5:Start(nil, args and args.destName)
    timer6:Start()
end)
end)
