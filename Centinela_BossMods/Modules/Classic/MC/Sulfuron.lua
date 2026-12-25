-- Centinela 6: MC_Sulfuron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Sulfuron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Sulfuron", "MC", function()
local mod = C:NewMod("MC_Sulfuron")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("target", 19779, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("target", 19780, { default = false })
local warn3 = mod:NewAnnounce("target", 19776, { default = false })
local warn4 = mod:NewAnnounce("target", 20294, { default = false })
local spec5 = mod:NewSpecial("interrupt", 19775)
local timer6 = mod:NewTimer("target", 10, 19779, { default = C.RoleFilter("tank", "healer") })
local timer7 = mod:NewTimer("cast", 2, 19775)

mod:On("SPELL_AURA_APPLIED", { 19779 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 19780 }, function(self, args)
    warn2:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 19776 }, function(self, args)
    warn3:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 20294 }, function(self, args)
    warn4:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 19779 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_START", { 19775 }, function(self, args)
    if args:IsSrcTypeHostile() then timer7:Start() end
    if args:IsSrcTypeHostile() then spec5:Show(args and args.sourceName) end
end)
end)
