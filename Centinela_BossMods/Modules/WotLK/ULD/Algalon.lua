-- Centinela 6: ULD_Algalon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Algalon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Algalon", "ULD", function()
local mod = C:NewMod("ULD_Algalon")
mod:SetInstance("ULD", "observatorio")
mod:SetBerserk(360)
mod:SetYells({
    enUS = { Emote_CollapsingStar = "begins to Summon Collapsing Stars!", Phase2 = "Behold the tools of creation!", YellKill = "I have seen worlds bathed in the Makers' flames, their denizens fading without as much as a whimper. Entire planetary systems born and razed in the time that it takes your mortal hearts to beat once. Yet all throughout, my own heart devoid of emotion... of empathy. I. Have. Felt. Nothing. A million-million lives wasted. Had they all held within them your tenacity? Had they all loved life as you do?" },
    esES = { Emote_CollapsingStar = "comienza a invocar estrellas en colapso!", Phase2 = "¡Observad las herramientas de la creación!", YellKill = "He visto mundos hundirse en las llamas de los Creadores, como se desvanecían sus habitantes sin apenas un gemido. He visto sistemas planetarios enteros crearse y ser arrasados en lo que vuestros mortales corazones laten una sola vez. Y mi corazón permaneció desprovisto de emoción... de empatía. Yo... no... sentí... nada. Millones de vidas malgastadas ¿Acaso compartían vuestra tenacidad? ¿Amaban la vida como vosotros?" },
})
mod:SetKillYell("YellKill")
mod:SetLocale({
    enUS = { NextCollapsingStar = "Next Collapsing Star" },
    esES = { NextCollapsingStar = "Siguiente Estrella en colapso" },
})

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local warn2 = mod:NewAnnounce("soon", 64584)
local warn3 = mod:NewAnnounce("spell", 65108)
local warn4 = mod:NewAnnounce("stack", 64412, { default = C.RoleFilter("tank", "healer") })
local spec5 = mod:NewSpecial("stack", 64412)
local spec6 = mod:NewSpecial("spell", 64584)
local spec7 = mod:NewSpecial("spell", 64596)
local timer8 = mod:NewTimer("next", 91, 64584)
local timer9 = mod:NewTimer("cast", 8, 64584)
local timer10 = mod:NewTimer("custom", 60, nil, { key = "custom_NextCollapsingStar", text = function(m) return m.L.NextCollapsingStar end, icon = "Interface\\Icons\\INV_Enchant_EssenceCosmicGreater" })
local timer11 = mod:NewTimer("cd", 25.5, 64596)
local timer12 = mod:NewTimer("cast", 4.5, 64596)
local timer13 = mod:NewTimer("target", 45, 64412, { default = C.RoleFilter("tank") })
local timer14 = mod:NewTimer("next", 15.5, 64412, { default = C.RoleFilter("tank") })

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(25 - delay)
    timer11:Start(35 - delay)
    warn2:Schedule(100 - delay)
    timer8:Start(100 - delay)
end

mod:On("SPELL_CAST_START", { 64584, 64443 }, function(self, args)
    timer9:Start()
    timer8:Start()
    warn2:Schedule(81)
    spec6:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 65108, 64122 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 64598, 62301 }, function(self, args)
    timer12:Start()
    timer11:Start()
    spec7:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 64412 }, function(self, args)
    timer14:Start()
    if args:IsPlayer() then spec5:Show(args and args.amount or 1) end
    timer13:Start(nil, args and args.destName)
    warn4:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_REMOVED", { 64412 }, function(self, args)
    timer13:Stop(args and args.destName)
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 65311 }, function(self, args)
    timer10:Start(16)
    timer11:Start(26)
    warn2:Schedule(80)
    timer8:Start(90)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 64412 }, function(self, args)
    timer14:Start()
    if args:IsPlayer() then spec5:Show(args and args.amount or 1) end
    timer13:Start(nil, args and args.destName)
    warn4:Show(args and args.destName, args and args.amount or 1)
end)

mod:OnEmote("Emote_CollapsingStar", function(self)
    local args = nil
    timer10:Start()
end)

mod:OnYell("Phase2", function(self)
    local args = nil
    timer10:Stop()
    warn1:Show("2")
end)
end)
