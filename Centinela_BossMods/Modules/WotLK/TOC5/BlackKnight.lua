-- Centinela 6: TOC5_BlackKnight (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TrialoftheChampion/Black_Knight.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC5_BlackKnight", "TOC5", function()
local mod = C:NewMod("TOC5_BlackKnight")
mod:SetInstance("TOC5", "campeon")
mod:SetYells({
    enUS = { YellCombatEnd = "My congratulations, champions. Through trials both planned and unexpected, you have triumphed." },
    esES = { YellCombatEnd = "¡No! No debo fallar... otra vez..." },
})
mod:SetKillYell("YellCombatEnd")

local warn1 = mod:NewAnnounce("target", 67823)
local spec2 = mod:NewSpecial("move", 67781)
local spec3 = mod:NewSpecial("run", 67751)
local timer4 = mod:NewTimer("target", 10, 67823)
local timer5 = mod:NewTimer("cast", 4, 67729)

mod:On("SPELL_CAST_START", { 67729, 67886 }, function(self, args)
    if self:Throttle("spec3_Show", 2) then spec3:Show() end
    if self:Throttle("timer5_Start", 2) then timer5:Start() end
end)

mod:On("SPELL_DAMAGE", { 67781, 67876 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec2_Show", 3) then spec2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 67823, 67882 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 67751 }, function(self, args)
    if self:Throttle("spec3_Show", 2) then spec3:Show() end
end)

mod:On("SPELL_MISSED", { 67781, 67876 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec2_Show", 3) then spec2:Show() end
end)
end)
