-- Centinela 6: ONY_Onyxia (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Onyxia/Onyxia.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ONY_Onyxia", "ONY", function()
local mod = C:NewMod("ONY_Onyxia")
mod:SetInstance("ONY", "guarida")
mod:SetYells({
    enUS = { YellP2 = "This meaningless exertion bores me. I'll incinerate you all from above!", YellP3 = "It seems you'll need another lesson, mortals!" },
    esES = { YellP2 = "Este ejercicio sin sentido me aburre. ¡Os inceneraré a todos desde arriba!", YellP3 = "¡Parece ser que vais a necesitar otra lección, mortales!" },
})

local warn1 = mod:NewAnnounce("spell", 18500, { default = C.RoleFilter("tank") })
local timer2 = mod:NewTimer("cd", 13.3, 18435, { default = C.RoleFilter("tank") })
local warn3 = mod:NewAnnounce("phase", nil, { key = "phase2_3", text = "2" })
local warn4 = mod:NewAnnounce("soon", 17646)
local spec5 = mod:NewSpecial("spell", 18584)
local spec6 = mod:NewSpecial("spell", 68959, { default = C.RoleFilter("tank", "dps") })
local spec7 = mod:NewSpecial("run", 68958)
local timer8 = mod:NewTimer("cast", 8, 18584)
local timer9 = mod:NewTimer("cd", 35, 18584)
local timer10 = mod:NewTimer("next", 105, 17646)
local timer11 = mod:NewTimer("next", 44.9, 68959, { default = C.RoleFilter("tank", "dps") })
local warn12 = mod:NewAnnounce("phase", nil, { key = "phase3_12", text = "3" })
local spec13 = mod:NewSpecial("spell", 18431)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(12.1 - delay)
end

mod:On("SPELL_CAST_START", { 68958 }, function(self, args)
    spec7:Show()
end)

mod:On("SPELL_CAST_START", { 17086, 18351, 18564, 18576, 18584, 18596, 18609, 18617 }, function(self, args)
    spec5:Show()
    timer8:Start()
    timer9:Start()
end)

mod:On("SPELL_CAST_START", { 18435, 68970 }, function(self, args)
    timer2:Start()
end)

mod:On("SPELL_CAST_START", { 18431 }, function(self, args)
    spec13:Show()
end)

mod:On("SPELL_CAST_START", { 18500, 69293 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 68959, 68963 }, function(self, args)
    spec6:Show()
    timer11:Start()
end)

mod:OnYell("YellP2", function(self)
    local args = nil
    warn3:Show("2")
    timer11:Start(20)
    timer9:Start(75.5)
    timer2:Stop()
end)

mod:OnYell("YellP3", function(self)
    local args = nil
    warn12:Show("3")
    timer10:Stop()
    timer9:Stop()
    timer11:Stop()
    warn4:Cancel()
end)
end)
