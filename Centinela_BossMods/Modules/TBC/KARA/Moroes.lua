-- Centinela 6: KARA_Moroes (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Moroes.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Moroes", "KARA", function()
local mod = C:NewMod("KARA_Moroes")
mod:SetInstance("KARA", "establos")

local warn1 = mod:NewAnnounce("spell", 29448)
local warn2 = mod:NewAnnounce("target", 37066, { default = C.RoleFilter("healer") })
local warn3 = mod:NewAnnounce("target", 29425)
local warn4 = mod:NewAnnounce("target", 34694)
local warn5 = mod:NewAnnounce("target", 29572, { default = C.RoleFilter("tank", "healer") })
local warn6 = mod:NewAnnounce("spell", 37023)
local warn7 = mod:NewAnnounce("cast", 29405)
local warn8 = mod:NewAnnounce("cast", 35096)
local warn9 = mod:NewAnnounce("cast", 29562)
local spec10 = mod:NewSpecial("interrupt", 35096)
local spec11 = mod:NewSpecial("interrupt", 29562)
local timer12 = mod:NewTimer("cd", 35.1, 29448)
local timer13 = mod:NewTimer("cd", 22.6, 29448, { key = "timer_cd_29448_2", default = C.RoleFilter("tank") })
local timer14 = mod:NewTimer("target", 6, 29425, { default = false })
local timer15 = mod:NewTimer("target", 10, 34694, { default = false })
local timer16 = mod:NewTimer("target", 5, 29572, { default = C.RoleFilter("tank", "healer") })

function mod:OnCombatStart(delay)
    local args = nil
    timer12:Start(35.1 - delay)
    timer13:Start(22.6 - delay)
end

mod:On("SPELL_CAST_START", { 29405 }, function(self, args)
    warn7:Show()
end)

mod:On("SPELL_CAST_START", { 35096 }, function(self, args)
    spec10:Show(args and args.sourceName)
    warn8:Show()
end)

mod:On("SPELL_CAST_START", { 29562 }, function(self, args)
    spec11:Show(args and args.sourceName)
    warn9:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 29448 }, function(self, args)
    warn1:Show()
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 29425 }, function(self, args)
    warn3:Show((args and args.destName))
    timer14:Start()
    timer13:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 34694 }, function(self, args)
    warn4:Show((args and args.destName))
    timer15:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 29572 }, function(self, args)
    warn5:Show((args and args.destName))
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 37023 }, function(self, args)
    warn6:Show()
    timer12:Stop()
end)

mod:On("SPELL_AURA_APPLIED", { 37066 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 34694 }, function(self, args)
    timer15:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 29425 }, function(self, args)
    timer14:Stop(args and args.destName)
end)
end)
