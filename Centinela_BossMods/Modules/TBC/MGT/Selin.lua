-- Centinela 6: MGT_Selin (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/MagistersTerrace/Selin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MGT_Selin", "MGT", function()
local mod = C:NewMod("MGT_Selin")
mod:SetInstance("MGT", "tramo1")
mod:SetLocale({
    enUS = { warningFelCrystal = "Fel Crystal - Switch Targets" },
    esES = { warningFelCrystal = "Cristal vil: ¡cambia de objetivo!",   },
})

local spec1 = mod:NewSpecial("custom", nil, { key = "custom_warningFelCrystal", text = function(m) return m.L.warningFelCrystal end, default = C.RoleFilter("tank", "dps") })

mod:On("SPELL_AURA_APPLIED", { 44320 }, function(self, args)
    spec1:Show()
end)
end)
