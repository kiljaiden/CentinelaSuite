-- Centinela 6: TOC5_Paletress (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TrialoftheChampion/Confessor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC5_Paletress", "TOC5", function()
local mod = C:NewMod("TOC5_Paletress")
mod:SetInstance("TOC5", "campeon")
mod:SetYells({
    enUS = { YellCombatEnd = "Excellent work!" },
    esES = { YellCombatEnd = "¡Un trabajo excelente!" },
})
mod:SetKillYell("YellCombatEnd")

local warn1 = mod:NewAnnounce("target", 66515)
local warn2 = mod:NewAnnounce("target", 66620, { default = C.RoleFilter("tank", "healer") })
local spec3 = mod:NewSpecial("dispel", 66538)
local spec4 = mod:NewSpecial("dispel", 66619)
local timer5 = mod:NewTimer("target", 12, 67679)
local timer6 = mod:NewTimer("target", 8, 66538)
local timer7 = mod:NewTimer("target", 5, 66619)

mod:On("SPELL_AURA_APPLIED", { 66515 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 66620, 67679 }, function(self, args)
    warn2:Show((args and args.destName))
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 66538, 67676 }, function(self, args)
    spec3:Show(args and args.destName)
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 66619, 67678 }, function(self, args)
    spec4:Show(args and args.destName)
    timer7:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 66538, 67676 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 66619, 67678 }, function(self, args)
    timer7:Stop(args and args.destName)
end)
end)
