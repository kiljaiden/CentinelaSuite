-- Centinela 6: TOC5_Eadric (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TrialoftheChampion/Eadric_the_Pure.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC5_Eadric", "TOC5", function()
local mod = C:NewMod("TOC5_Eadric")
mod:SetInstance("TOC5", "campeon")
mod:SetYells({
    enUS = { YellCombatEnd = "I yield! I submit. Excellent work. May I run away now?" },
    esES = { YellCombatEnd = "¡Me rindo! Lo admito. Un trabajo excelente. ¿Puedo escaparme ya?" },
})
mod:SetKillYell("YellCombatEnd")

local warn1 = mod:NewAnnounce("spell", 66867)
local warn2 = mod:NewAnnounce("target", 66889)
local spec3 = mod:NewSpecial("spell", 66935)
local spec4 = mod:NewSpecial("dispel", 66940, { default = C.RoleFilter("healer") })
local spec5 = mod:NewSpecial("you", 66905)
local timer6 = mod:NewTimer("active", 6, 66889)

mod:On("SPELL_CAST_START", { 66935 }, function(self, args)
    spec3:Show()
end)

mod:On("SPELL_CAST_START", { 66867 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 66940 }, function(self, args)
    spec4:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 66889 }, function(self, args)
    warn2:Show((args and args.destName))
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 66905 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)
end)
