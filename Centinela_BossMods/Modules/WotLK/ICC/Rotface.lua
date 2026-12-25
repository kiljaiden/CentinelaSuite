-- Centinela 6: ICC_Rotface (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Rotface", "ICC", function()
local mod = C:NewMod("ICC_Rotface")
mod:SetInstance("ICC", "plaga")
local d_rotface = C.PanelSettings(mod, { showInfection = true, warnAt = 4, width = 200, maxLines = 10, point = { "RIGHT", "RIGHT", -260, 60 } },
    { showInfection = function() return C.L.ROT_OPT_showInfection end })

local SLIME_SPRAY = 69508
local INFECTION   = { 69674, 71224, 73022, 73023 }
local OOZE_EXPL   = 69839
local VILE_GAS    = { 72272, 72273 }
local STICKY_OOZE = { 69774, 69776 } -- charco en el suelo

local warnSpray      = mod:NewAnnounce("spell", SLIME_SPRAY)
local warnInfection  = mod:NewAnnounce("target", 69674)
local warnExplosion  = mod:NewAnnounce("cast", OOZE_EXPL)
local warnVileGas    = mod:NewAnnounce("target", 72272)
local specSpray      = mod:NewSpecial("move", SLIME_SPRAY)
local specInfection  = mod:NewSpecial("you", 69674)
local specExplosion  = mod:NewSpecial("run", OOZE_EXPL)
local specSticky     = mod:NewSpecial("move", 69774)
local timerSpray     = mod:NewTimer("next", 20, SLIME_SPRAY)
local timerInfection = mod:NewTimer("next", 14, 69674)
local timerExplosion = mod:NewTimer("cast", 4, OOZE_EXPL)
local timerInfTarget = mod:NewTimer("target", 12, 69674)
local sayInfection   = mod:NewSay(69674)

local INFECTION_STEPS = { 14, 19, 20, 20, 20, 12, 12, 16 }

function mod:OnCombatStart(delay)
    timerSpray:Start(19.5 - delay)
    timerInfection:Start(13.5 - delay)
end

mod:On("SPELL_CAST_START", SLIME_SPRAY, function(self)
    warnSpray:Show()
    specSpray:Show()
    timerSpray:Start()
end)

mod:On("SPELL_AURA_APPLIED", INFECTION, function(self, args)
    warnInfection:Show(args.destName)
    timerInfTarget:Start(nil, args.destName)
    -- (6.3) siempre en los mismos segundos del combate (registro de UltimoWoW, 12 combates)
    local n = self:Count("infection")
    timerInfection:Start(INFECTION_STEPS[n] or 12)
    if args:IsPlayer() then specInfection:Show(); sayInfection:Say() end
end)

mod:On("SPELL_AURA_REMOVED", INFECTION, function(self, args)
    timerInfTarget:Stop(args.destName)
end)

mod:On("SPELL_CAST_START", OOZE_EXPL, function(self)
    warnExplosion:Show()
    specExplosion:Show()
    timerExplosion:Start()
end)

mod:On("SPELL_AURA_APPLIED", VILE_GAS, function(self, args)
    warnVileGas:CombinedShow(0.6, args.destName)
end)

mod:On("SPELL_AURA_APPLIED", STICKY_OOZE, function(self, args)
    if args:IsPlayer() then specSticky:Show() end
end)

-- Registro de fallos
mod:AddFail("spray", 69507)
mod:AddFail("explosion", 69839)

-------------------------------------------------------------------------------
-- Panel (1.8): cargas de Moco inestable de cada moco grande (a las 5 explota) e Infeccion mutada
-------------------------------------------------------------------------------
local L = C.L
local UNSTABLE_OOZE = 69558
local MAX_STACKS = 5
local big, bigN, infected = {}, 0, {}
local warnOozeStacks = mod:NewAnnounce("stack", UNSTABLE_OOZE)

local function RotLines(out, d, oozes, inf)
    local now = GetTime()
    local list = {}
    for _, o in pairs(oozes) do if not o.dead and now - o.at < 60 then list[#list + 1] = o end end
    table.sort(list, function(a, b) return a.n < b.n end)
    if #list > 0 then out[#out + 1] = { C.SpellName(UNSTABLE_OOZE), "", header = true } end
    for _, o in ipairs(list) do
        local s = o.stacks or 0
        local col = s >= d.warnAt and "|cffff4444" or (s >= 3 and "|cffffcc33" or "|cff55ff55")
        out[#out + 1] = { string.format(L.ROT_BIG, o.n), col .. s .. "/" .. MAX_STACKS .. "|r", icon = C.SpellIcon(UNSTABLE_OOZE),
                          pct = s / MAX_STACKS, barColor = s >= d.warnAt and { 1, 0.2, 0.2 } or { 0.5, 0.9, 0.2 } }
    end
    if d.showInfection then
        local il = {}
        for name, until_ in pairs(inf) do if until_ > now then il[#il + 1] = { name = name, rem = until_ - now } end end
        table.sort(il, function(a, b) return a.rem < b.rem end)
        if #il > 0 then out[#out + 1] = { C.SpellName(69674), "", header = true } end
        for _, e in ipairs(il) do
            local r, g, b = C.PanelUtil.ClassColor(e.name)
            out[#out + 1] = { e.name, C.PanelUtil.Time(e.rem), r, g, b, icon = C.SpellIcon(69674), pct = e.rem / 12, barColor = { 0.4, 0.8, 0.2 } }
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "rotface")
local panelUpdate_rotface = function(out, d) RotLines(out, d, big, infected) end
C.BossPanel(mod, C.L.PANEL_rotface, function(out) panelUpdate_rotface(out, d_rotface) end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, UNSTABLE_OOZE, function(self, args)
    local guid = args.destGUID
    if not guid or guid == "" then return end
    local o = big[guid]
    if not o then bigN = bigN + 1; o = { n = bigN }; big[guid] = o end
    o.stacks, o.at = args.amount or 1, GetTime()
    if o.stacks == d_rotface.warnAt and o.stacks < MAX_STACKS then
        warnOozeStacks:Show(string.format(L.ROT_BIG, o.n), o.stacks)
    end
end)

mod:On("SPELL_CAST_START", OOZE_EXPL, function(self, args)
    local o = big[args.sourceGUID or ""]
    if o then o.stacks, o.at = 0, GetTime() end
end)

mod:On("UNIT_DIED", nil, function(self, args)
    local o = big[args.destGUID or ""]
    if o then o.dead = true end
end)

mod:On("SPELL_AURA_APPLIED", INFECTION, function(self, args)
    infected[args.destName or "?"] = GetTime() + 12
end)
mod:On("SPELL_AURA_REMOVED", INFECTION, function(self, args)
    infected[args.destName or "?"] = nil
end)

local baseStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(big); wipe(infected); bigN = 0
    baseStart(self, delay)
end

-- (2.3) DBM: Moco radiante (la gran babosa se une) y aviso del siguiente Muro de moco
local warnRadiating = mod:NewAnnounce("spell", 69760)
mod:On("SPELL_AURA_APPLIED", 69760, function(self) warnRadiating:Show() end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(69674, { default = true, kind = "aura", key = "infection", ids = { 69674, 71224, 73022, 73023 }, color = { 1, 0.35, 0.3 } })
mod:Circle(72272, { default = true, kind = "aura", key = "vilegas", ids = { 72272, 72273 }, color = { 0.6, 0.4, 1 } })
mod:Circle(69839, { default = false, kind = "cast", key = "explosion", ids = { 69839 }, dur = 4, color = { 1, 0.75, 0.2 } })
mod:Circle(69508, { default = false, kind = "cast", key = "spray", ids = { 69508 }, dur = 1, color = { 1, 0.75, 0.2 } })
end)
