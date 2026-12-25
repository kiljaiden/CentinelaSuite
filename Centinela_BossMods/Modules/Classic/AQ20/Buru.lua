-- Centinela 6: AQ20_Buru (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Buru.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Buru", "AQ20", function()
local mod = C:NewMod("AQ20_Buru")
mod:SetInstance("AQ20", "ruinas")
mod:SetYells({
    enUS = { PursueEmote = "sets eyes on" },
    esES = { PursueEmote = "mira a" },
})
mod:SetLocale({
    enUS = { SpecWarnPursue = "Pursue on you" },
    esES = { SpecWarnPursue = "Buru te está persiguiendo" },
})

local warn1 = mod:NewAnnounce("stack", 96, { default = C.RoleFilter("tank") })
local spec2 = mod:NewSpecial("stack", 96)
local spec3 = mod:NewSpecial("taunt", 96)
local spec4 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnPursue", text = function(m) return m.L.SpecWarnPursue end })
local timer5 = mod:NewTimer("target", 10, 96, { default = C.RoleFilter("tank") })

mod:On("SPELL_AURA_APPLIED", { 96 }, function(self, args)
    timer5:Start(nil, args and args.destName)
    if args:IsPlayer() then spec2:Show(args and args.amount or 1) end
    spec3:Show(args and args.destName)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_REMOVED", { 96 }, function(self, args)
    timer5:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 96 }, function(self, args)
    timer5:Start(nil, args and args.destName)
    if args:IsPlayer() then spec2:Show(args and args.amount or 1) end
    spec3:Show(args and args.destName)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:OnEmote("PursueEmote", function(self)
    local args = nil
    spec4:Show()
end)
end)
