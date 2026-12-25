-- Centinela 6: ICC_Saurfang (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Saurfang", "ICC", function()
local mod = C:NewMod("ICC_Saurfang")
mod:SetInstance("ICC", "inferior")
local d_saurfang = C.PanelSettings(mod, { showDead = true, sort = "order", width = 200, maxLines = 14, point = { "RIGHT", "RIGHT", -260, 60 } },
    { showDead = function() return C.L.SAUR_OPT_showDead end })

mod:SetBerserk(function(self) return self:IsHeroic() and 360 or 480 end)

local MARK         = 72293
local RUNE         = 72410
local BOILING      = { 72385, 72441, 72442, 72443 }
local BLOOD_NOVA   = { 72378, 73058 }
local BLOOD_BEASTS = { 72172, 72173, 72356, 72357, 72358 }
local FRENZY       = 72737

local warnMark      = mod:NewAnnounce("target", MARK)
local warnRune      = mod:NewAnnounce("target", RUNE)
local warnBoiling   = mod:NewAnnounce("target", 72385)
local warnNova      = mod:NewAnnounce("cast", 72378)
local warnBeasts    = mod:NewAnnounce("adds", 72172)
local warnFrenzySoon = mod:NewAnnounce("soon", FRENZY)
local warnFrenzy    = mod:NewAnnounce("spell", FRENZY)
local specMark      = mod:NewSpecial("you", MARK)
local specBeasts    = mod:NewSpecial("switch", 72172)
local timerRune     = mod:NewTimer("cd", 20, RUNE)
local timerBoiling  = mod:NewTimer("cd", 15.5, 72385)
local timerNova     = mod:NewTimer("cd", 20, 72378)
local timerBeasts   = mod:NewTimer("next", 40, 72172)
local sayMark       = mod:NewSay(MARK, { default = false })

mod:OnHealth(37813, 33, function(self) warnFrenzySoon:Show() end)

function mod:OnCombatStart(delay)
    timerBeasts:Start(40 - delay)
    timerRune:Start(20 - delay)
    timerBoiling:Start(15.5 - delay)
    timerNova:Start(17 - delay)
end

mod:On("SPELL_AURA_APPLIED", MARK, function(self, args)
    warnMark:Show(args.destName)
    if args:IsPlayer() then specMark:Show(); sayMark:Say() end
end)

mod:On("SPELL_AURA_APPLIED", RUNE, function(self, args)
    warnRune:Show(args.destName)
    timerRune:Start()
end)

mod:On("SPELL_AURA_APPLIED", BOILING, function(self, args)
    warnBoiling:CombinedShow(0.4, args.destName)
    if self:Throttle("boiling", 5) then timerBoiling:Start() end
end)

mod:On({ "SPELL_CAST_START", "SPELL_CAST_SUCCESS" }, BLOOD_NOVA, function(self)
    if self:Throttle("nova", 5) then
        warnNova:Show()
        timerNova:Start()
    end
end)

mod:On("SPELL_CAST_SUCCESS", BLOOD_BEASTS, function(self)
    if self:Throttle("beasts", 10) then
        warnBeasts:Show()
        specBeasts:Show()
        timerBeasts:Start()
    end
end)

mod:On("SPELL_AURA_APPLIED", FRENZY, function(self)
    warnFrenzy:Show()
end)

-- Registro de fallos
mod:AddFail("beasts", nil, { kind = "swing", cid = 38508, text = function() return C.L.FAIL_BLOOD_BEASTS end })

-------------------------------------------------------------------------------
-- Panel (1.8): marcados por la Marca del Campeon caido, en orden, con su vida
-------------------------------------------------------------------------------
local L = C.L
local marks = {}

C.CircleSource(mod, "saurfang", MARK, { label = function() return C.SpellName(MARK) end, default = false })

local function MarkLines(out, d, list)
    local shown = {}
    for _, m in ipairs(list) do
        if d.showDead or not m.dead then shown[#shown + 1] = m end
    end
    if d.sort == "hp" then
        table.sort(shown, function(a, b)
            if (a.dead and 1 or 0) ~= (b.dead and 1 or 0) then return not a.dead end
            return (a.hp or 100) < (b.hp or 100)
        end)
    end
    if #list > 0 then out[#out + 1] = { string.format(L.SAUR_MARKS, #list), "", header = true } end
    for _, m in ipairs(shown) do
        local r, g, b = C.PanelUtil.ClassColor(m.name)
        local right
        if m.dead then right = "|cffff4444" .. L.TR_DEAD .. "|r"
        elseif m.hp then right = C.PanelUtil.PctColor(m.hp, 35, 70) .. string.format("%.0f%%", m.hp) .. "|r"
        else right = "?" end
        out[#out + 1] = { string.format("%d. %s", m.n, m.name), right, r, g, b, icon = C.SpellIcon(MARK),
                          pct = (not m.dead) and (m.hp or 100) / 100 or nil }
    end
end

-- (6.0) panel del jefe (antes: panel suelto "saurfang")
local panelUpdate_saurfang = function(out, d)
        for _, m in ipairs(marks) do
            local unit = C.GroupUnitByName(m.name)
            if unit and not m.dead then
                local max = UnitHealthMax(unit)
                if UnitIsDeadOrGhost(unit) then m.dead = true
                elseif max and max > 0 then m.hp = UnitHealth(unit) / max * 100 end
            end
        end
        MarkLines(out, d, marks)
    end
C.BossPanel(mod, C.L.PANEL_saurfang, function(out) panelUpdate_saurfang(out, d_saurfang) end)

mod:On("SPELL_AURA_APPLIED", MARK, function(self, args)
    marks[#marks + 1] = { n = #marks + 1, name = args.destName }
    C.HeadMarks:Set("saurfang", args.destName, { icon = MARK, color = { 0.8, 0.1, 0.1 }, keep = 600 })
end)

mod:On("UNIT_DIED", nil, function(self, args)
    for _, m in ipairs(marks) do
        if m.name == args.destName then m.dead = true; C.HeadMarks:Remove("saurfang", m.name) end
    end
end)

local baseStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(marks)
    C.HeadMarks:Clear("saurfang")
    baseStart(self, delay)
end
function mod:OnCombatEnd() C.HeadMarks:Clear("saurfang") end

-------------------------------------------------------------------------------
-- (2.3) Poder de sangre: barra propia, aviso de Marca pronto y Olor a sangre (heroico)
-------------------------------------------------------------------------------
local SAURFANG     = 37813
local SCENT        = 72769
local warnMarkSoon = mod:NewAnnounce("soon", MARK, { key = "warn_soon_mark_power" })
local specScent    = mod:NewSpecial("switch", SCENT, { voice = "killmob" })
local timerScent   = mod:NewTimer("next", 10, SCENT)
local power = { value = 0, warned = false }

mod:AddOption("power_soon_at", true, function() return L.SAUR_OPT_POWER_SOON end, "announce", MARK)

local function ReadPower()
    local unit = mod:FindUnitByCID(SAURFANG)
    if unit then
        local max = UnitPowerMax(unit)
        if max and max > 0 then power.value = UnitPower(unit) / max * 100 end
    end
    return power.value
end

C.EncounterBarPanel(mod, {  -- (6.0) barra de encuentro -> linea del panel del jefe
    key = "bloodpower", icon = "Spell_Deathknight_BloodPresence",
    title = function() return L.EB_bloodpower end,
    help = function() return L.EB_bloodpower_HELP end,
    active = function() return mod.inCombat end,
    defaults = { width = 260, height = 22, colorLow = { 0.45, 0.05, 0.05 }, colorMid = { 0.75, 0.05, 0.05 },
                 colorHigh = { 1, 0.15, 0.15 }, sub = false, icons = true, warnAt = 90, title = false,
                 point = { "CENTER", "CENTER", 0, 260 } },
    ticks = function(d) return { (d.warnAt or 90) / 100 } end,
    update = function(s, d)
        local v = ReadPower()
        s.value, s.max = v, 100
        s.center = C.SpellName(72371) or L.EB_bloodpower
        s.leftIcon = MARK
        s.leftGlow = v >= (d.warnAt or 90)
        local now = math.floor(v)
        if now ~= power.last then
            power.last = now
            if C.FireWA then C:FireWA("CENTINELA_BLOODPOWER", now) end
            if v >= (d.warnAt or 90) and not power.warned then
                power.warned = true
                if mod:GetOption("power_soon_at") then warnMarkSoon:Show() end
            elseif v < 20 then
                power.warned = false
            end
        end
    end,
    sample = function(s, d, now)
        s.value, s.max = (now * 9) % 100, 100
        s.center = C.SpellName(72371) or L.EB_bloodpower
        s.leftIcon = MARK
        s.leftGlow = s.value >= (d.warnAt or 90)
    end,
    options = function(b, d, apply)
        b:Slider(L.EB_OPT_warnAt, 50, 100, 1, function() return d().warnAt end, function(v) d().warnAt = v; apply() end)
    end,
})

mod:On("SPELL_CAST_SUCCESS", SCENT, function(self)
    specScent:Show()
end)
mod:On("SPELL_CAST_SUCCESS", BLOOD_BEASTS, function(self)
    if self:IsHeroic() and self:Throttle("scent", 10) then timerScent:Start() end
end)

local prevStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    power.value, power.last, power.warned = 0, nil, false
    prevStart(self, delay)
end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(72385, { default = true, kind = "aura", key = "boiling", ids = { 72385, 72441, 72442, 72443 }, color = { 1, 0.35, 0.3 } })
mod:Circle(72410, { default = true, kind = "aura", key = "rune", ids = { 72410 }, color = { 0.6, 0.4, 1 } })
end)
