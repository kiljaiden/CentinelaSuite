-- Centinela 6: ULD_Ignis (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Ignis.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Ignis", "ULD", function()
local mod = C:NewMod("ULD_Ignis")
mod:SetInstance("ULD", "asedio")

local warn1 = mod:NewAnnounce("target", 63477)
local warn2 = mod:NewAnnounce("count", 62488)
local spec3 = mod:NewSpecial("stop", 63472)
local spec4 = mod:NewSpecial("switch", 62382, { default = C.RoleFilter("dps") })
local timer5 = mod:NewTimer("cast", 2.7, 63472)
local timer6 = mod:NewTimer("cd", 45.1, 63472)
local timer7 = mod:NewTimer("cd", 30, 62488)
local timer8 = mod:NewTimer("cast", 3, 63473)
local timer9 = mod:NewTimer("cd", 31, 63473)
local timer10 = mod:NewTimer("target", 10, 63477)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(15 - delay)
    timer9:Start(25 - delay)
    timer6:Start(30 - delay)
end

mod:On("SPELL_CAST_START", { 62680, 63472 }, function(self, args)
    timer5:Start()
    spec3:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_START", { 62488 }, function(self, args)
    warn2:Show(self:Count("warn2"))
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62548, 63474 }, function(self, args)
    timer8:Start()
    timer9:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62717, 63477 }, function(self, args)
    warn1:Show((args and args.destName))
    timer10:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 62382 }, function(self, args)
    if self:Throttle("spec4_Show", 5) then spec4:Show() end
end)
end)
