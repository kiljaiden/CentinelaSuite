-- Centinela 6: ULD_Vezax (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/GeneralVezax.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Vezax", "ULD", function()
local mod = C:NewMod("ULD_Vezax")
mod:SetInstance("ULD", "locura")
mod:SetBerserk(600)
mod:SetLocale({
    enUS = { hardmodeSpawn = "Saronite Animus spawn" },
    esES = { hardmodeSpawn = "Animus de saronita" },
})

local warn1 = mod:NewAnnounce("target", 62660)
local warn2 = mod:NewAnnounce("target", 63276)
local spec3 = mod:NewSpecial("spell", 62660)
local spec4 = mod:NewSpecial("near", 62660)
local say5 = mod:NewSay(62660)
local spec6 = mod:NewSpecial("spell", 62662)
local spec7 = mod:NewSpecial("run", 63276)
local say8 = mod:NewSay(63276)
local spec9 = mod:NewSpecial("near", 63276)
local spec10 = mod:NewSpecial("interrupt", 62661)
local timer11 = mod:NewTimer("cast", 2, 62661)
local timer12 = mod:NewTimer("active", 10, 62662, { default = C.RoleFilter("tank") })
local timer13 = mod:NewTimer("cd", 51.9, 62662, { default = C.RoleFilter("tank") })
local timer14 = mod:NewTimer("next", 30, 63322)
local timer15 = mod:NewTimer("cd", 8.1, 62660)
local timer16 = mod:NewTimer("target", 10, 63276, { default = false })
local timer17 = mod:NewTimer("cd", 35.9, 63276)
local spec18 = mod:NewSpecial("switch", 63145)
local timer19 = mod:NewTimer("custom", 193.2, nil, { key = "custom_hardmodeSpawn", text = function(m) return m.L.hardmodeSpawn end })

function mod:OnCombatStart(delay)
    local args = nil
    timer15:Start(8.0 - delay)
    timer17:Start(35.1 - delay)
    timer14:Start(30.0 - delay)
    timer19:Start(193.2 - delay)
    timer13:Start(60.0 - delay)
end

mod:On("SPELL_CAST_START", { 62661 }, function(self, args)
    spec10:Show(args and args.sourceName)
    timer11:Start()
end)

mod:On("SPELL_CAST_START", { 62662 }, function(self, args)
    spec6:Show()
    timer13:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62660 }, function(self, args)
    timer15:Start()
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then say5:Say() end
    spec4:Show()
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 63276 }, function(self, args)
    timer16:Start(nil, args and args.destName)
    timer17:Start()
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
    spec9:Show()
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 63364 }, function(self, args)
    spec18:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 62662 }, function(self, args)
    timer12:Start()
    timer16:Start(nil, args and args.destName)
    timer17:Start()
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
    spec9:Show()
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 62662 }, function(self, args)
    timer12:Stop()
end)

mod:On("SPELL_INTERRUPT", { 62661 }, function(self, args)
    timer11:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 62660 }, function(self, args)
    timer15:Start()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 63364 }, function(self, args)
    timer14:Stop()
    spec18:Show()
end)
end)
