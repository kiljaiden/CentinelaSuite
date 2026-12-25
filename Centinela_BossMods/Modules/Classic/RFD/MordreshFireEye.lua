-- Centinela 6: RFD_MordreshFireEye (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/MordreshFireEye.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_MordreshFireEye", "RFD", function()
local mod = C:NewMod("RFD_MordreshFireEye")
mod:SetInstance("RFD", "tramo1")

local warn1 = mod:NewAnnounce("spell", 12470)
local spec2 = mod:NewSpecial("interrupt", 12466)

mod:On("SPELL_CAST_START", { 12466 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 12470 }, function(self, args)
    warn1:Show()
end)
end)
