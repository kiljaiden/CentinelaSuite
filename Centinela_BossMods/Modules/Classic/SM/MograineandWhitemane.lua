-- Centinela 6: SM_MograineandWhitemane (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/Mograine_and_Whitemane.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_MograineandWhitemane", "SM", function()
local mod = C:NewMod("SM_MograineandWhitemane")
mod:SetInstance("SM", "catedral")

local warn1 = mod:NewAnnounce("spell", 9256)
local spec2 = mod:NewSpecial("interrupt", 12039)
local timer3 = mod:NewTimer("active", 10, 9256)

mod:On("SPELL_CAST_START", { 12039 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 9256 }, function(self, args)
    warn1:Show()
    timer3:Start()
end)
end)
