-- Centinela 6: SV_Kalithresh (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Steamvault/Kalithresh.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SV_Kalithresh", "SV", function()
local mod = C:NewMod("SV_Kalithresh")
mod:SetInstance("SV", "recorrido")

local warn1 = mod:NewAnnounce("spell", 31543)
local spec2 = mod:NewSpecial("stop", 31534)
local timer3 = mod:NewTimer("active", 8, 31534)

mod:On("SPELL_CAST_SUCCESS", { 31543 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 31534 }, function(self, args)
    timer3:Start()
    spec2:Show()
end)
end)
