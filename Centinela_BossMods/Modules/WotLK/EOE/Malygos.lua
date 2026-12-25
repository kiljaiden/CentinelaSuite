-- Centinela 6: EOE_Malygos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-EyeOfEternity/Malygos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("EOE_Malygos", "EOE", function()
local mod = C:NewMod("EOE_Malygos")
mod:SetInstance("EOE", "ojo")
mod:SetBerserk(615)
mod:SetYells({
    enUS = { YellPhase2 = "I had hoped to end your lives quickly", YellBreath = "You will not succeed while I draw breath!", YellPhase3 = "Now your benefactors make their", EmoteSurge = "fixes his eyes on you!", YellPull = "My patience has reached its limit. I will be rid of you!" },
    esES = { YellPhase2 = "Esperaba acabar con vuestras vidas rápidamente", YellBreath = "¡No lo conseguiréis mientras me quede aliento!", YellPhase3 = "Ahora aparecen vuestros benefactores, ¡pero llegan demasiado tarde!", EmoteSurge = "fija su mirada en ti!", YellPull = "Habéis agotado mi paciencia. ¡Me desharé de vosotros!" },
})
mod:SetPullYell("YellPull")

local warn1 = mod:NewAnnounce("spell", 56140)
local warn2 = mod:NewAnnounce("spell", 56105)
local warn3 = mod:NewAnnounce("soon", 56105)
local timer4 = mod:NewTimer("next", 30, 56140)
local timer5 = mod:NewTimer("cast", 11, 56105)
local timer6 = mod:NewTimer("next", 60, 56105)
local warn7 = mod:NewAnnounce("phase", nil, { key = "phase2_7", text = "2" })
local warn8 = mod:NewAnnounce("soon", 56505)
local spec9 = mod:NewSpecial("spell", 56505)
local timer10 = mod:NewTimer("active", 8, 56505)
local timer11 = mod:NewTimer("cd", 59, 56505)
local timer12 = mod:NewTimer("phase", 22, nil)
local warn13 = mod:NewAnnounce("phase", nil, { key = "phase3_13", text = "3" })
local warn14 = mod:NewAnnounce("target", 60936)
local spec15 = mod:NewSpecial("spell", 60936)
local spec16 = mod:NewSpecial("you", 60936)
local timer17 = mod:NewTimer("cd", 10, 57430)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(38.7)
    timer4:Start(28.1 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 60936, 57407 }, function(self, args)
    warn14:CombinedShow(0.5, args and args.destName)
    spec15:Show()
end)

mod:On("SPELL_CAST_START", { 56505 }, function(self, args)
    spec9:Show()
    timer10:Start()
    timer11:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 56105 }, function(self, args)
    timer6:Start()
    warn3:Schedule(54)
    warn2:Show()
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 57430 }, function(self, args)
    timer17:Start()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 56140 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    timer4:Stop()
    timer6:Stop()
    warn3:Cancel()
    warn7:Show("2")
    timer12:Start()
    timer11:Start(67.9)
end)

mod:OnYell("YellBreath", function(self)
    local args = nil
    warn8:Show()
end)

mod:OnYell("YellPhase3", function(self)
    local args = nil
    warn13:Show("3")
    timer11:Stop()
    timer17:Start(20.2)
end)

mod:OnEmote("EmoteSurge", function(self)
    local args = nil
    warn14:CombinedShow(0.2, args and args.destName)
    spec16:Show()
end)
end)
