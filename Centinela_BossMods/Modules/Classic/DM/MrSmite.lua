-- Centinela 6: DM_MrSmite (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/MrSmite.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_MrSmite", "DM", function()
local mod = C:NewMod("DM_MrSmite")
mod:SetInstance("DM", "tramo1")

local warn1 = mod:NewAnnounce("target", 6435)
local warn2 = mod:NewAnnounce("target", 6264)
local timer3 = mod:NewTimer("active", 10, 6432)

mod:On("SPELL_CAST_SUCCESS", { 6432 }, function(self, args)
    timer3:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 6435 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 6264 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)
