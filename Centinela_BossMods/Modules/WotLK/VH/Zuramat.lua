-- Centinela 6: VH_Zuramat (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/VioletHold/Zuramat.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VH_Zuramat", "VH", function()
local mod = C:NewMod("VH_Zuramat")
mod:SetInstance("VH", "celdas")

local warn1 = mod:NewAnnounce("target", 59743)
local warn2 = mod:NewAnnounce("target", 59745)
local spec3 = mod:NewSpecial("you", 54343)
local spec4 = mod:NewSpecial("dispel", 59745)
local timer5 = mod:NewTimer("target", 5, 59743)
local timer6 = mod:NewTimer("target", 15, 54343)

mod:On("SPELL_AURA_APPLIED", { 59743, 54361 }, function(self, args)
    warn1:Show((args and args.destName))
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 54343 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 59745, 54524 }, function(self, args)
    spec4:Show(args and args.destName)
    warn2:Show((args and args.destName))
end)
end)
