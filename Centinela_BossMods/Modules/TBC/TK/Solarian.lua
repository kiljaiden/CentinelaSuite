-- Centinela 6: TK_Solarian (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-TheEye/Solarian.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TK_Solarian", "TK", function()
local mod = C:NewMod("TK_Solarian")
mod:SetInstance("TK", "puentes")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellSplit1 = "I will crush your delusions of grandeur!", YellSplit2 = "You are hopelessly outmatched!", YellPhase2 = "I become" },
    esES = { YellSplit1 = "¡Aplastaré vuestros delirios de grandeza!", YellSplit2 = "¡Os superamos con creces!", YellPhase2 = "Me FUNDO... ¡con el VACÍO!" },
})
mod:SetLocale({
    enUS = { WarnSplit = "Split", WarnAgent = "Agents spawned", WarnPriest = "Priests and Solarian spawned", TimerSplit = "Next Split", TimerAgent = "Agents incoming", TimerPriest = "Priests & Solarian incoming" },
    esES = { WarnSplit = "Separación de banda", WarnAgent = "Agentes", WarnPriest = "Sacerdotes y Solarian", TimerSplit = "Siguiente separación", TimerAgent = "Siguientes agentes", TimerPriest = "Sacerdotes y Solarian" },
})

local warn1 = mod:NewAnnounce("target", 33045)
local warn2 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnSplit", text = function(m) return m.L.WarnSplit end })
local warn3 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnAgent", text = function(m) return m.L.WarnAgent end })
local warn4 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnPriest", text = function(m) return m.L.WarnPriest end })
local warn5 = mod:NewAnnounce("phase", nil, { key = "phase2_5", text = "2" })
local spec6 = mod:NewSpecial("interrupt", 37135)
local spec7 = mod:NewSpecial("run", 42783)
local say8 = mod:NewSay(42783)
local timer9 = mod:NewTimer("target", 8, 33045)
local timer10 = mod:NewTimer("custom", 90, 39414, { key = "custom_TimerSplit", text = function(m) return m.L.TimerSplit end })
local timer11 = mod:NewTimer("custom", 4, 39414, { key = "custom_TimerAgent", text = function(m) return m.L.TimerAgent end })
local timer12 = mod:NewTimer("custom", 20, 39414, { key = "custom_TimerPriest", text = function(m) return m.L.TimerPriest end })

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(50 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 42783, 33045 }, function(self, args)
    timer9:Start(nil, args and args.destName)
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 42783, 33045 }, function(self, args)
    timer9:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_START", { 37135 }, function(self, args)
    spec6:Show(args and args.sourceName)
end)

mod:OnYell("YellSplit1", function(self)
    local args = nil
    warn2:Show()
    timer11:Start()
    warn3:Schedule(4)
    timer12:Start()
    warn4:Schedule(20)
    timer10:Start()
end)

mod:OnYell("YellSplit2", function(self)
    local args = nil
    warn2:Show()
    timer11:Start()
    warn3:Schedule(4)
    timer12:Start()
    warn4:Schedule(20)
    timer10:Start()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    warn5:Show("2")
    timer11:Stop()
    warn3:Cancel()
    timer12:Stop()
    warn4:Cancel()
    timer10:Stop()
end)
end)
