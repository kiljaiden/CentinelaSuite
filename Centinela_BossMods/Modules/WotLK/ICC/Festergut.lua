-- Centinela 6: ICC_Festergut (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Festergut", "ICC", function()
local mod = C:NewMod("ICC_Festergut")
mod:SetInstance("ICC", "plaga")

mod:SetBerserk(300)

local INHALE      = 69165
local PUNGENT     = { 69195, 71219, 73031, 73032 }
local GAS_SPORE   = 69279
local VILE_GAS    = { 69240, 71218, 73019, 73020 }
local GASTRIC     = { 72219, 72551, 72552, 72553 }
local _INOCULATED  = { 69291, 72101, 72102, 72103 }

local warnInhale    = mod:NewAnnounce("count", INHALE)
local warnPungent   = mod:NewAnnounce("cast", 69195)
local warnSpore     = mod:NewAnnounce("target", GAS_SPORE)
local warnVileGas   = mod:NewAnnounce("target", 69240)
local warnGastric   = mod:NewAnnounce("stack", 72219)
local specPungent   = mod:NewSpecial("run", 69195)
local specSpore     = mod:NewSpecial("you", GAS_SPORE)
local specVileGas   = mod:NewSpecial("you", 69240)
local specGastric   = mod:NewSpecial("stack", 72219)
local timerInhale   = mod:NewTimer("next", 34, INHALE)
local timerPungent  = mod:NewTimer("next", 34, 69195)
local timerSpore    = mod:NewTimer("cd", 40, GAS_SPORE)
local timerSporeExp = mod:NewTimer("active", 12, GAS_SPORE, { key = "timer_spore_explode" })
local timerVileGas  = mod:NewTimer("cd", 40, 69240)
local timerGastric  = mod:NewTimer("target", 100, 72219, { default = false })
local saySpore      = mod:NewSay(GAS_SPORE)

function mod:OnCombatStart(delay)
    self:Count("inhale", true)
    timerInhale:Start(26 - delay)
    timerSpore:Start(20 - delay)
    timerVileGas:Start(40 - delay)
end

mod:On("SPELL_CAST_START", INHALE, function(self)
    local n = self:Count("inhale")
    warnInhale:Show(n)
    if n >= 3 then
        timerPungent:Start()
    else
        timerInhale:Start()
    end
end)

mod:On("SPELL_CAST_START", PUNGENT, function(self)
    self:Count("inhale", true)
    warnPungent:Show()
    specPungent:Show()
    timerInhale:Start()
end)

mod:On("SPELL_AURA_APPLIED", GAS_SPORE, function(self, args)
    warnSpore:CombinedShow(0.4, args.destName)
    if args:IsPlayer() then specSpore:Show(); saySpore:Say() end
    if self:Throttle("spore", 5) then
        timerSpore:Start()
        timerSporeExp:Start()
    end
end)

mod:On("SPELL_AURA_APPLIED", VILE_GAS, function(self, args)
    warnVileGas:CombinedShow(0.6, args.destName)
    if args:IsPlayer() then specVileGas:Show() end
    if self:Throttle("vile", 5) then timerVileGas:Start() end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, GASTRIC, function(self, args)
    local amount = args.amount or 1
    timerGastric:Start(nil, args.destName)
    if amount >= 6 then warnGastric:Show(args.destName, amount) end
    if args:IsPlayer() and amount >= 9 then specGastric:Show(amount) end
end)

-- Registro de fallos
mod:AddFail("goo", 72295)

-- (2.3) DBM: aviso al tanque con 3 cargas de Plaga inhalada (la siguiente es Plaga acre)
local INHALED = { 69166, 71912 }
local specInhaled = mod:NewSpecial("stack", 69166, { voice = "defensive" })
mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, INHALED, function(self, args)
    if (args.amount or 1) >= 3 and C.IsTank("player") then specInhaled:Show(args.amount or 3) end
end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(69195, { default = false, kind = "cast", key = "blight", ids = { 69195, 71219, 73031, 73032 }, dur = 3, color = { 1, 0.75, 0.2 } })
mod:Circle(72219, { default = true, kind = "aura", key = "bloat", ids = { 72219, 72551, 72552, 72553 }, color = { 1, 0.35, 0.3 } })
mod:Circle(69279, { default = true, kind = "aura", key = "spore", ids = { 69279 }, color = { 0.4, 0.75, 1 } })
end)
