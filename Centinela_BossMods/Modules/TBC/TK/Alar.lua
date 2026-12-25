-- Centinela 6: TK_Alar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-TheEye/Alar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TK_Alar", "TK", function()
local mod = C:NewMod("TK_Alar")
mod:SetInstance("TK", "puentes")
mod:SetBerserk(600)
mod:SetLocale({
    enUS = { NextPlatform = "Max Platform length" },
    esES = { NextPlatform = "Siguiente plataforma (max.)" },
})

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local warn2 = mod:NewAnnounce("target", 35410)
local spec3 = mod:NewSpecial("spell", 34229)
local spec4 = mod:NewSpecial("move", 35383)
local spec5 = mod:NewSpecial("taunt", 35410)
local timer6 = mod:NewTimer("cast", 10, 34229)
local timer7 = mod:NewTimer("cd", 52, 35181)
local timer8 = mod:NewTimer("target", 60, 35410, { default = C.RoleFilter("tank") })
local timer9 = mod:NewTimer("custom", 34, 40192, { key = "custom_NextPlatform", text = function(m) return m.L.NextPlatform end })

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(35 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 34229 }, function(self, args)
    spec3:Show()
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 35383 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 3) then spec4:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 35410 }, function(self, args)
    warn2:Show((args and args.destName))
    if not args:IsPlayer() then spec5:Show(args and args.destName) end
    timer8:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 35410 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_HEAL", { 34342 }, function(self, args)
    warn1:Show("2")
    timer7:Start(30)
    timer9:Stop()
end)
end)
