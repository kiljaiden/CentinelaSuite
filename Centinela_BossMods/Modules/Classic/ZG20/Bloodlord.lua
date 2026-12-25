-- Centinela 6: ZG20_Bloodlord (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Bloodlord.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Bloodlord", "ZG20", function()
local mod = C:NewMod("ZG20_Bloodlord")
mod:SetInstance("ZG20", "altares")
mod:SetYells({
    enUS = { GazeYell = "I'm watching you" },
    esES = { GazeYell = "Te estoy vigilando" },
})

local warn1 = mod:NewAnnounce("spell", 24318, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("target", 24314)
local warn3 = mod:NewAnnounce("target", 16856, { default = C.RoleFilter("tank", "healer") })
local spec4 = mod:NewSpecial("stop", 24314)
local timer5 = mod:NewTimer("target", 6, 24314)
local timer6 = mod:NewTimer("target", 5, 16856, { default = C.RoleFilter("tank", "healer") })

mod:On("SPELL_AURA_APPLIED", { 24314 }, function(self, args)
    timer5:Start(nil, args and args.destName)
    if args:IsPlayer() and self:Throttle("spec4_Show", 3) then spec4:Show() end
    if not args:IsPlayer() and self:Throttle("warn2_Show", 3) then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 24318 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 16856 }, function(self, args)
    warn3:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:OnYell("GazeYell", function(self)
    local args = nil
    if self:Throttle("spec4_Show", 3) then spec4:Show() end
    if self:Throttle("warn2_Show", 3) then warn2:Show((args and args.destName)) end
end)
end)
