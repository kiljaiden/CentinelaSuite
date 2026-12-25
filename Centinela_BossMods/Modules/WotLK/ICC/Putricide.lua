-- Centinela 6: ICC_Putricide (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Putricide", "ICC", function()
local mod = C:NewMod("ICC_Putricide")
mod:SetInstance("ICC", "plaga")
local d_putricide = C.PanelSettings(mod, { showGreen = true, showRed = true, width = 210, maxLines = 8, point = { "RIGHT", "RIGHT", -260, 60 } },
    { showGreen = function() return C.L.PP_OPT_showGreen end, showRed = function() return C.L.PP_OPT_showRed end })

mod:SetBerserk(600)

local UNSTABLE   = { 70351, 71966, 71967, 71968 }
local TEAR_GAS   = 71617
local CONCOCTION = { 71621, 72850, 72851, 72852, 71893, 73120, 73121, 73122 } -- heroico: pociones
local MALLEABLE  = { 70852, 72295, 72615, 74280, 74281 }
local CHOKING    = 71255
local BLOAT      = { 70672, 72455, 72832, 72833 }
local VOLATILE   = { 70447, 72836, 72837, 72838 }
local PLAGUE     = { 72451, 72463, 72671, 72672 }
local UNBOUND    = { 72856, 72854, 72855 }

local warnUnstable   = mod:NewAnnounce("cast", 70351)
local warnPhase      = mod:NewAnnounce("phase")
local warnPhaseSoon  = mod:NewAnnounce("phasesoon")
local warnMalleable  = mod:NewAnnounce("spell", 72295)
local warnChoking    = mod:NewAnnounce("spell", CHOKING)
local warnBloat      = mod:NewAnnounce("target", 70672)
local warnVolatile   = mod:NewAnnounce("target", 70447)
local warnPlague     = mod:NewAnnounce("stack", 72451)
local warnUnbound    = mod:NewAnnounce("target", 72856)
local specBloat      = mod:NewSpecial("run", 70672)
local specVolatile   = mod:NewSpecial("you", 70447)
local specMalleable  = mod:NewSpecial("move", 72295, { default = false })
local specUnbound    = mod:NewSpecial("you", 72856)
local timerUnstable  = mod:NewTimer("cd", 35.5, 70351)
local timerUnbound   = mod:NewTimer("cd", 60, 72856)
local timerMalleable = mod:NewTimer("cd", 25, 72295)
local timerChoking   = mod:NewTimer("cd", 35.5, CHOKING)
local timerPlague    = mod:NewTimer("cd", 10, 72451)
local timerPhase     = mod:NewTimer("phase", 30, nil, { icon = "Interface\\Icons\\Spell_Nature_AbolishMagic" })
local sayBloat       = mod:NewSay(70672)
local sayVolatile    = mod:NewSay(70447)

mod:OnHealth(36678, 83, function(self) warnPhaseSoon:Show(2) end)
mod:OnHealth(36678, 38, function(self) warnPhaseSoon:Show(3) end)

function mod:OnCombatStart(delay)
    timerUnstable:Start(20 - delay)
    if self:IsHeroic() then timerUnbound:Start(9 - delay) end
end

local function StartPhaseTimers(self)
    if self.phase == 2 then
        timerUnstable:Start(self:IsHeroic() and 20 or 35)
        timerMalleable:Start(6)
        timerChoking:Start(self:IsHeroic() and 10 or 5)
    elseif self.phase == 3 then
        timerMalleable:Start(6)
        timerChoking:Start(self:IsHeroic() and 14 or 7)
        timerPlague:Start(10)
    end
end

local function Transition(self)
    if not self:Throttle("transition", 20) then return end
    self.phase = self.phase + 1
    warnPhase:Show(self.phase)
    timerUnstable:Stop(); timerMalleable:Stop(); timerChoking:Stop()
    local pause = self:IsHeroic() and 30 or 20
    timerPhase:Start(pause)
    self:Schedule(pause, StartPhaseTimers)
end

mod:On("SPELL_CAST_START", TEAR_GAS, Transition)
mod:On("SPELL_CAST_START", CONCOCTION, Transition)

mod:On("SPELL_CAST_START", UNSTABLE, function(self)
    warnUnstable:Show()
    timerUnstable:Start()
end)

mod:On("SPELL_CAST_SUCCESS", MALLEABLE, function(self)
    if self:Throttle("malleable", 5) then
        warnMalleable:Show()
        specMalleable:Show()
        timerMalleable:Start()
    end
end)

mod:On("SPELL_CAST_SUCCESS", CHOKING, function(self)
    warnChoking:Show()
    timerChoking:Start()
end)

mod:On("SPELL_AURA_APPLIED", BLOAT, function(self, args)
    warnBloat:Show(args.destName)
    if args:IsPlayer() then specBloat:Show(); sayBloat:Say() end
end)

mod:On("SPELL_AURA_APPLIED", VOLATILE, function(self, args)
    warnVolatile:Show(args.destName)
    if args:IsPlayer() then specVolatile:Show(); sayVolatile:Say() end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, PLAGUE, function(self, args)
    warnPlague:Show(args.destName, args.amount or 1)
    timerPlague:Start()
end)

mod:On("SPELL_AURA_APPLIED", UNBOUND, function(self, args)
    warnUnbound:Show(args.destName)
    if args:IsPlayer() then specUnbound:Show() end
end)

-- Registro de fallos
mod:AddFail("goo", 72295)
mod:AddFail("gasbomb", 71279)
mod:AddFail("puddle", 70346)

-------------------------------------------------------------------------------
-- Panel (1.8): a quien persigue el moco verde (Adhesivo de moco volatil) y la nube roja (Hinchazon gaseosa,
-- con sus cargas: bajan con cada golpe de la nube)
-------------------------------------------------------------------------------
local L = C.L
local oozes = { green = nil, red = nil, greenN = 0, redN = 0 }
local GREEN_RGB, RED_RGB = { 0.35, 1, 0.3 }, { 1, 0.45, 0.15 }

C.CircleSource(mod, "putricide", 70447, { label = function() return C.SpellName(70447) .. " / " .. C.SpellName(70672) end, default = false })

local function OozeLines(out, d, data)
    local now = GetTime()
    local function Line(e, title, rgb, icon)
        out[#out + 1] = { title, "", header = true }
        if not e then
            out[#out + 1] = { "|cff888888" .. L.PP_NONE .. "|r", "" }
            return
        end
        local r, g, b = C.PanelUtil.ClassColor(e.name)
        local right = C.PanelUtil.Time(now - e.at)
        if e.stacks then right = "x" .. e.stacks .. "  " .. right end
        out[#out + 1] = { string.format("%d. %s", e.n, e.name), right, r, g, b, icon = C.SpellIcon(icon),
                          pct = e.stacks and math.min(1, e.stacks / (e.maxStacks or 10)) or 1, barColor = rgb }
    end
    if d.showGreen then Line(data.green, string.format(L.PP_GREEN, C.SpellName(70447)), GREEN_RGB, 70447) end
    if d.showRed then Line(data.red, string.format(L.PP_RED, C.SpellName(70672)), RED_RGB, 70672) end
end

-- (6.0) panel del jefe (antes: panel suelto "putricide")
local panelUpdate_putricide = function(out, d) OozeLines(out, d, oozes) end
C.BossPanel(mod, C.L.PANEL_putricide, function(out) panelUpdate_putricide(out, d_putricide) end)

mod:On("SPELL_AURA_APPLIED", VOLATILE, function(self, args)
    oozes.greenN = oozes.greenN + 1
    oozes.green = { n = oozes.greenN, name = args.destName, at = GetTime() }
    C.HeadMarks:Set("putricide", args.destName, { icon = 70447, color = GREEN_RGB, keep = 30, label = C.SpellName(70447) })
end)

mod:On("SPELL_AURA_REMOVED", VOLATILE, function(self, args)
    if oozes.green and oozes.green.name == args.destName then oozes.green = nil end
    C.HeadMarks:Remove("putricide", args.destName)
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE", "SPELL_AURA_REMOVED_DOSE" }, BLOAT, function(self, args)
    local e = oozes.red
    if args.event == "SPELL_AURA_APPLIED" or not e or e.name ~= args.destName then
        oozes.redN = oozes.redN + 1
        e = { n = oozes.redN, name = args.destName, at = GetTime() }
        oozes.red = e
    end
    e.stacks = args.amount or e.stacks
    if e.stacks and (not e.maxStacks or e.stacks > e.maxStacks) then e.maxStacks = e.stacks end
    C.HeadMarks:Set("putricide", args.destName, { icon = 70672, color = RED_RGB, keep = 30, label = C.SpellName(70672), stacks = e.stacks })
end)

mod:On("SPELL_AURA_REMOVED", BLOAT, function(self, args)
    if oozes.red and oozes.red.name == args.destName then oozes.red = nil end
    C.HeadMarks:Remove("putricide", args.destName)
end)

local baseStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    oozes.green, oozes.red, oozes.greenN, oozes.redN = nil, nil, 0, 0
    C.HeadMarks:Clear("putricide")
    baseStart(self, delay)
end
function mod:OnCombatEnd() C.HeadMarks:Clear("putricide") end

-------------------------------------------------------------------------------
-- (2.3) DBM: Charco de babosa (35 s), Experimento volatil (heroico), Variable de babosa/gas sobre ti (heroico),
-- Tajo mutado y Babosa regurgitada en el tanque
-------------------------------------------------------------------------------
local PUDDLE   = 70341
local PUDDLE_IDS = { 70341, 70342 }
local VOL_EXP  = { 72842, 72843 }
local warnPuddle   = mod:NewAnnounce("spell", PUDDLE)
local timerPuddle  = mod:NewTimer("cd", 35, PUDDLE)
local warnVolExp   = mod:NewAnnounce("cast", 72843)
local specOozeVar  = mod:NewSpecial("you", 70352)
local specGasVar   = mod:NewSpecial("you", 70353)
local timerSlash   = mod:NewTimer("target", 20, 70542, { default = false })
local timerRegurg  = mod:NewTimer("target", 20, 70539)

mod:On("SPELL_CAST_SUCCESS", UNBOUND, function(self) if self:Throttle("unbound", 10) then timerUnbound:Start() end end)
mod:On({ "SPELL_CAST_SUCCESS", "SPELL_SUMMON" }, PUDDLE_IDS, function(self)
    if self:Throttle("puddle", 5) then warnPuddle:Show(); timerPuddle:Start() end
end)
mod:On("SPELL_CAST_START", VOL_EXP, function(self) warnVolExp:Show() end)
mod:On("SPELL_AURA_APPLIED", { 70352, 74118 }, function(self, args) if args:IsPlayer() then specOozeVar:Show() end end)
mod:On("SPELL_AURA_APPLIED", { 70353, 74119 }, function(self, args) if args:IsPlayer() then specGasVar:Show() end end)
mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, 70542, function(self, args)
    timerSlash:Stop(); timerSlash:Start(nil, args.destName)
end)
mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_REFRESH" }, { 70539, 72457, 72875, 72876 }, function(self, args)
    timerRegurg:Stop(); timerRegurg:Start(nil, args.destName)
end)
local prevStartPP = mod.OnCombatStart
function mod:OnCombatStart(delay)
    prevStartPP(self, delay)
    timerPuddle:Start(35 - delay)       -- el primero cae al empezar
end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(72451, { default = true, kind = "aura", key = "plague", ids = { 72451, 72463, 72671, 72672 }, color = { 1, 0.35, 0.3 } })
mod:Circle(70672, { default = true, kind = "aura", key = "gasbloat", ids = { 70672, 72455, 72832, 72833 }, color = { 1, 0.35, 0.3 } })
mod:Circle(72856, { default = true, kind = "aura", key = "unbound", ids = { 72856, 72854, 72855 }, color = { 1, 0.35, 0.3 } })
mod:Circle(71278, { default = true, kind = "aura", key = "choking", ids = { 71278, 72460, 71279, 72459 }, color = { 0.4, 0.75, 1 } })
mod:Circle(71617, { default = false, kind = "cast", key = "teargas", ids = { 71617, 71621 }, dur = 2.5, color = { 1, 0.75, 0.2 } })
mod:Circle(70672, { default = false, kind = "cast", key = "gasbloatcast", ids = { 70672, 72455, 72832, 72833 }, dur = 3, color = { 1, 0.75, 0.2 } })
end)
