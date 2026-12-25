-- Centinela 6: NAXX_Thaddius (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ConstructQuarter/Thaddius.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Thaddius", "NAXX", function()
local mod = C:NewMod("NAXX_Thaddius")
mod:SetInstance("NAXX", "ensamblaje")
mod:SetBerserk(365)
mod:SetYells({
    enUS = { Emote = "overloads!", Emote2 = "Tesla Coil overloads!" },
    esES = { Emote = "se sobrecarga!", Emote2 = "¡Espiral Tesla se sobrecarga!" },
})

local warn1 = mod:NewAnnounce("soon", 28338)
local timer2 = mod:NewTimer("next", 20.6, 28338)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(20.6 - delay)
    warn1:Schedule(17.6 - delay)
end

mod:OnEmote("Emote", function(self)
    local args = nil
    timer2:Stop()
    warn1:Cancel()
end)

mod:OnEmote("Emote2", function(self)
    local args = nil
    timer2:Stop()
    warn1:Cancel()
end)
end)
