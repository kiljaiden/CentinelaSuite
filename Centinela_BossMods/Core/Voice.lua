--[[
    Centinela Boss Mods - voces (antes el complemento Centinela_Voices)
    Dice en voz alta los avisos especiales ("Corre", "Sobre ti", "Interrumpe"...), las fases y una cuenta atras de
    los temporizadores importantes. Las voces propias viven en Media\Voces\<nombre> (mismas
    frases, lista de voces y frases en Data\VoiceFiles.lua); si falta una, se usa la de un paquete de voces de DBM instalado ("X-DBM-Voice: 1").

    Que voz suena para cada aviso, por orden:
      0. la habilidad tiene la voz apagada en su ficha (ab.voice == false) -> nada
      1. la que el usuario puso para ese hechizo (voz.overrides[id], "none" = callar)
      2. la que pidio el modulo (opts.voice)
      3. la que usa DBM para ese hechizo (Data\Voices.lua)
      4. la de ese tipo de aviso (V.KIND_VOICES)
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local V = { packs = {}, byFolder = {} }
BM.Voice = V
if C.Voice == nil then C.Voice = V end

V.KIND_VOICES = {
    you = "targetyou", near = "runaway", move = "watchfeet", run = "runaway", interrupt = "kickcast",
    dispel = "helpdispel", switch = "targetchange", taunt = "tauntboss", stack = "stackhigh", spread = "scatter",
    stop = "stopcast", soak = "helpsoak",
}
V.PHASE_VOICES = { "pone", "ptwo", "pthree", "pfour", "pfive" }
V.CHOICES = {
    "targetyou", "runaway", "justrun", "runout", "runin", "watchfeet", "watchstep", "keepmove", "stopmove", "dontmove",
    "scatter", "gather", "helpsoak", "kickcast", "stopcast", "helpdispel", "dispelnow", "dispelboss", "tauntboss",
    "changemt", "targetchange", "killmob", "bigmob", "mobsoon", "stackhigh", "defensive", "aesoon", "findshelter",
    "findmc", "frenzy", "enrage", "phasechange", "nextphasesoon", "ptwo", "pthree", "dpsstop", "dpsslow", "dpsmore",
    "dpshard", "healall", "tankheal", "movetotank", "turnaway", "carefly", "iceorbmove", "meteorrun", "fearsoon",
    "linegather", "bombrun", "safenow", "specialsoon", "moveboss", "movecenter", "left", "right",
}
V.COUNT_SETS = {
    { key = "pack" },
    { key = "Corsica", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Corsica\\" },
    { key = "Kolt", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Kolt\\" },
    { key = "Smooth", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Smooth\\" },
    { key = "Pewsey", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Pewsey\\" },
    { key = "Bear", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Bear\\" },
    { key = "Anshlun", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Anshlun\\" },
    { key = "Neryssa", path = "Interface\\AddOns\\DBM-Core\\Sounds\\Neryssa\\" },
}

local function db() return BM.db.voz end

local function Muted(mod, what)
    if type(mod) ~= "table" or not mod.GetSound then return false end
    return (mod:GetSound("off") or mod:GetSound(what)) and true or false
end
local function AbilityMuted(mod, spellId)
    if type(mod) ~= "table" or not mod.Ability then return false end
    local ab = mod:Ability(spellId)
    return ab and ab.voice == false
end

-------------------------------------------------------------------------------
-- Paquetes
-------------------------------------------------------------------------------
function V:Scan()
    wipe(V.packs); wipe(V.byFolder)
    -- la primera es la de serie y conserva el nombre «Centinela» de los ajustes ya guardados
    for i, v in ipairs(C.VoiceOwn or {}) do
        local p = { folder = i == 1 and "Centinela" or "Centinela" .. v[1], short = v[1], builtin = true,
                    name = L.VOICE_OWN_PACK:format(v[1], v[2] and L.VOICE_MALE or L.VOICE_FEMALE, GetLocale():find("^es") and v[3] or v[4]),
                    hasCount = (C.VoiceCountMax or 0) >= 5, files = C.VoiceFiles or {}, path = BM.PATH .. "Media\\Voces\\" .. v[1] .. "\\" }
        V.packs[i] = p
        V.byFolder[p.folder] = p
    end
    V.byFolder.CentinelaDora = V.byFolder.CentinelaCamila   -- voz retirada en la 6.5.0
    for i = 1, GetNumAddOns() do
        local folder = GetAddOnInfo(i)
        if folder and GetAddOnMetadata(i, "X-DBM-Voice") == "1" then
            local p = { folder = folder, name = GetAddOnMetadata(i, "X-DBM-Voice-Name") or folder,
                        short = GetAddOnMetadata(i, "X-DBM-Voice-ShortName") or folder,
                        hasCount = GetAddOnMetadata(i, "X-DBM-Voice-HasCount") == "1",
                        path = "Interface\\AddOns\\" .. folder .. "\\" }
            V.packs[#V.packs + 1] = p
            V.byFolder[folder] = p
        end
    end
end

function V:GetPack()
    local want = db().pack
    if want and want ~= "auto" and V.byFolder[want] then return V.byFolder[want] end
    return V.packs[1]
end
function V:FallbackPack()
    if not db().dbmFallback then return nil end
    for _, p in ipairs(V.packs) do if not p.builtin then return p end end
end

-------------------------------------------------------------------------------
-- Reproduccion
-------------------------------------------------------------------------------
local lastFile, lastAt = nil, 0
local function PlayFile(file)
    if not file then return false end
    local now = GetTime()
    if file == lastFile and now - lastAt < 1 then return true end
    lastFile, lastAt = file, now
    return PlaySoundFile(file, db().channel or "Master") ~= false
end

function V:Play(voice)
    if not BM.db.enabled or not db().enabled or not voice or voice == "" or voice == "none" then return false end
    local pack = V:GetPack()
    if not pack then return false end
    if pack.builtin and not pack.files[voice] then
        pack = V:FallbackPack()
        if not pack then return false end
    end
    return PlayFile(pack.path .. voice .. ".ogg")
end

local byName
local function VoiceForSpell(spellId)
    if not spellId then return nil end
    local over = db().overrides[spellId]
    if over then return over end
    local v = C.VoiceBySpell and C.VoiceBySpell[spellId]
    if v then return v end
    if not byName then
        byName = {}
        for id, voice in pairs(C.VoiceBySpell or {}) do
            local n = GetSpellInfo(id)
            if n and not byName[n] then byName[n] = voice end
        end
    end
    local n = GetSpellInfo(spellId)
    return n and byName[n] or nil
end
V.VoiceForSpell = VoiceForSpell

function V:SetOverride(ids, voice) for _, id in ipairs(ids) do db().overrides[id] = voice end end
function V:ResolveSpecial(kind, spellId, optsVoice)
    if spellId and db().overrides[spellId] then return db().overrides[spellId] end
    return optsVoice or VoiceForSpell(spellId) or V.KIND_VOICES[kind]
end

function V:ForSpecial(s)
    if not db().enabled or not db().specials or Muted(s.mod, "noVoice") or AbilityMuted(s.mod, s.spellId) then return false end
    local voice = V:ResolveSpecial(s.kind, s.spellId, s.opts.voice)
    if not voice or voice == "none" then return false end
    return V:Play(voice) and db().replaceSound
end

function V:ForAnnounce(w, arg)
    if not db().enabled or not db().announces or Muted(w.mod, "noVoice") or AbilityMuted(w.mod, w.spellId) then return false end
    local voice
    if w.spellId and db().overrides[w.spellId] then voice = db().overrides[w.spellId]
    elseif w.opts.voice then voice = w.opts.voice
    elseif w.kind == "phase" then voice = V.PHASE_VOICES[tonumber(arg) or 0]
    elseif w.kind == "phasesoon" then voice = "nextphasesoon"
    elseif w.kind == "soon" or w.kind == "adds" or w.kind == "cast" then voice = VoiceForSpell(w.spellId)
    end
    if not voice or voice == "none" then return false end
    return V:Play(voice) and db().replaceSound
end

-------------------------------------------------------------------------------
-- Cuenta atras
-------------------------------------------------------------------------------
local function CountPath(n)
    local set = db().countVoice or "pack"
    if set == "pack" then
        local pack = V:GetPack()
        if pack and pack.hasCount and (not pack.builtin or n <= (C.VoiceCountMax or 0)) then
            return pack.path .. "count\\" .. n .. ".ogg"
        end
        set = "Corsica"
    end
    for _, s in ipairs(V.COUNT_SETS) do if s.key == set and s.path then return s.path .. n .. ".ogg" end end
end

function V:PlayCount(n)
    if not BM.db.enabled or not db().enabled then return end
    local file = CountPath(n)
    if file then PlaySoundFile(file, db().channel or "Master") end
end

local function WantsCount(bar)
    local d = db()
    if not d.enabled or not d.countdown or Muted(bar.owner, "noCount") then return false end
    if AbilityMuted(bar.owner, bar.spellId) then return false end
    if bar.spellId and d.countOff[bar.spellId] then return false end
    if bar.spellId and d.countOn[bar.spellId] then return true end
    if bar.countdown then return true end
    return d.countKinds[bar.kind or bar.color or ""] and true or false
end
V.WantsCount = WantsCount

-- Lo llama el motor de barras en cada pasada
function V:Tick(bar, rem)
    if bar.owner == "test" or bar.owner == "sync" then return end
    local from = db().countFrom or 5
    if bar.duration < from + 1 or not WantsCount(bar) then return end
    local n = math.ceil(rem - 0.05)
    if n >= 1 and n <= from and n ~= bar.lastCount then
        if not bar.lastCount or bar.lastCount == n + 1 or rem > n - 0.3 then V:PlayCount(n) end
        bar.lastCount = n
    end
end

function V:Test()
    V:Play("runaway")
    for i = 1, 3 do BM:Schedule(1.2 + (3 - i), function() V:PlayCount(i) end, V) end
end

function V:Init()
    V:Scan()
end
