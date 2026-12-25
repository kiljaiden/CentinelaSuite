-- Centinela 6: NEX_Ormorok (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheNexus/OrmorokTheTreeShaper.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NEX_Ormorok", "NEX", function()
local mod = C:NewMod("NEX_Ormorok")
mod:SetInstance("NEX", "salas")

local warn1 = mod:NewAnnounce("spell", 48017, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("spell", 61564)
local spec3 = mod:NewSpecial("stop", 47981)
local spec4 = mod:NewSpecial("spell", 47958)
local timer5 = mod:NewTimer("active", 15, 47981)
local timer6 = mod:NewTimer("cd", 30, 47981)
local timer7 = mod:NewTimer("cd", 12.1, 47958)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(10 - delay)
    timer6:Start(20 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 47958, 57082, 57083 }, function(self, args)
    spec4:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 48017, 57086 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 47981 }, function(self, args)
    spec3:Show()
    timer5:Start()
    timer6:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 47981 }, function(self, args)
    timer5:Stop()
end)

mod:On("SPELL_SUMMON", { 61564 }, function(self, args)
    warn2:Show()
end)
end)
