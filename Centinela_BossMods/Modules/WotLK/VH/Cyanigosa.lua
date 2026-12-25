-- Centinela 6: VH_Cyanigosa (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/VioletHold/Cyanigosa.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VH_Cyanigosa", "VH", function()
local mod = C:NewMod("VH_Cyanigosa")
mod:SetInstance("VH", "celdas")

local warn1 = mod:NewAnnounce("spell", 58694)
local warn2 = mod:NewAnnounce("spell", 58693)
local spec3 = mod:NewSpecial("dispel", 59374, { default = C.RoleFilter("healer") })
local timer4 = mod:NewTimer("cd", 35, 58694)
local timer5 = mod:NewTimer("target", 8, 59374, { default = C.RoleFilter("healer") })

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(30 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 58694 }, function(self, args)
    warn1:Show()
    timer4:Stop()
    timer4:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 58693, 59369 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 59374 }, function(self, args)
    spec3:Show(args and args.destName)
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 59374 }, function(self, args)
    timer5:Stop(args and args.destName)
end)
end)
