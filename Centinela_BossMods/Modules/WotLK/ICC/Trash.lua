-- Centinela 6: ICC_Trash (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
--[[
    Centinela - Morralla de la Ciudadela de la Corona de Hielo (2.3)
    Lo que DBM avisa de la morralla y, como el WeakAura "ICC Trash Interrupt Cast bars", barras grandes de los
    lanzamientos que hay que interrumpir (Destierro, Invocar Ymirjar, Cadenas de las Sombras) como barras de
    lanzamiento del propio modulo (6.0: fuera el rastreador de temporizador suelto). No es un encuentro: escucha el registro de combate mientras estas
    en la Ciudadela y no hay ningun jefe en combate (C.passiveMods).
]]
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Trash", "ICC", function()
local GetSpellInfo = C.API.GetSpellInfo
local L = C.L
local mod = C:NewMod("ICC_Trash")
mod:SetInstance("ICC")
mod:SetDetection({ combat = false, log = false, boss = false })

local ICC_NAMES = { ["Icecrown Citadel"] = true, ["Ciudadela de la Corona de Hielo"] = true }
mod.passive = function()
    local name, kind = GetInstanceInfo()
    return kind == "raid" and ICC_NAMES[name or ""] and #(C.activeMods or {}) == 0
end
if C.passiveMods then C.passiveMods[#C.passiveMods + 1] = mod end

-- Lanzamientos que se interrumpen (barra grande): id -> duracion por defecto
local INTERRUPTS = {
    [71298] = 2,     -- Destierro (Ymirjar Frostbinder? / Vinculador de escarcha)
    [71303] = 3,     -- Invocar Ymirjar (Senor de la guerra Ymirjar)
    [70645] = 2,     -- Cadenas de las Sombras (Asesor Caido Oscuro)
    [71022] = 3,     -- Grito disruptor (Marca de la guardia de la Plaga)
    [71088] = 5,     -- Bomba de Plaga (no se interrumpe: se huye)
}

-- (6.0) una barra de lanzamiento por hechizo (el texto lleva el nombre del lanzador)
local castTimers = {}
for id, dur in pairs(INTERRUPTS) do castTimers[id] = mod:NewTimer("cast", dur, id, { key = "trash_cast_" .. id }) end

local warnShout      = mod:NewAnnounce("cast", 71022)
local specShout      = mod:NewSpecial("stop", 71022, { voice = "stopcast" })
local specInterrupt  = mod:NewSpecial("interrupt", 71298, { key = "spec_interrupt_trash", voice = "kickcast",
                                      text = function() return L.TRASH_INTERRUPTS end })
local specBlight     = mod:NewSpecial("run", 71088, { voice = "runaway" })
local warnReckoning  = mod:NewAnnounce("target", 69483)
local specReckoning  = mod:NewSpecial("you", 69483, { voice = "runout" })
local timerReckoning = mod:NewTimer("target", 8, 69483)
local warnPlague     = mod:NewAnnounce("target", 72865)
local specPlague     = mod:NewSpecial("you", 72865)
local timerPlague    = mod:NewTimer("target", 15, 72865)
local warnWound      = mod:NewAnnounce("stack", 71127, { default = false })
local specWound      = mod:NewSpecial("stack", 71127)
local warnDecimateSoon = mod:NewAnnounce("soon", 71123)
local specDecimate   = mod:NewSpecial("spell", 71123, { voice = "aesoon" })
local timerDecimate  = mod:NewTimer("next", 33, 71123)
local specEssence    = mod:NewSpecial("move", 71942)
local timerEssence   = mod:NewTimer("next", 35.5, 71942)
local warnZombies    = mod:NewAnnounce("adds", 71159)
local timerZombies   = mod:NewTimer("next", 20, 71159)
local warnMirror     = mod:NewAnnounce("target", 70451, { default = false })
local warnSap        = mod:NewAnnounce("target", 70432, { default = false })
local warnChains     = mod:NewAnnounce("target", 70645, { default = false })
local warnBanish     = mod:NewAnnounce("target", 71298, { default = false })
local warnConflag    = mod:NewAnnounce("target", 71785, { default = false })
local specBlade      = mod:NewSpecial("move", 70305)
mod:AddOption("trash_castbars", true, function() return L.TRASH_OPT_CASTBARS end, "timer", 71298)

local casting = {}   -- guid del lanzador -> id de la barra

-- tambien por nombre (otras dificultades usan otro id con el mismo nombre)
local byName
local function CastId(args)
    if INTERRUPTS[args.spellId or 0] then return args.spellId end
    if not byName then
        byName = { ["Banish"] = 71298, ["Summon Ymirjar"] = 71303, ["Chains of Shadow"] = 70645 }
        for id in pairs(INTERRUPTS) do local n = GetSpellInfo(id); if n then byName[n] = id end end
    end
    return byName[args.spellName or ""]
end

mod:On("SPELL_CAST_START", nil, function(self, args)
    local id = CastId(args)
    if not id then return end
    if id == 71022 then warnShout:Show(); specShout:Show()
    elseif id == 71088 then specBlight:Show()
    elseif self:Throttle("trashkick", 1) then specInterrupt:Show(args.sourceName) end
    if self:GetOption("trash_castbars") then
        local cast = select(7, GetSpellInfo(args.spellId or id))
        local dur = (cast and cast > 0) and cast / 1000 or INTERRUPTS[id]
        local who = (args.sourceName and args.sourceName ~= "") and args.sourceName or "?"
        casting[args.sourceGUID or "?"] = { id = id, who = who }
        castTimers[id]:Start(dur, who)
    end
end)

local function StopCast(guid)
    local c = guid and casting[guid]
    if c then castTimers[c.id]:Stop(c.who); casting[guid] = nil end
end
mod:On({ "SPELL_INTERRUPT", "SPELL_CAST_SUCCESS", "SPELL_CAST_FAILED" }, nil, function(self, args)
    if args.event == "SPELL_INTERRUPT" then StopCast(args.destGUID) else StopCast(args.sourceGUID) end
end)

mod:On("SPELL_CAST_START", 71123, function(self)
    specDecimate:Show(); timerDecimate:Start()
    warnDecimateSoon:Cancel(); warnDecimateSoon:Schedule(28)
end)
mod:On("SPELL_CAST_START", 71942, function(self) specEssence:Show(); timerEssence:Start() end)

mod:On("SPELL_AURA_APPLIED", 69483, function(self, args)
    warnReckoning:Show(args.destName); timerReckoning:Start(nil, args.destName)
    if args:IsPlayer() then specReckoning:Show() end
end)
mod:On("SPELL_AURA_APPLIED", 72865, function(self, args)
    warnPlague:CombinedShow(0.3, args.destName); timerPlague:Start(nil, args.destName)
    if args:IsPlayer() then specPlague:Show() end
end)
mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, 71127, function(self, args)
    local n = args.amount or 1
    if n % 2 == 0 then warnWound:Show(args.destName, n) end
    if args:IsPlayer() and n > 5 then specWound:Show(n) end
end)
mod:On("SPELL_AURA_APPLIED", 70451, function(self, args) if args:IsDestTypePlayer() then warnMirror:CombinedShow(0.3, args.destName) end end)
mod:On("SPELL_AURA_APPLIED", 70432, function(self, args) warnSap:Show(args.destName) end)
mod:On("SPELL_AURA_APPLIED", 70645, function(self, args) if args:IsDestTypePlayer() then warnChains:Show(args.destName) end end)
mod:On("SPELL_AURA_APPLIED", 71298, function(self, args) warnBanish:Show(args.destName) end)
mod:On("SPELL_AURA_APPLIED", 71785, function(self, args) warnConflag:Show(args.destName) end)
mod:On("SPELL_SUMMON", 71159, function(self) if self:Throttle("zombies", 5) then warnZombies:Show(); timerZombies:Start() end end)
mod:On({ "SPELL_DAMAGE", "SPELL_MISSED" }, 70305, function(self, args) if args:IsPlayer() then specBlade:Show() end end)
mod:On("UNIT_DIED", nil, function(self, args)
    StopCast(args.destGUID)
    local cid = C.GetCID(args.destGUID)
    if cid == 37025 then warnDecimateSoon:Cancel(); timerDecimate:Stop()
    elseif cid == 37217 then timerZombies:Stop() end
end)
end)
