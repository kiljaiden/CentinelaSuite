-- Centinela 6: BT_Shahraz (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/Shahraz.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_Shahraz", "BT", function()
local mod = C:NewMod("BT_Shahraz")
mod:SetInstance("BT", "pesar")
mod:SetYells({
    enUS = { name = "Mother Shahraz" },
    esES = { name = "Madre Shahraz" },
})

local warn1 = mod:NewAnnounce("target", 41001)
local warn2 = mod:NewAnnounce("spell", 40823)
local warn3 = mod:NewAnnounce("spell", 21340)
local spec4 = mod:NewSpecial("run", 41001)
local timer5 = mod:NewTimer("cd", 20.7, 41001)
local timer6 = mod:NewTimer("cd", 15.8, 40823)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(15.8 - delay)
    timer5:Start(24.4 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 41001 }, function(self, args)
    warn1:CombinedShow(1, args and args.destName)
    if args:IsPlayer() then spec4:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 40823 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 40869 }, function(self, args)
    if self:Throttle("timer5_Start", 3) then timer5:Start() end
end)

mod:OnEmote("name", function(self)
    local args = nil
    warn3:Show()
end)
end)
