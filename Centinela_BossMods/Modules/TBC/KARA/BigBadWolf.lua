-- Centinela 6: KARA_BigBadWolf (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/BigBadWolf.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_BigBadWolf", "KARA", function()
local mod = C:NewMod("KARA_BigBadWolf")
mod:SetInstance("KARA", "opera")
mod:SetYells({
    enUS = { DBM_BBW_YELL_1 = "The better to own you with!" },
    esES = { DBM_BBW_YELL_1 = "¡Para poseerte mejor!" },
})
mod:SetPullYell("DBM_BBW_YELL_1")

local warn1 = mod:NewAnnounce("spell", 30752)
local warn2 = mod:NewAnnounce("target", 30753)
local spec3 = mod:NewSpecial("run", 30753)
local timer4 = mod:NewTimer("target", 20, 30753)
local timer5 = mod:NewTimer("next", 30, 30753)
local timer6 = mod:NewTimer("next", 24, 30752)

mod:On("SPELL_AURA_APPLIED", { 30753 }, function(self, args)
    timer4:Start(nil, args and args.destName)
    timer5:Start()
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 30752 }, function(self, args)
    if self:Throttle("warn1_Show", 2.5) then warn1:Show() end
    if self:Throttle("timer6_Start", 2.5) then timer6:Start() end
end)
end)
