-- Centinela 6: BT_IllidariCouncil (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/IllidariCouncil.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_IllidariCouncil", "BT", function()
local mod = C:NewMod("BT_IllidariCouncil")
mod:SetInstance("BT", "cima")
mod:SetBerserk(900)

local warn1 = mod:NewAnnounce("target", 41485, { default = C.RoleFilter("healer") })
local warn2 = mod:NewAnnounce("target", 41476)
local warn3 = mod:NewAnnounce("ended", 41476)
local warn4 = mod:NewAnnounce("spell", 41452)
local warn5 = mod:NewAnnounce("spell", 41453)
local spec6 = mod:NewSpecial("stop", 41475, { default = C.RoleFilter("dps") })
local spec7 = mod:NewSpecial("move", 41481)
local spec8 = mod:NewSpecial("move", 41482)
local spec9 = mod:NewSpecial("move", 41541)
local spec10 = mod:NewSpecial("interrupt", 41455)
local timer11 = mod:NewTimer("active", 31, 41476)
local timer12 = mod:NewTimer("active", 20, 41475)
local timer13 = mod:NewTimer("target", 15, 41450)
local timer14 = mod:NewTimer("target", 15, 41451)
local timer15 = mod:NewTimer("active", 30, 41452)
local timer16 = mod:NewTimer("active", 30, 41453)
local timer17 = mod:NewTimer("cd", 14, 41455)

mod:On("SPELL_AURA_APPLIED", { 41485 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 41481 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec7_Show", 3) then spec7:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 41482 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec8_Show", 3) then spec8:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 41541 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec9_Show", 3) then spec9:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 41476 }, function(self, args)
    warn2:Show((args and args.destName))
    timer11:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41475 }, function(self, args)
    spec6:Show()
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41452 }, function(self, args)
    warn4:Show()
    timer15:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41453 }, function(self, args)
    warn5:Show()
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41450 }, function(self, args)
    timer13:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 41451 }, function(self, args)
    timer14:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 41479 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_START", { 41455 }, function(self, args)
    spec10:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 41455 }, function(self, args)
    timer17:Start(13.3)
end)
end)
