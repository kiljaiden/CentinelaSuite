-- Centinela 6: GNOMER_MekgineerThermaplugg (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Gnomeregan/MekgineerThermaplugg.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GNOMER_MekgineerThermaplugg", "GNOMER", function()
local mod = C:NewMod("GNOMER_MekgineerThermaplugg")
mod:SetInstance("GNOMER", "tramo2")
mod:SetYells({
    enUS = { YellBomb = "Explosions! MORE explosions! I got to have more explosions!" },
    esES = { YellBomb = "¡Explosiones! ¡MÁS explosiones! ¡Tengo que provocar más explosiones!" },
})

local warn1 = mod:NewAnnounce("spell", 11511)
local timer2 = mod:NewTimer("next", 30, 11511)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(30 - delay)
end

mod:OnYell("YellBomb", function(self)
    local args = nil
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
    if self:Throttle("timer2_Start", 3) then timer2:Start() end
end)
end)
