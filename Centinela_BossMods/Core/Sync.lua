--[[
    Centinela Boss Mods - mensajes entre jugadores: combate, pull y descanso
    Canal propio "CentinelaBM" (cmd \t a1 \t a2 \t a3) y compatibilidad con otros boss mods (3.3.5):
      DBMv4-PT    "<seg>[\t<mapa>]"              pull (0 = cancelar)       -> se envia y se recibe
      DBMv4-BT    "<seg>"                        descanso                  -> se envia y se recibe
      DBMv4-Pizza "<seg>\t<texto>[\t<copia>]"    temporizador personalizado -> se recibe
      DBMv4-Pull  "<retraso>\t<modDBM>"          combate iniciado          -> se recibe
      BigWigs     "P^Pull^<seg>" / "P^Break^<seg>" / "T:BWPull <seg>"
    /pull N y /descanso N (minutos). Si DBM o BigWigs ya usan /pull, quedan /cpull y /cdescanso.
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local PREFIX = "CentinelaBM"
local Sync = { handlers = {} }
BM.Sync = Sync
if C.Sync == nil then C.Sync = Sync end

local function ext() return BM.db.external end

function Sync:Send(cmd, ...)
    local chan = C:GetGroupChannel()
    if not chan then return end
    local parts = { tostring(cmd) }
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...)) or "") end
    SendAddonMessage(PREFIX, table.concat(parts, "\t"), chan)
end
function Sync:SendDBM(prefix, msg)
    if not ext().sendDBM then return end
    local chan = C:GetGroupChannel()
    if chan then SendAddonMessage(prefix, msg, chan) end
end

-------------------------------------------------------------------------------
-- Pull
-------------------------------------------------------------------------------
local pullTasks = {}
local lastPull = { at = 0, sec = -1 }
local function CancelPull()
    for _, t in ipairs(pullTasks) do BM:Unschedule(t) end
    wipe(pullTasks)
    BM.Bars:Stop("sync:pull")
    BM.Warnings:StopCount()
end

function Sync:ShowPull(sec, sender)
    local now = GetTime()
    if sender and sec == lastPull.sec and now - lastPull.at < 2 then return end   -- el mismo pull por dos vias
    lastPull.at, lastPull.sec = now, sec
    CancelPull()
    if sec <= 0 then BM:Print(L.MSG_PULL_CANCELLED) return end
    BM.Bars:Start("sync:pull", L.BAR_PULL, sec, "Interface\\Icons\\Ability_Warrior_Charge", "pull", "sync")
    if sender then BM:Print(string.format(L.MSG_PULL_BY, sender, sec)) end
    BM.Warnings:Countdown(sec, 5)
    pullTasks[#pullTasks + 1] = BM:Schedule(sec, function()
        BM.Warnings:ShowSpecial(L.WARN_PULL_NOW, "Interface\\Icons\\Ability_Warrior_Charge", BM.db.bossSounds.pull)
    end, Sync)
end

function Sync:StartPull(sec)
    sec = math.floor(tonumber(sec) or 10)
    if C.IsInGroup() and not C:IsLeaderOrAssist() then BM:Print(L.MSG_NEED_ASSIST) return end
    if C.IsInGroup() then
        Sync:Send("PT", sec)
        Sync:SendDBM("DBMv4-PT", tostring(sec))
        local chan = (GetNumRaidMembers() > 0 and (IsRaidLeader() or IsRaidOfficer())) and "RAID_WARNING" or C:GetGroupChannel()
        SendChatMessage(sec > 0 and string.format(L.CHAT_PULL, sec) or L.CHAT_PULL_CANCEL, chan)
    end
    Sync:ShowPull(sec)
end

-------------------------------------------------------------------------------
-- Descanso
-------------------------------------------------------------------------------
local breakTask
function Sync:ShowBreakSeconds(sec, sender)
    BM.Bars:Stop("sync:break")
    BM:Unschedule(breakTask)
    breakTask = nil
    if sec <= 0 then return end
    BM.Bars:Start("sync:break", L.BAR_BREAK, sec, "Interface\\Icons\\INV_Misc_Food_15", "break", "sync")
    if sender then BM:Print(string.format(L.MSG_BREAK_BY, sender, math.ceil(sec / 60))) end
    breakTask = BM:Schedule(sec, function()
        BM.Warnings:ShowSpecial(L.WARN_BREAK_OVER, "Interface\\Icons\\INV_Misc_Food_15", BM.db.bossSounds.breakOver)
    end, Sync)
