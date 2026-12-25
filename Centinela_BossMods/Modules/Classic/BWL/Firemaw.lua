-- Centinela 6: BWL_Firemaw (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Firemaw.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Firemaw", "BWL", function()
local mod = C:NewMod("BWL_Firemaw")
mod:SetInstance("BWL", "dracos")

local warn1 = mod:NewAnnounce("cast", 23339)
local warn2 = mod:NewAnnounce("cast", 22539)
local warn3 = mod:NewAnnounce("stack", 23341)
local timer4 = mod:NewTimer("next", 30, 23339)
local timer5 = mod:NewTimer("next", 20, 22539, { default = false })

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(20 - delay)
    timer4:Start(30 - delay)
end

mod:On("SPELL_CAST_START", { 23339 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:On("SPELL_CAST_START", { 22539 }, function(self, args)
    warn2:Show()
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 23341 }, function(self, args)
    if args:IsPlayer() then warn3:Show(args and args.destName, args and args.amount or 1) end
end)
end)
