-- Centinela 6: MECH_Ironhand (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Mechanar/Ironhand.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MECH_Ironhand", "MECH", function()
local mod = C:NewMod("MECH_Ironhand")
mod:SetInstance("MECH", "vigias")
mod:SetYells({
    enUS = { JackHammer = "raises his hammer menacingly..." },
    esES = { JackHammer = "alza su martillo amenazadoramente..." },
})

local warn1 = mod:NewAnnounce("target", 35322)
local warn2 = mod:NewAnnounce("spell", 39194)
local spec3 = mod:NewSpecial("run", 39194)
local spec4 = mod:NewSpecial("dispel", 35322)
local timer5 = mod:NewTimer("active", 15, 35322)
local timer6 = mod:NewTimer("active", 8, 39194)

mod:On("SPELL_AURA_APPLIED", { 39193, 35322 }, function(self, args)
    timer5:Start()
    spec4:Show(args and args.destName)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 39193, 35322 }, function(self, args)
    timer5:Stop()
end)

mod:On("SPELL_CAST_SUCCESS", { 39194, 35327 }, function(self, args)
    timer6:Start()
end)

mod:OnEmote("JackHammer", function(self)
    local args = nil
    spec3:Show()
    warn2:Show()
end)
end)
