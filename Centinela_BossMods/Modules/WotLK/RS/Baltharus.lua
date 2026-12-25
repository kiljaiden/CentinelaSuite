-- Centinela 6: RS_Baltharus (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RS_Baltharus", "RS", function()
local UnitDebuff = C.API.UnitDebuff
-- Baltharus the Warborn
local mod = C:NewMod("RS_Baltharus")
mod:SetInstance("RS", "tenientes")
mod:SetLocale({
    enUS = { CLONE = "Clone" },
    esES = { CLONE = "Clon" },
})

local BLADE_TEMPEST = 75125
local BRAND         = 74502
local REPELLING     = 74509

local warnTempest  = mod:NewAnnounce("cast", BLADE_TEMPEST)
local warnBrand    = mod:NewAnnounce("target", BRAND)
local warnWave     = mod:NewAnnounce("cast", REPELLING)
local warnCloneSoon = mod:NewAnnounce("soon", nil, { key = "warn_clone_soon", text = function(m) return m.L.CLONE end })
local specTempest  = mod:NewSpecial("run", BLADE_TEMPEST)
local specBrand    = mod:NewSpecial("you", BRAND)
local timerTempest = mod:NewTimer("cd", 24, BLADE_TEMPEST)
local timerBrand   = mod:NewTimer("cd", 15, BRAND, { default = false })

function mod:OnCombatStart(delay)
    timerTempest:Start(15 - delay)
end
-- 10 jugadores: un clon al 50%. 25 jugadores: clones al 66% y 33%.
mod:OnHealth(39751, 70, function(self) if self:Is25() then warnCloneSoon:Show() end end)
mod:OnHealth(39751, 54, function(self) if not self:Is25() then warnCloneSoon:Show() end end)
mod:OnHealth(39751, 37, function(self) if self:Is25() then warnCloneSoon:Show() end end)

-- en UltimoWoW llega como lanzamiento terminado
mod:On({ "SPELL_CAST_START", "SPELL_CAST_SUCCESS" }, BLADE_TEMPEST, function(self)
    if not self:Throttle("tempest", 5) then return end
    warnTempest:Show()
    specTempest:Show()
    timerTempest:Start()
end)

mod:On("SPELL_AURA_APPLIED", BRAND, function(self, args)
    warnBrand:CombinedShow(0.4, args.destName)
    if args:IsPlayer() then specBrand:Show() end
    if self:Throttle("brand", 5) then timerBrand:Start() end
end)

mod:On("SPELL_CAST_START", REPELLING, function(self) warnWave:Show() end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(75125, { default = false, kind = "cast", key = "tempest", ids = { 75125 }, dur = 4, color = { 1, 0.75, 0.2 } })
mod:Circle(74509, { default = false, kind = "cast", key = "wave", ids = { 74509 }, dur = 1, color = { 1, 0.75, 0.2 } })
end)
