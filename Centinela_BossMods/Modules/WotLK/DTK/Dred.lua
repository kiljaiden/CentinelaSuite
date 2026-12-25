-- Centinela 6: DTK_Dred (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/DrakTharon/Dred.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DTK_Dred", "DTK", function()
local mod = C:NewMod("DTK_Dred")
mod:SetInstance("DTK", "altar")

local warn1 = mod:NewAnnounce("spell", 48873)
local warn2 = mod:NewAnnounce("target", 48920, { default = C.RoleFilter("healer") })
local warn3 = mod:NewAnnounce("spell", 22686)
local timer4 = mod:NewTimer("cd", 15, 22686)
local timer5 = mod:NewTimer("target", 10, 48873)
local timer6 = mod:NewTimer("cd", 18, 48873, { default = C.RoleFilter("tank", "healer") })

mod:On("SPELL_CAST_SUCCESS", { 22686 }, function(self, args)
    warn3:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 48920 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 48873 }, function(self, args)
    warn1:Show()
    timer5:Start(nil, args and args.destName)
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 48878 }, function(self, args)
    warn1:Show()
    timer5:Start(nil, args and args.destName)
    timer6:Start()
end)
end)
