-- Centinela 6: HOR_Falric (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- HoR: Falric
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOR_Falric", "HOR", function()
local mod = C:NewMod("HOR_Falric")
mod:SetInstance("HOR", "oleadas")
local DESPAIR = { 72426 }
local HORROR  = { 72435, 72452 }
local QUIVER  = { 72422, 72453 }

local warnDespair = mod:NewAnnounce("target", 72426)
local warnHorror  = mod:NewAnnounce("cast", 72435)
local warnQuiver  = mod:NewAnnounce("target", 72422, { default = false })
local specDespair = mod:NewSpecial("dispel", 72426, { default = false })

mod:On("SPELL_AURA_APPLIED", DESPAIR, function(self, args)
    warnDespair:Show(args.destName)
    specDespair:Show(args.destName)
end)
mod:On("SPELL_CAST_START", HORROR, function(self) warnHorror:Show() end)
mod:On("SPELL_AURA_APPLIED", QUIVER, function(self, args) warnQuiver:Show(args.destName) end)
end)
