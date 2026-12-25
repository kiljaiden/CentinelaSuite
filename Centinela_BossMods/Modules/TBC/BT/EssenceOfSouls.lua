-- Centinela 6: BT_EssenceOfSouls (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/EssenceOfSouls.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_EssenceOfSouls", "BT", function()
local mod = C:NewMod("BT_EssenceOfSouls")
mod:SetInstance("BT", "pesar")
mod:SetYells({
    enUS = { Phase1End = "I don't want to go back!", Phase2End = "I won't be far!" },
    esES = {  },
})
mod:SetLocale({
    enUS = { WarnMana = "Zero Mana in 30 sec", TimerMana = "Mana 0" },
    esES = { WarnMana = "Sin maná en 30 s", TimerMana = "Sin maná" },
})

local warn1 = mod:NewAnnounce("target", 41294, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("target", 41303, { default = C.RoleFilter("healer") })
local warn3 = mod:NewAnnounce("spell", 41305, { default = C.RoleFilter("tank", "healer") })
local warn4 = mod:NewAnnounce("soon", 41305)
local warn5 = mod:NewAnnounce("ended", 41305, { default = C.RoleFilter("tank", "healer") })
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase2_6", text = "2" })
local warn7 = mod:NewAnnounce("custom", 41350, { key = "custom_WarnMana", text = function(m) return m.L.WarnMana end })
local warn8 = mod:NewAnnounce("target", 41410)
local spec9 = mod:NewSpecial("interrupt", 41426)
local warn10 = mod:NewAnnounce("phase", nil, { key = "phase3_10", text = "3" })
local warn11 = mod:NewAnnounce("spell", 41545, { default = C.RoleFilter("tank") })
local warn12 = mod:NewAnnounce("target", 41376)
local spec13 = mod:NewSpecial("dispel", 41431)
local spec14 = mod:NewSpecial("you", 41376)
local timer15 = mod:NewTimer("phase", 41, nil)
local timer16 = mod:NewTimer("active", 8, 41305, { default = C.RoleFilter("tank", "healer") })
local timer17 = mod:NewTimer("next", 40, 41305, { default = C.RoleFilter("tank", "healer") })
local timer18 = mod:NewTimer("target", 10, 41410)
local timer19 = mod:NewTimer("next", 30, 41410)
local timer20 = mod:NewTimer("custom", 160, 41350, { key = "custom_TimerMana", text = function(m) return m.L.TimerMana end })
local timer21 = mod:NewTimer("cd", 5, 41426)
local timer22 = mod:NewTimer("cd", 15, 41431)
local timer23 = mod:NewTimer("cd", 10, 41545, { default = C.RoleFilter("tank") })

function mod:OnCombatStart(delay)
    local args = nil
    timer17:Start(49 - delay)
    warn4:Schedule(44 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 41305 }, function(self, args)
    warn3:Show()
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41431 }, function(self, args)
    timer22:Start()
    spec13:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 41376 }, function(self, args)
    warn12:CombinedShow(0.3, args and args.destName)
    if args:IsPlayer() then spec14:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 41303 }, function(self, args)
    warn2:CombinedShow(1, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 41294 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 41410 }, function(self, args)
    warn8:Show((args and args.destName))
    timer18:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 41305 }, function(self, args)
    warn5:Show()
    warn4:Schedule(35)
    timer17:Start()
end)

mod:On("SPELL_CAST_START", { 41410 }, function(self, args)
    timer19:Start()
end)

mod:On("SPELL_CAST_START", { 41426 }, function(self, args)
    timer21:Start()
    spec9:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 41350 }, function(self, args)
    warn6:Show("2")
    warn7:Schedule(130)
    timer20:Start()
    timer22:Start(13)
    timer19:Start(25)
end)

mod:On("SPELL_CAST_SUCCESS", { 41337 }, function(self, args)
    warn10:Show("3")
    timer23:Start()
end)

mod:On("SPELL_DAMAGE", { 41545 }, function(self, args)
    if self:Throttle("warn11_Show", 3) then warn11:Show() end
    if self:Throttle("timer23_Start", 3) then timer23:Start() end
end)

mod:On("SPELL_MISSED", { 41545 }, function(self, args)
    if self:Throttle("warn11_Show", 3) then warn11:Show() end
    if self:Throttle("timer23_Start", 3) then timer23:Start() end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    warn5:Cancel()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    warn4:Cancel()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    warn7:Cancel()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer17:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer16:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer20:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer22:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer19:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer21:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 28819 }, function(self, args)
    timer15:Start()
end)

mod:OnYell("Phase1End", function(self)
    local args = nil
    warn5:Cancel()
    warn4:Cancel()
    warn7:Cancel()
    timer17:Stop()
    timer16:Stop()
    timer20:Stop()
    timer22:Stop()
    timer19:Stop()
    timer21:Stop()
    timer15:Start()
end)

mod:OnYell("Phase2End", function(self)
    local args = nil
    warn5:Cancel()
    warn4:Cancel()
    warn7:Cancel()
    timer17:Stop()
    timer16:Stop()
    timer20:Stop()
    timer22:Stop()
    timer19:Stop()
    timer21:Stop()
    timer15:Start()
end)
end)
