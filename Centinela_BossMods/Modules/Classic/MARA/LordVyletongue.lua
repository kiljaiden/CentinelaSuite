-- Centinela 6: MARA_LordVyletongue (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/LordVyletongue.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_LordVyletongue", "MARA", function()
local mod = C:NewMod("MARA_LordVyletongue")
mod:SetInstance("MARA", "tramo1")

local warn1 = mod:NewAnnounce("spell", 7964)
local timer2 = mod:NewTimer("cd", 14.6, 7964)

mod:On("SPELL_CAST_SUCCESS", { 7964 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
    if args:IsSrcTypeHostile() then timer2:Start() end
end)
end)
