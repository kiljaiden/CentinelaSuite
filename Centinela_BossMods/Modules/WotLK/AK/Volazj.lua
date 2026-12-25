-- Centinela 6: AK_Volazj (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- Ahn'kahet: Heraldo Volazj (Choque de las Sombras sobre un jugador, Locura)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AK_Volazj", "AK", function()
local mod = C:NewMod("AK_Volazj")
mod:SetInstance("AK", "olvidados")

local SHADOW_CRASH = 60848
local INSANITY = 57496

local warnCrash   = mod:NewAnnounce("target", 62660)
local specCrash   = mod:NewSpecial("move", 62660)
local sayCrash    = mod:NewSay(62660)
local warnInsanity = mod:NewAnnounce("cast", INSANITY)
local timerInsanity = mod:NewTimer("cast", 5, INSANITY)

-- El objetivo de Choque de las Sombras es el objetivo del jefe al empezar a lanzarlo
mod:On("SPELL_CAST_START", SHADOW_CRASH, function(self)
    self:Schedule(0.2, function()
        local target = self:GetBossTarget(29311)
        if not target then return end
        if target == UnitName("player") then
            specCrash:Show()
            sayCrash:Say()
        else
            warnCrash:Show(target)
        end
    end)
end)

mod:On({ "SPELL_CAST_START", "SPELL_CAST_SUCCESS" }, INSANITY, function(self)
    if not self:Throttle("insanity", 5) then return end
    warnInsanity:Show()
    timerInsanity:Start()
end)
end)
