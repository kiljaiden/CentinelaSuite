-- Centinela 6: ARC_Skyriss (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Arcatraz/Skyriss.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ARC_Skyriss", "ARC", function()
local mod = C:NewMod("ARC_Skyriss")
mod:SetInstance("ARC", "tramo2")
mod:SetYells({
    enUS = { Split = "We span the universe, as countless as the stars!" },
    esES = { Split = "¡Abarcamos el universo, somos tantos como las estrellas!" },
})
mod:SetLocale({
    enUS = { warnSplit = "Harbinger's Illusion" },
    esES = { warnSplit = "Ilusión del Presagista",   },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_warnSplit", text = function(m) return m.L.warnSplit end })
local warn2 = mod:NewAnnounce("target", 39019)
local warn3 = mod:NewAnnounce("target", 39017)
local timer4 = mod:NewTimer("target", 6, 39019)
local timer5 = mod:NewTimer("target", 6, 39017, { default = false })

mod:On("SPELL_AURA_APPLIED", { 39019, 37162 }, function(self, args)
    warn2:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 36924, 36929, 39017, 39021 }, function(self, args)
    warn3:Show((args and args.destName))
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 39019, 37162 }, function(self, args)
    timer4:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 36924, 36929, 39017, 39021 }, function(self, args)
    timer5:Stop(args and args.destName)
end)

mod:OnYell("Split", function(self)
    local args = nil
    warn1:Show()
end)
end)
