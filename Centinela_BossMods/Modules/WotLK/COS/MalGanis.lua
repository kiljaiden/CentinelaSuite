-- Centinela 6: COS_MalGanis (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/OldStratholme/MalGanis.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("COS_MalGanis", "COS", function()
local mod = C:NewMod("COS_MalGanis")
mod:SetInstance("COS", "ayuntamiento")
mod:SetYells({
    enUS = { Outro = "Your journey has just begun, young prince. Gather your forces and meet me in the arctic land of Northrend. It is there that we shall settle the score between us. It is there that your true destiny will unfold." },
    esES = { Outro = "Tu viaje acaba de comenzar, joven Príncipe. Reúne a tus tropas y ven a verme en las árticas tierras de Rasganorte. Allí ajustaremos cuentas. Allí es donde se desvelará tu verdadero destino." },
})
mod:SetKillYell("Outro")

local warn1 = mod:NewAnnounce("target", 52721)
local timer2 = mod:NewTimer("target", 10, 52721)
local timer3 = mod:NewTimer("cd", 20, 52721)

mod:On("SPELL_AURA_APPLIED", { 52721, 58849 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 52721, 58849 }, function(self, args)
    timer2:Stop()
end)
end)
