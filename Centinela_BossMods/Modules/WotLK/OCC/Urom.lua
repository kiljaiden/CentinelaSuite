-- Centinela 6: OCC_Urom (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheOculus/MageLordUrom.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OCC_Urom", "OCC", function()
local mod = C:NewMod("OCC_Urom")
mod:SetInstance("OCC", "anillos")
mod:SetYells({
    enUS = { CombatStart = "Poor blind fools!" },
    esES = { CombatStart = "¡Pobres necios ciegos!" },
})
mod:SetPullYell("CombatStart")

local warn1 = mod:NewAnnounce("target", 51121)
local spec2 = mod:NewSpecial("move", 51110)
local spec3 = mod:NewSpecial("you", 51121)
local timer4 = mod:NewTimer("target", 6, 51121)
local timer5 = mod:NewTimer("cast", 8, 51110)

mod:On("SPELL_CAST_START", { 51110, 59377 }, function(self, args)
    spec2:Show()
    timer5:Start()
    if args:IsPlayer() then spec3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 51121, 59376 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)
end)
