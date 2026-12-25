-- Centinela 6: BOT_Freywinn (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Botanica/Freywinn.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BOT_Freywinn", "BOT", function()
local mod = C:NewMod("BOT_Freywinn")
mod:SetInstance("BOT", "tramo1")

local spec1 = mod:NewSpecial("dispel", 34752)
local spec2 = mod:NewSpecial("spell", 34557, { default = C.RoleFilter("tank", "dps") })

mod:On("SPELL_CAST_SUCCESS", { 34557 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 34752 }, function(self, args)
    spec1:Show(args and args.destName)
end)
end)
