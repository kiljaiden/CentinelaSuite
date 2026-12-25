-- Centinela 6: RFK_CharlgaRazorflank (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/CharlgaRazorflank.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_CharlgaRazorflank", "RFK", function()
local mod = C:NewMod("RFK_CharlgaRazorflank")
mod:SetInstance("RFK", "tramo2")

local warn1 = mod:NewAnnounce("target", 8361)
local warn2 = mod:NewAnnounce("spell", 8358)
local spec3 = mod:NewSpecial("interrupt", 8292)

mod:On("SPELL_CAST_START", { 8292 }, function(self, args)
    if args:IsSrcTypeHostile() then spec3:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 8358 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 8361 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)
