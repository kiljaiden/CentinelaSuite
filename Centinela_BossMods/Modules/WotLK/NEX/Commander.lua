-- Centinela 6: NEX_Commander (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheNexus/Commander.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NEX_Commander", "NEX", function()
local mod = C:NewMod("NEX_Commander")
mod:SetInstance("NEX", "salas")

local warn1 = mod:NewAnnounce("spell", 19134)
local warn2 = mod:NewAnnounce("spell", 38619)
local spec3 = mod:NewSpecial("run", 38619)
local timer4 = mod:NewTimer("cd", 20, 19134)
local timer5 = mod:NewTimer("cd", 15, 38619)

mod:On("SPELL_CAST_SUCCESS", { 19134 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:On("SPELL_CAST_START", { 38619, 38618 }, function(self, args)
    spec3:Show()
    warn2:Show()
    timer5:Start()
end)
end)
