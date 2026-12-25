-- Centinela 6: MAG_Magtheridon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Magtheridon/Magtheridon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MAG_Magtheridon", "MAG", function()
local mod = C:NewMod("MAG_Magtheridon")
mod:SetInstance("MAG", "guarida")
mod:SetYells({
    enUS = { DBM_MAG_YELL_PHASE2 = "I... am... unleashed!", DBM_MAG_ALTERNATIVE_YELL_PHASE2 = "Thank you for releasing me. Now... die!", DBM_MAG_YELL_PHASE3 = "I will not be taken so easily! Let the walls of this prison tremble... and fall!", DBM_MAG_EMOTE_PULL = "'s bonds begin to weaken!" },
    esES = { DBM_MAG_YELL_PHASE2 = "¡He... sido... liberado!", DBM_MAG_YELL_PHASE3 = "¡No me dejaré encerrar tan fácilmente! ¡Que tiemblen las paredes de esta prisión... y se derrumben!", DBM_MAG_EMOTE_PULL = "empiezan a aflojarse!" },
})
mod:SetPullYell("DBM_MAG_EMOTE_PULL")
mod:SetLocale({
    enUS = { timerP2 = "Phase 2" },
    esES = { timerP2 = "Fase 2" },
})

local warn1 = mod:NewAnnounce("spell", 30528)
local warn2 = mod:NewAnnounce("spell", 30511)
local warn3 = mod:NewAnnounce("phase", nil, { key = "phase2_3", text = "2" })
local warn4 = mod:NewAnnounce("spell", 30757)
local warn5 = mod:NewAnnounce("spell", 30657)
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase3_6", text = "3" })
local spec7 = mod:NewSpecial("interrupt", 30616)
local spec8 = mod:NewSpecial("interrupt", 30528)
local timer9 = mod:NewTimer("cast", 2, 30528)
local timer10 = mod:NewTimer("custom", 120, nil, { key = "custom_timerP2", text = function(m) return m.L.timerP2 end, icon = "Interface\\Icons\\INV_Weapon_Halberd16" })
local timer11 = mod:NewTimer("cd", 30, 30757)
local timer12 = mod:NewTimer("cd", 50, 30657)
local timer13 = mod:NewTimer("cd", 60, 30616)

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(120 - delay)
end

mod:On("SPELL_CAST_START", { 30528 }, function(self, args)
    spec8:Show(args and args.sourceName)
    timer9:Start()
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 30616 }, function(self, args)
    spec7:Show(args and args.sourceName)
    timer13:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 30511 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30657 }, function(self, args)
    timer12:Start()
    warn5:Show()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 40637 }, function(self, args)
    timer11:Start()
    warn4:Show()
end)

mod:OnYell("DBM_MAG_YELL_PHASE2", function(self)
    local args = nil
    warn3:Show("2")
    timer13:Start()
    timer10:Stop()
    timer11:Start(10)
    timer12:Start(40)
end)

mod:OnYell("DBM_MAG_ALTERNATIVE_YELL_PHASE2", function(self)
    local args = nil
    warn3:Show("2")
    timer13:Start()
    timer10:Stop()
    timer11:Start(10)
    timer12:Start(40)
end)

mod:OnYell("DBM_MAG_YELL_PHASE3", function(self)
    local args = nil
    warn6:Show("3")
    timer13:Stop()
end)
end)
