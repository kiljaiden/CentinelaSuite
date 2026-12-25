-- Centinela 6: SSC_Leotheras (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/Leotheras.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_Leotheras", "SSC", function()
local mod = C:NewMod("SSC_Leotheras")
mod:SetInstance("SSC", "caverna")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellDemon = "Be gone, trifling elf%.", YellPhase2 = "No... no! What have you done? I am the master! Do you hear me? I am... aaggh! Can't... contain him.", YellPull = "Finally, my banishment ends!" },
    esES = { YellDemon = "Desaparece, elfo pusilánime. ¡Yo mando ahora!", YellPhase2 = "¿Qué has hecho? ¡Yo soy el maestro!", YellPull = "¡Al fin acaba mi destierro!" },
})
mod:SetPullYell("YellPull")

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local spec2 = mod:NewSpecial("run", 37640)
local spec3 = mod:NewSpecial("you", 37676)
local timer4 = mod:NewTimer("cd", 27, 37640)
local timer5 = mod:NewTimer("active", 12, 37640)
local timer6 = mod:NewTimer("cd", 26, 37676)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(15)
end

mod:On("SPELL_AURA_APPLIED", { 37640 }, function(self, args)
    spec2:Show()
    timer5:Start()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 37676 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
end)

mod:OnYell("YellDemon", function(self)
    local args = nil
    timer5:Stop()
    timer4:Stop()
    timer6:Start()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    timer5:Stop()
    timer4:Stop()
    timer6:Stop()
    warn1:Show("2")
    timer4:Start(11.5)
end)
end)
