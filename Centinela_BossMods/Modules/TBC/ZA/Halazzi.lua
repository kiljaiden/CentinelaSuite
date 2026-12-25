-- Centinela 6: ZA_Halazzi (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Halazzi.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Halazzi", "ZA", function()
local mod = C:NewMod("ZA_Halazzi")
mod:SetInstance("ZA", "avatares")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellSpirit = "I fight wit' untamed spirit....", YellNormal = "Spirit, come back to me!" },
    esES = { YellSpirit = "Lucho con libertad de espíritu...", YellNormal = "¡Espíritu, vuelve a mí!" },
})
mod:SetLocale({
    enUS = { WarnSpirit = "Spirit Phase", WarnNormal = "Normal Phase" },
    esES = { WarnSpirit = "Sale espíritu", WarnNormal = "Desaparece espíritu" },
})

local warn1 = mod:NewAnnounce("target", 43303)
local warn2 = mod:NewAnnounce("spell", 43139)
local warn3 = mod:NewAnnounce("spell", 43290)
local warn4 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnSpirit", text = function(m) return m.L.WarnSpirit end })
local warn5 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnNormal", text = function(m) return m.L.WarnNormal end })
local spec6 = mod:NewSpecial("spell", 43302, { default = C.RoleFilter("dps") })
local spec7 = mod:NewSpecial("dispel", 43139)
local timer8 = mod:NewTimer("target", 12, 43303)

mod:On("SPELL_AURA_APPLIED", { 43303 }, function(self, args)
    warn1:Show((args and args.destName))
    timer8:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 43139 }, function(self, args)
    spec7:Show(args and args.destName)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 43290 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_AURA_REMOVED", { 43303 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_SUMMON", { 43302 }, function(self, args)
    spec6:Show()
end)

mod:OnYell("YellSpirit", function(self)
    local args = nil
    warn4:Show()
end)

mod:OnYell("YellNormal", function(self)
    local args = nil
    warn5:Show()
end)
end)
