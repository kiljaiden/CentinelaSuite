-- Centinela 6: ZA_Malacrass (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Malacrass.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Malacrass", "ZA", function()
local mod = C:NewMod("ZA_Malacrass")
mod:SetInstance("ZA", "trono")
mod:SetYells({
    enUS = { YellPull = "Da shadow gonna fall on you...." },
    esES = { YellPull = "Las sombras caerán sobre vosotros..." },
})
mod:SetPullYell("YellPull")

local warn1 = mod:NewAnnounce("target", 43501)
local warn2 = mod:NewAnnounce("soon", 43383)
local warn3 = mod:NewAnnounce("cast", 43548)
local warn4 = mod:NewAnnounce("cast", 43451)
local warn5 = mod:NewAnnounce("cast", 43431)
local warn6 = mod:NewAnnounce("target", 43421)
local warn7 = mod:NewAnnounce("spell", 43429)
local spec8 = mod:NewSpecial("spell", 43383)
local spec9 = mod:NewSpecial("interrupt", 43548)
local spec10 = mod:NewSpecial("interrupt", 43451)
local spec11 = mod:NewSpecial("interrupt", 43431)
local spec12 = mod:NewSpecial("dispel", 43421)
local spec13 = mod:NewSpecial("switch", 43436, { default = C.RoleFilter("dps") })
local timer14 = mod:NewTimer("target", 30, 43501)
local timer15 = mod:NewTimer("cd", 41, 43383)
local timer16 = mod:NewTimer("cast", 10, 43383)
local timer17 = mod:NewTimer("cast", 20, 43429)

function mod:OnCombatStart(delay)
    local args = nil
    timer15:Start(30)
    warn2:Schedule(25)
end

mod:On("SPELL_CAST_START", { 43548 }, function(self, args)
    spec9:Show(args and args.sourceName)
    warn3:Show()
end)

mod:On("SPELL_CAST_START", { 43451 }, function(self, args)
    spec10:Show(args and args.sourceName)
    warn4:Show()
end)

mod:On("SPELL_CAST_START", { 43431 }, function(self, args)
    spec11:Show(args and args.sourceName)
    warn5:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 43383 }, function(self, args)
    spec8:Show()
    warn2:Schedule(35)
    timer16:Start()
    timer15:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 43429 }, function(self, args)
    warn7:Show()
    timer17:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 43501 }, function(self, args)
    warn1:Show((args and args.destName))
    timer14:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 43421 }, function(self, args)
    spec12:Show(args and args.destName)
    warn6:Show((args and args.destName))
end)

mod:On("SPELL_SUMMON", { 43436 }, function(self, args)
    spec13:Show()
end)
end)
