-- Centinela 6: KARA_Curator (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Curator.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Curator", "KARA", function()
local mod = C:NewMod("KARA_Curator")
mod:SetInstance("KARA", "biblioteca")
mod:SetBerserk(720)
mod:SetLocale({
    enUS = { warnAdd = "Add spawned" },
    esES = { warnAdd = "Centellas astrales" },
})

local warn1 = mod:NewAnnounce("custom", 568, { key = "custom_warnAdd", text = function(m) return m.L.warnAdd end })
local warn2 = mod:NewAnnounce("spell", 30254)
local warn3 = mod:NewAnnounce("spell", 30403)
local timer4 = mod:NewTimer("active", 20, 30254)

mod:On("SPELL_AURA_APPLIED", { 30254 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 30403 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 30235 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
end)
end)
