-- Centinela 6: SV_Steamrigger (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Steamvault/Steamrigger.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SV_Steamrigger", "SV", function()
local mod = C:NewMod("SV_Steamrigger")
mod:SetInstance("SV", "recorrido")
mod:SetBerserk(300)
mod:SetYells({
    enUS = { Mechs = "Tune 'em up good boys!" },
    esES = { Mechs = "¡Dadles bien, chicos!" },
})
mod:SetLocale({
    enUS = { warnSummon = "Steamrigger Mechanics - Switch Targets" },
    esES = { warnSummon = "Mecánicos de Vaporino: ¡cambia de objetivo!",   },
})

local warn1 = mod:NewAnnounce("target", 35107)
local spec2 = mod:NewSpecial("custom", nil, { key = "custom_warnSummon", text = function(m) return m.L.warnSummon end, default = C.RoleFilter("tank", "dps") })
local timer3 = mod:NewTimer("target", 6, 35107)

mod:On("SPELL_AURA_APPLIED", { 35107 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 35107 }, function(self, args)
    timer3:Stop(args and args.destName)
end)

mod:OnYell("Mechs", function(self)
    local args = nil
    spec2:Show()
end)
end)
