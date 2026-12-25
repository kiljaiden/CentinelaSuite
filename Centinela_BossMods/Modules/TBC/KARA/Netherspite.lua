-- Centinela 6: KARA_Netherspite (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Netherspite.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Netherspite", "KARA", function()
local mod = C:NewMod("KARA_Netherspite")
mod:SetInstance("KARA", "biblioteca")
mod:SetBerserk(540)
mod:SetYells({
    enUS = { DBM_NS_EMOTE_PHASE_2 = "goes into a nether-fed rage!", DBM_NS_EMOTE_PHASE_1 = "cries out in withdrawal, opening gates to the nether." },
    esES = { DBM_NS_EMOTE_PHASE_2 = "monta en cólera alimentada por el vacío!" },
})
mod:SetLocale({
    enUS = { warningPortal = "Portal Phase", warningBanish = "Banish Phase", timerPortalPhase = "Portal Phase Ends", timerBanishPhase = "Banish Phase Ends" },
    esES = { warningPortal = "Fase de portales", warningBanish = "Fase de destierro", timerPortalPhase = "Fase de portales", timerBanishPhase = "Fase de destierro" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_warningPortal", text = function(m) return m.L.warningPortal end })
local warn2 = mod:NewAnnounce("custom", nil, { key = "custom_warningBanish", text = function(m) return m.L.warningBanish end })
local warn3 = mod:NewAnnounce("cast", 38523)
local warn4 = mod:NewAnnounce("spell", 37063)
local spec5 = mod:NewSpecial("move", 30533)
local timer6 = mod:NewTimer("custom", 61.5, nil, { key = "custom_timerPortalPhase", text = function(m) return m.L.timerPortalPhase end, icon = "Interface\\Icons\\Spell_Arcane_PortalIronforge" })
local timer7 = mod:NewTimer("custom", 30, nil, { key = "custom_timerBanishPhase", text = function(m) return m.L.timerBanishPhase end, icon = "Interface\\Icons\\Spell_Shadow_Cripple" })
local timer8 = mod:NewTimer("cast", 2.5, 38523)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(63.5 - delay)
end

mod:On("SPELL_CAST_START", { 38523 }, function(self, args)
    warn3:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 37014, 37063 }, function(self, args)
    warn4:Show()
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 30533 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 2.5) then spec5:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 30533 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 2.5) then spec5:Show() end
end)

mod:OnEmote("DBM_NS_EMOTE_PHASE_2", function(self)
    local args = nil
    timer6:Stop()
    warn2:Show()
    timer7:Start()
end)

mod:OnEmote("DBM_NS_EMOTE_PHASE_1", function(self)
    local args = nil
    timer7:Stop()
    warn1:Show()
    timer6:Start()
end)
end)
