-- Centinela 6: MARA_Landslide (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/Landslide.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_Landslide", "MARA", function()
local mod = C:NewMod("MARA_Landslide")
mod:SetInstance("MARA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 21808)
local warn2 = mod:NewAnnounce("spell", 11130)
local warn3 = mod:NewAnnounce("spell", 5568)
local timer4 = mod:NewTimer("cd", 15.9, 11130)
local timer5 = mod:NewTimer("cd", 13.4, 5568)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(6 - delay)
    timer4:Start(9 - delay)
end

mod:On("SPELL_CAST_START", { 21808 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 11130 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 5568 }, function(self, args)
    if args:IsSrcTypeHostile() then warn3:Show() end
    if args:IsSrcTypeHostile() then timer5:Start() end
end)
end)
