-- Centinela 6: UP_Skadi (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardePinnacle/SkadiTheRuthless.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UP_Skadi", "UP", function()
local mod = C:NewMod("UP_Skadi")
mod:SetInstance("UP", "ymiron")
mod:SetYells({
    enUS = { Phase2 = "You motherless knaves! Your corpses will make fine morsels for my new drake!" },
    esES = { Phase2 = "¡Bastardos malnacidos! ¡Vuestros cadáveres serán un buen bocado para mis nuevos dracos!" },
})
mod:SetPullYell("Phase2")

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local warn2 = mod:NewAnnounce("target", 50258, { default = C.RoleFilter("healer") })
local spec3 = mod:NewSpecial("run", 59322)
local timer4 = mod:NewTimer("target", 12, 50258, { default = C.RoleFilter("healer") })
local timer5 = mod:NewTimer("cd", 10, 59331, { default = C.RoleFilter("healer") })
local timer6 = mod:NewTimer("cd", 20, 59322)

mod:On("SPELL_CAST_START", { 50255, 59331 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 50258, 59334 }, function(self, args)
    warn2:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 50228, 59322 }, function(self, args)
    timer6:Start()
    spec3:Show()
end)

mod:On("SPELL_AURA_REMOVED", { 50258, 59334 }, function(self, args)
    timer4:Stop(args and args.destName)
end)

mod:OnYell("Phase2", function(self)
    local args = nil
    warn1:Show("2")
end)
end)
