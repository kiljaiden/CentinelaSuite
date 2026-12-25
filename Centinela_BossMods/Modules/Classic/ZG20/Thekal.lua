-- Centinela 6: ZG20_Thekal (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Thekal.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Thekal", "ZG20", function()
local mod = C:NewMod("ZG20_Thekal")
mod:SetInstance("ZG20", "sacerdotes")
mod:SetYells({
    enUS = { PriestDied = "dies.", YellPhase2 = "Shirvallah, fill me with your RAGE!", YellKill = "Hakkar binds me no more!  Peace at last!" },
    esES = { PriestDied = "muere.", YellPhase2 = "Shirvallah, ¡lléname de tu IRA!", YellKill = "¡Estoy libre de Hakkar! ¡Por fin tengo paz!" },
})
mod:SetKillYell("YellKill")
mod:SetLocale({
    enUS = { WarnSimulKill = "First add down - Resurrection in ~15 seconds", TimerSimulKill = "Resurrection" },
    esES = { WarnSimulKill = "Primer esbirro muerto - Resurrección en ~15 segundos", TimerSimulKill = "Resurrección" },
})

local warn1 = mod:NewAnnounce("custom", 24173, { key = "custom_WarnSimulKill", text = function(m) return m.L.WarnSimulKill end })
local warn2 = mod:NewAnnounce("target", 21060)
local warn3 = mod:NewAnnounce("target", 12540)
local warn4 = mod:NewAnnounce("phase", nil, { key = "phase2_4", text = "2" })
local warn5 = mod:NewAnnounce("spell", 24183)
local spec6 = mod:NewSpecial("interrupt", 24208)
local timer7 = mod:NewTimer("custom", 15, 24173, { key = "custom_TimerSimulKill", text = function(m) return m.L.TimerSimulKill end })
local timer8 = mod:NewTimer("target", 10, 21060)
local timer9 = mod:NewTimer("target", 4, 12540)

mod:On("SPELL_CAST_START", { 24208 }, function(self, args)
    if args:IsSrcTypeHostile() then spec6:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 21060 }, function(self, args)
    warn2:Show((args and args.destName))
    timer8:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 12540 }, function(self, args)
    warn3:Show((args and args.destName))
    timer9:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 21060 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 12540 }, function(self, args)
    timer9:Stop(args and args.destName)
end)

mod:On("SPELL_SUMMON", { 24183 }, function(self, args)
    warn5:Show()
end)

mod:OnEmote("PriestDied", function(self)
    local args = nil
    if self:Throttle("warn1_Show", 20) then warn1:Show() end
    if self:Throttle("timer7_Start", 20) then timer7:Start() end
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    warn4:Show("2")
    timer7:Stop()
end)
end)