end
function Sync:ShowBreak(minutes, sender) Sync:ShowBreakSeconds((minutes or 0) * 60, sender) end
function Sync:StartBreak(minutes)
    minutes = tonumber(minutes) or 5
    if C.IsInGroup() and not C:IsLeaderOrAssist() then BM:Print(L.MSG_NEED_ASSIST) return end
    Sync:Send("BT", minutes)
    Sync:SendDBM("DBMv4-BT", tostring(math.floor(minutes * 60)))
    Sync:ShowBreak(minutes)
end

-------------------------------------------------------------------------------
-- Otros boss mods
-------------------------------------------------------------------------------
Sync.dbmAliases = {
    GunshipBattle = "ICC_Gunship", Deathbringer = "ICC_Saurfang", BPCouncil = "ICC_BloodPrinces",
    Lanathel = "ICC_BloodQueen", LichKing = "ICC_LichKing", Valithria = "ICC_Valithria",
    NorthrendBeasts = "TOC_Beasts", Champions = "TOC_Champions", ValkTwins = "TOC_Twins",
    ["Anub'arak_Coliseum"] = "TOC_Anubarak", Anubarak = "AN_Anubarak", IronCouncil = "ULD_Assembly",
}
Sync.dbmPullLabels  = { ["Pull in"] = true, ["Iniciando en"] = true, ["Pull"] = true }
Sync.dbmBreakLabels = { ["Break time!"] = true, ["¡Toca descanso!"] = true }
local lastExternal = { at = 0, sec = -1 }

local function Normalize(s) return (tostring(s or "")):lower():gsub("[^%a]", "") end
local dbmIndex
function Sync:FindModByDBM(dbmId)
    if not dbmId or dbmId == "" then return nil end
    local alias = Sync.dbmAliases[dbmId]
    if alias then return C:GetMod(alias) end
    if not dbmIndex then
        dbmIndex = {}
        for id, boss in pairs(C.DB.bosses) do
            local inst = C.DB.instances[boss.instance]
            local name = boss.name and boss.name[1]
            if name and not (dbmIndex[Normalize(name)] and inst.alt) then dbmIndex[Normalize(name)] = id end
            local short = Normalize((id:gsub("^[^_]*_", "")))
            dbmIndex[short] = dbmIndex[short] or id
        end
    end
    local id = dbmIndex[Normalize(dbmId)]
    local mod = id and C:GetMod(id)
    if mod and C:WrongVersion(mod) then mod = C:ModByCID(mod.boss.mobs[1]) end
    return mod
end

local function ExternalPull(sec, sender)
    if sender == UnitName("player") then return end
    if C:GetRank(sender) < 1 then return end
    lastExternal.at, lastExternal.sec = GetTime(), sec
    Sync:ShowPull(sec, sender)
end
local function ExternalBreak(sec, sender)
    if sender == UnitName("player") then return end
    if C:GetRank(sender) < 1 then return end
    lastExternal.at, lastExternal.sec = GetTime(), sec
    Sync:ShowBreakSeconds(sec, sender)
end

