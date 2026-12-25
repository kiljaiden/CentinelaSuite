-- Centinela 6: TOC5_Champions (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TrialoftheChampion/Champions.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC5_Champions", "TOC5", function()
local mod = C:NewMod("TOC5_Champions")
mod:SetInstance("TOC5", "justas")
mod:SetYells({
    enUS = { YellCombatEnd = "Well fought! Your next challenge comes from the Crusade's own ranks. You will be tested against their considerable prowess." },
    esES = { YellCombatEnd = "¡Bien luchado! Vuestro próximo reto llega de entre las filas de la propia Cruzada. Se os pondrá a prueba contra su considerable destreza." },
})
mod:SetKillYell("YellCombatEnd")

local warn1 = mod:NewAnnounce("spell", 67528)
local warn2 = mod:NewAnnounce("target", 66043)
local spec3 = mod:NewSpecial("move", 67594)
local spec4 = mod:NewSpecial("dispel", 66045)
local spec5 = mod:NewSpecial("dispel", 67534)

mod:On("SPELL_CAST_START", { 68318, 67528 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 66045 }, function(self, args)
    spec4:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 66043, 68311 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 67534 }, function(self, args)
    spec5:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 67594, 68316 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
end)
end)
