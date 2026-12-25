-- Centinela 6: ICC_Gunship (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Gunship", "ICC", function()
local mod = C:NewMod("ICC_Gunship")
mod:SetInstance("ICC", "inferior")

-- La victoria se detecta por grito (cliente en ingles) o, si no hay texto para tu idioma,
-- porque el grupo sale de combate con la mayoria viva (kill = "event" en la base de datos).
mod:SetYells({
    enUS = {
        killA = "Don't say I didn't warn ya, scoundrels! Onward, brothers and sisters!",
        killH = "The Alliance falter. Onward to the Lich King!",
    },
    esES = {
        -- Activa /cen yells en tu cliente, mata al jefe y copia aqui el texto exacto capturado.
    },
})
mod:SetKillYell("killA", "killH")

local BELOW_ZERO  = 69705
local BATTLE_FURY = { 69638, 72306, 72307, 72308 }

local warnBelowZero  = mod:NewAnnounce("spell", BELOW_ZERO)
local specBelowZero  = mod:NewSpecial("spell", BELOW_ZERO, { default = false })
local warnFury       = mod:NewAnnounce("stack", 69638, { default = false })
local timerBelowZero = mod:NewTimer("active", 10, BELOW_ZERO)

mod:On("SPELL_CAST_START", BELOW_ZERO, function(self)
    warnBelowZero:Show()
    specBelowZero:Show()
    timerBelowZero:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", BATTLE_FURY, function(self, args)
    if args.amount and args.amount % 5 == 0 then warnFury:Show(args.destName, args.amount) end
end)

-- (2.3) DBM: Filotormenta y Golpe hiriente de los enemigos que abordan
local warnBladestorm = mod:NewAnnounce("spell", 69652)
local warnWounding   = mod:NewAnnounce("target", 69651)
local specBladestorm = mod:NewSpecial("run", 69652, { default = false })
mod:On("SPELL_AURA_APPLIED", 69652, function(self) warnBladestorm:Show(); specBladestorm:Show() end)
mod:On("SPELL_AURA_APPLIED", 69651, function(self, args) warnWounding:Show(args.destName) end)
end)
