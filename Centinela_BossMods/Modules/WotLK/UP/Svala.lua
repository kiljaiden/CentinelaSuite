-- Centinela 6: UP_Svala (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardePinnacle/SvalaSorrowgrave.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UP_Svala", "UP", function()
local mod = C:NewMod("UP_Svala")
mod:SetInstance("UP", "svala")
mod:SetYells({
    enUS = { SvalaRoleplayStart = "My liege! I have done as you asked, and now beseech you for your blessing!" },
    esES = { SvalaRoleplayStart = "¡Mi señor! He hecho lo que pedisteis, ¡y ahora suplico vuestra bendición!" },
})
mod:SetLocale({
    enUS = { timerRoleplay = "Svala Sorrowgrave active" },
    esES = { timerRoleplay = "Comienza el encuentro" },
})

local warn1 = mod:NewAnnounce("target", 48267)
local timer2 = mod:NewTimer("active", 25, 48276)
local timer3 = mod:NewTimer("custom", 67, nil, { key = "custom_timerRoleplay", text = function(m) return m.L.timerRoleplay end, icon = "Interface\\Icons\\Spell_Holy_BorrowedTime" })

mod:On("SPELL_AURA_APPLIED", { 48267 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 48276 }, function(self, args)
    timer2:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 48276 }, function(self, args)
    timer2:Stop()
end)

mod:OnYell("SvalaRoleplayStart", function(self)
    local args = nil
    timer3:Start()
end)
end)
