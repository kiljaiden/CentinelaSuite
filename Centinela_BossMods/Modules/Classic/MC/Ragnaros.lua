-- Centinela 6: MC_Ragnaros (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Ragnaros.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Ragnaros", "MC", function()
local mod = C:NewMod("MC_Ragnaros")
mod:SetInstance("MC", "ragnaros")
mod:SetYells({
    enUS = { Submerge = "COME FORTH, MY SERVANTS! DEFEND YOUR MASTER!", Submerge2 = "YOU CANNOT DEFEAT THE LIVING FLAME! COME YOU MINIONS OF FIRE! COME FORTH, YOU CREATURES OF HATE! YOUR MASTER CALLS!" },
    esES = { Submerge = "¡AVANZAD, MIS SIRVIENTES! ¡DEFENDED A VUESTRO MAESTRO!", Submerge2 = "¡NO PODÉIS VENCER A LA LLAMA VIVIENTE! ¡VENID, ESCLAVOS DEL FUEGO! ¡AVANZAD, CRIATURAS DEL ODIO! ¡VUESTRO MAESTRO OS LLAMA!" },
})

local warn1 = mod:NewAnnounce("spell", 20566)
local warn2 = mod:NewAnnounce("spell", 21107)
local warn3 = mod:NewAnnounce("spell", 20568)
local timer4 = mod:NewTimer("cd", 25, 20566)
local timer5 = mod:NewTimer("next", 180, 21107)
local timer6 = mod:NewTimer("next", 90, 20568)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(30 - delay)
    timer5:Start(180 - delay)
end

mod:On("SPELL_CAST_START", { 20568 }, function(self, args)
    timer6:Stop()
    warn3:Show()
    timer4:Start(30)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 20566 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:OnYell("Submerge", function(self)
    local args = nil
    timer4:Stop()
    timer5:Stop()
    warn2:Show()
    timer6:Start()
end)

mod:OnYell("Submerge2", function(self)
    local args = nil
    timer4:Stop()
    timer5:Stop()
    warn2:Show()
    timer6:Start()
end)
end)
