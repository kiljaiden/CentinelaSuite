-- Centinela 6: DM_SneedsShredder (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/SneedsShredder.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_SneedsShredder", "DM", function()
local mod = C:NewMod("DM_SneedsShredder")
mod:SetInstance("DM", "tramo1")

local warn1 = mod:NewAnnounce("target", 7399)
local warn2 = mod:NewAnnounce("target", 6713)
local warn3 = mod:NewAnnounce("spell", 5141)

mod:On("SPELL_CAST_SUCCESS", { 5141 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 7399 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 6713 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)
