-- Centinela 6: SLAB_Murmur (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_ShadowLabyrinth/Murmur.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SLAB_Murmur", "SLAB", function()
local mod = C:NewMod("SLAB_Murmur")
mod:SetInstance("SLAB", "tramo2")

local warn1 = mod:NewAnnounce("target", 33711)
local spec2 = mod:NewSpecial("run", 33923)
local spec3 = mod:NewSpecial("run", 33711)
local timer4 = mod:NewTimer("cast", 5, 33923)
local timer5 = mod:NewTimer("target", 14, 33711)

mod:On("SPELL_CAST_START", { 33923, 38796 }, function(self, args)
    spec2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 33711, 38794 }, function(self, args)
    timer5:Start(nil, args and args.destName)
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 33711, 38794 }, function(self, args)
    timer5:Stop(args and args.destName)
end)
end)
