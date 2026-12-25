-- Centinela 6: TK_KaelThas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-TheEye/KaelThas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TK_KaelThas", "TK", function()
local mod = C:NewMod("TK_KaelThas")
mod:SetInstance("TK", "kaelthas")
mod:SetYells({
    enUS = { EmoteGaze = "sets eyes on ([^", YellSang = "You have persevered against some of my best advisors... but none can withstand the might of the Blood Hammer. Behold, Lord Sanguinar!", YellCaper = "Capernian will see to it that your stay here is a short one.", YellTelo = "Well done, you have proven worthy to test your skills against my master engineer, Telonicus.", YellPhase2 = "As you see, I have many weapons in my arsenal....", YellPhase3 = "Perhaps I underestimated you. It would be unfair to make you fight all four advisors at once, but... fair treatment was never shown to my people. I'm just returning the favor.", YellPhase4 = "Alas, sometimes one must take matters into one's own hands. Balamore shanal!", YellPhase5 = "I have not come this far to be stopped! The future I have planned will not be jeopardized! Now you will taste true power!!" },
    esES = { EmoteGaze = "mira a ([^", YellSang = "Habéis sobrevivido a algunos de mis mejores consejeros... pero nadie puede resistir el poder del Martillo de Sangre. ¡He aquí Lord Sanguinar!", YellCaper = "Capernian se encargará de que vuestra visita sea breve.", YellTelo = "Bien hecho. Parecéis dignos de probar vuestras habilidades con mi maestro ingeniero Telonicus.", YellPhase2 = "Como veis, dispongo de un amplio arsenal...", YellPhase3 = "Quizás os subestimé. Sería injusto que os enfrentarais a los cuatro consejeros al mismo tiempo, pero... nunca se le ha brindado un trato justo a mi gente. Así que os devuelvo el favor.", YellPhase4 = "Desafortunadamente hay veces en las que tienes que hacer las cosas con tus propias manos. ¡Balamore shanal!", YellPhase5 = "¡No he llegado hasta aquí para que me detengáis! ¡El futuro que he planeado no se pondrá en peligro! ¡Vais a probar el verdadero poder!" },
})
mod:SetLocale({
    enUS = { WarnEgg = "Phoenix Egg spawned", SpecWarnGaze = "Gaze on YOU - Run away!", SpecWarnEgg = "Phoenix Egg spawned - Change Target!", TimerPhase = "Next Phase", TimerNextGaze = "New Gaze target", TimerRebirth = "Phoenix Rebirth" },
    esES = { WarnEgg = "Huevo de fénix", SpecWarnGaze = "Mirada en ti - ¡huye!", SpecWarnEgg = "Huevo de Fénix - ¡cambia de objetivo!", TimerPhase = "Siguiente fase", TimerNextGaze = "Mirada: Cambio de objetivo", TimerRebirth = "Fénix: Renacimiento" },
})

local warn1 = mod:NewAnnounce("cast", 44863)
local warn2 = mod:NewAnnounce("target", 37027, { default = false })
local warn3 = mod:NewAnnounce("phase", nil, { key = "phase2_3", text = "2" })
local warn4 = mod:NewAnnounce("phase", nil, { key = "phase3_4", text = "3" })
local warn5 = mod:NewAnnounce("phase", nil, { key = "phase4_5", text = "4" })
local warn6 = mod:NewAnnounce("spell", 36834)
local warn7 = mod:NewAnnounce("spell", 36723)
local warn8 = mod:NewAnnounce("spell", 36735)
local warn9 = mod:NewAnnounce("custom", 36723, { key = "custom_WarnEgg", text = function(m) return m.L.WarnEgg end })
local warn10 = mod:NewAnnounce("cast", 36819)
local warn11 = mod:NewAnnounce("phase", nil, { key = "phase5_11", text = "5" })
local warn12 = mod:NewAnnounce("spell", 35966)
local spec13 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnGaze", text = function(m) return m.L.SpecWarnGaze end })
local spec14 = mod:NewSpecial("you", 37027)
local spec15 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnEgg", text = function(m) return m.L.SpecWarnEgg end })
local spec16 = mod:NewSpecial("spell", 36815)
local spec17 = mod:NewSpecial("interrupt", 36819)
local spec18 = mod:NewSpecial("stack", 35859)
local timer19 = mod:NewTimer("custom", 105, 28131, { key = "custom_TimerPhase", text = function(m) return m.L.TimerPhase end })
local timer20 = mod:NewTimer("custom", 8.5, 39414, { key = "custom_TimerNextGaze", text = function(m) return m.L.TimerNextGaze end })
local timer21 = mod:NewTimer("cd", 31, 39427)
local timer22 = mod:NewTimer("target", 60, 37027, { default = false })
local timer23 = mod:NewTimer("cd", 45, 36723)
local timer24 = mod:NewTimer("custom", 15, 36723, { key = "custom_TimerRebirth", text = function(m) return m.L.TimerRebirth end })
local timer25 = mod:NewTimer("cd", 60, 36815)
local timer26 = mod:NewTimer("next", 92, 35941)
local timer27 = mod:NewTimer("active", 32, 35941)
local timer28 = mod:NewTimer("cd", 60, 36797)

mod:On("SPELL_AURA_APPLIED", { 37027 }, function(self, args)
    timer22:Start(nil, args and args.destName)
    if args:IsPlayer() then spec14:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 36815 }, function(self, args)
    spec16:Show()
    timer25:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 35859 }, function(self, args)
    if args:IsPlayer() then spec18:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_REMOVED", { 36815 }, function(self, args)
    spec17:Show(args and args.sourceName)
end)

mod:On("SPELL_AURA_REMOVED", { 37027 }, function(self, args)
    timer22:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_START", { 44863 }, function(self, args)
    warn1:Show()
    timer21:Start()
end)

mod:On("SPELL_CAST_START", { 36819 }, function(self, args)
    warn10:Show()
end)

mod:On("SPELL_CAST_START", { 35941 }, function(self, args)
    warn12:Show()
    timer27:Start()
    timer26:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 36723 }, function(self, args)
    warn7:Show()
    timer23:Start(90)
end)

mod:On("SPELL_CAST_SUCCESS", { 36834 }, function(self, args)
    warn6:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 34341 }, function(self, args)
    warn9:Show()
    spec15:Show()
    timer24:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 37027 }, function(self, args)
    timer22:Start(nil, args and args.destName)
    if args:IsPlayer() then spec14:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 36815 }, function(self, args)
    spec16:Show()
    timer25:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 35859 }, function(self, args)
    if args:IsPlayer() then spec18:Show(args and args.amount or 1) end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 36735 }, function(self, args)
    warn8:Show()
end)

mod:OnEmote("EmoteGaze", function(self)
    local args = nil
    timer20:Start()
    spec13:Show()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    timer19:Start(105)
    warn3:Show("2")
    warn4:Schedule(105)
end)

mod:OnYell("YellPhase3", function(self)
    local args = nil
    warn4:Show("3")
end)

mod:OnYell("YellPhase4", function(self)
    local args = nil
    warn5:Show("4")
    timer19:Stop()
    timer23:Start(50)
    timer25:Start(60)
    timer28:Start(40)
end)

mod:OnYell("YellPhase5", function(self)
    local args = nil
    timer23:Stop()
    timer25:Stop()
    timer19:Start(45)
    warn11:Schedule(45)
    timer26:Start(60)
    timer23:Start(137)
end)
end)
