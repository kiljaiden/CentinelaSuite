-- Centinela 6: BWL_Flamegor (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Flamegor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Flamegor", "BWL", function()
local mod = C:NewMod("BWL_Flamegor")
mod:SetInstance("BWL", "dracos")

local warn1 = mod:NewAnnounce("cast", 23339)
local warn2 = mod:NewAnnounce("cast", 22539)
local warn3 = mod:NewAnnounce("spell", 23342)
local spec4 = mod:NewSpecial("dispel", 23342)
local timer5 = mod:NewTimer("next", 30, 23339)
local timer6 = mod:NewTimer("next", 20, 22539, { default = false })
local timer7 = mod:NewTimer("active", 10, 23342)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(20 - delay)
    timer5:Start(30 - delay)
end

mod:On("SPELL_CAST_START", { 23339 }, function(self, args)
    warn1:Show()
    timer5:Start()
end)

mod:On("SPELL_CAST_START", { 22539 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 23342 }, function(self, args)
    if args:IsSrcTypeHostile() then spec4:Show(args and args.destName) end
    if args:IsSrcTypeHostile() then warn3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 23342 }, function(self, args)
    timer7:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 23342 }, function(self, args)
    timer7:Stop()
end)
end)