local function OnExternal(prefix, msg, sender)
    local e = ext()
    if prefix == "DBMv4-PT" then
        if e.dbmPull then ExternalPull(tonumber((strsplit("\t", msg))) or 0, sender) end
    elseif prefix == "DBMv4-BT" then
        if e.dbmPull then ExternalBreak(tonumber((strsplit("\t", msg))) or 0, sender) end
    elseif prefix == "D4" then
        local a1, a2 = strsplit("\t", msg)
        if not e.dbmPull then return end
        if a1 == "PT" then ExternalPull(tonumber(a2) or 0, sender)
        elseif a1 == "BT" then ExternalBreak(tonumber(a2) or 0, sender) end
    elseif prefix == "DBMv4-Pizza" then
        local a1, a2, isCopy = strsplit("\t", msg)
        local sec = tonumber(a1)
        if not sec or not a2 or a2 == "" then return end
        local copy = isCopy and isCopy ~= ""
        if copy and sec == lastExternal.sec and GetTime() - lastExternal.at < 3 then return end
        if Sync.dbmPullLabels[a2] then
            if e.dbmPull and not copy then ExternalPull(sec, sender) end
        elseif Sync.dbmBreakLabels[a2] then
            if e.dbmPull and not copy then ExternalBreak(sec, sender) end
        elseif e.customTimers and C:GetRank(sender) >= 1 then
            local id = "ext:pizza:" .. a2
            if sec <= 0 then BM.Bars:Stop(id)
            else BM.Bars:Start(id, a2, sec, "Interface\\Icons\\INV_Misc_PocketWatch_01", "custom", "sync") end
        end
    elseif prefix == "DBMv4-Pull" then
        if not e.dbmCombat or not BM.db.enabled then return end
        local a1, a2 = strsplit("\t", msg)
        local mod = Sync:FindModByDBM(a2)
        if mod and not mod.inCombat and (C:IsGroupInCombat() or mod.friendly) then
            BM.Combat:Start(mod, tonumber(a1) or 0, "dbm:" .. tostring(sender), true)
        elseif not mod and C:IsGroupInCombat() then
            BM.Combat:ScanForBosses("dbm", true)
        end
    elseif prefix == "BigWigs" then
        if not e.bigwigsPull then return end
        local kind, sec = msg:match("^P%^(%a+)%^(%d+)")
        if not kind then sec = msg:match("BWPull%s+(%d+)"); kind = sec and "Pull" end
        if kind == "Pull" then ExternalPull(tonumber(sec) or 0, sender)
        elseif kind == "Break" then ExternalBreak(tonumber(sec) or 0, sender) end
    end
end

-- Mensajes de otros Centinela
Sync.handlers.C = function(sender, a1, a2)
    local mod = C:GetMod(a1)
    if mod and not mod.inCombat and (C:IsGroupInCombat() or mod.friendly) then
        BM.Combat:Start(mod, tonumber(a2) or 0, "sync:" .. sender, true)
    end
end
Sync.handlers.K = function(_, a1)
    local mod = C.mods[a1]
    if mod and mod.inCombat then BM.Combat:End(mod, false, true) end
end
Sync.handlers.PT = function(sender, a1) if C:GetRank(sender) >= 1 then Sync:ShowPull(tonumber(a1) or 0, sender) end end
Sync.handlers.BT = function(sender, a1) if C:GetRank(sender) >= 1 then Sync:ShowBreak(tonumber(a1) or 0, sender) end end

BM:On("CHAT_MSG_ADDON", function(_, prefix, msg, _, sender)
    if not BM.db or not prefix or not msg then return end
    if prefix == PREFIX then
        if sender == UnitName("player") then return end
        local cmd, a1, a2, a3 = strsplit("\t", msg)
        local h = Sync.handlers[cmd]
        if h then
            local ok, err = pcall(h, sender, a1, a2, a3)
            if not ok then geterrorhandler()(err) end
        end
    else
        local ok, err = pcall(OnExternal, prefix, msg, sender)
        if not ok then BM:Debug("externo", prefix, err) end
    end
end)

-------------------------------------------------------------------------------
-- Comandos: /pull N y /descanso N siempre que nadie mas los use; /cpull y /cdescanso siempre
-------------------------------------------------------------------------------
local function SlashTaken(cmd)
    cmd = cmd:lower()
    for key in pairs(SlashCmdList) do
        if key ~= "CENTINELABMPULL" and key ~= "CENTINELABMBREAK" then
            for i = 1, 9 do
                local v = _G["SLASH_" .. key .. i]
                if not v then break end
                if v:lower() == cmd then return true end
            end
        end
    end
    return false
end
function Sync:RegisterSlash()
    SlashCmdList["CENTINELABMPULL"] = function(msg) Sync:StartPull(tonumber(strtrim(msg or "")) or 10) end
    SlashCmdList["CENTINELABMBREAK"] = function(msg) Sync:StartBreak(tonumber(strtrim(msg or "")) or 5) end
    local pulls, breaks = { "/cpull" }, { "/cdescanso", "/cbreak" }
    if not SlashTaken("/pull") then pulls[#pulls + 1] = "/pull" end
    for _, c in ipairs({ "/descanso", "/break" }) do if not SlashTaken(c) then breaks[#breaks + 1] = c end end
    for i, c in ipairs(pulls) do _G["SLASH_CENTINELABMPULL" .. i] = c end
    for i, c in ipairs(breaks) do _G["SLASH_CENTINELABMBREAK" .. i] = c end
end
