-- Centinela 6: GRUUL_Maulgar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Gruul/Maulgar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GRUUL_Maulgar", "GRUUL", function()
local mod = C:NewMod("GRUUL_Maulgar")
mod:SetInstance("GRUUL", "guarida")

local warn1 = mod:NewAnnounce("spell", 33238)
local warn2 = mod:NewAnnounce("spell", 33131)
local warn3 = mod:NewAnnounce("target", 33054)
local warn4 = mod:NewAnnounce("target", 33147, { default = false })
local warn5 = mod:NewAnnounce("cast", 33152)
local warn6 = mod:NewAnnounce("cast", 33144)
local spec7 = mod:NewSpecial("run", 33238)
local spec8 = mod:NewSpecial("interrupt", 33152)
local spec9 = mod:NewSpecial("interrupt", 33144)
local timer10 = mod:NewTimer("cd", 55, 33238)
local timer11 = mod:NewTimer("active", 15, 33238)
local timer12 = mod:NewTimer("cd", 48.5, 33131)
local timer13 = mod:NewTimer("cast", 4, 33152)
local timer14 = mod:NewTimer("cast", 2, 33144)

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(58 - delay)
end

mod:On("SPELL_CAST_START", { 33152 }, function(self, args)
    spec8:Show(args and args.sourceName)
    timer13:Start()
    warn5:Show()
end)

mod:On("SPELL_CAST_START", { 33144 }, function(self, args)
    spec9:Show(args and args.sourceName)
    timer14:Start()
    warn6:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 33238 }, function(self, args)
    spec7:Show()
    warn1:Show()
    timer11:Start()
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 33054 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 33147 }, function(self, args)
    warn4:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 33131 }, function(self, args)
    warn2:Show()
    timer12:Start()
end)
end)
