-- Centinela 6: RFK_AggemThorncurse (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/AggemThorncurse.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_AggemThorncurse", "RFK", function()
local mod = C:NewMod("RFK_AggemThorncurse")
mod:SetInstance("RFK", "tramo1")

local warn1 = mod:NewAnnounce("spell", 8286)
local spec2 = mod:NewSpecial("interrupt", 14900)

mod:On("SPELL_CAST_START", { 14900 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 8286 }, function(self, args)
    warn1:Show()
end)
end)
