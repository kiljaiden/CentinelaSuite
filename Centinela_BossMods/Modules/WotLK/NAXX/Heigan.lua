-- Centinela 6: NAXX_Heigan (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- Heigan el Impuro: 90 s en la sala, 45 s bailando en la plataforma (Nube de peste), y vuelta a empezar (88 s en la sala)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Heigan", "NAXX", function()
local mod = C:NewMod("NAXX_Heigan")
mod:SetInstance("NAXX", "peste")

mod:SetLocale({
    enUS = { TELEPORT = "Teleport", TELEPORT_SOON = "Teleport soon", BACK = "Back in the room", BACK_SOON = "Back in the room soon" },
    esES = { TELEPORT = "Teletransporte", TELEPORT_SOON = "Teletransporte pronto", BACK = "De vuelta en la sala", BACK_SOON = "Vuelta a la sala pronto" },
})

local PLAGUE_CLOUD, TELEPORT = 30122, 46573
local ROOM_FIRST, ROOM, DANCE = 90, 88, 45
local warnTeleportSoon = mod:NewAnnounce("custom", TELEPORT, { key = "teleport_soon", text = function(m) return m.L.TELEPORT_SOON end })
local warnTeleport     = mod:NewAnnounce("custom", TELEPORT, { key = "teleport_now", text = function(m) return m.L.TELEPORT end })
local warnBackSoon     = mod:NewAnnounce("custom", PLAGUE_CLOUD, { key = "back_soon", text = function(m) return m.L.BACK_SOON end })
local warnBack         = mod:NewAnnounce("custom", PLAGUE_CLOUD, { key = "back_now", text = function(m) return m.L.BACK end })
local timerTeleport    = mod:NewTimer("custom", ROOM_FIRST, TELEPORT, { key = "timer_teleport", text = function(m) return m.L.TELEPORT end })
local timerDance       = mod:NewTimer("active", DANCE, PLAGUE_CLOUD)

local DancePhase

-- time: lo que queda de la fase
local function RoomPhase(self, time)
    timerTeleport:Start(time)
    if time > 10 then warnTeleportSoon:Schedule(time - 10) end
    warnTeleport:Schedule(time)
    self:Schedule(time, DancePhase, DANCE)
end

DancePhase = function(self, time)
    timerDance:Start(time)
    if time > 10 then warnBackSoon:Schedule(time - 10) end
    warnBack:Schedule(time)
    self:Schedule(time, RoomPhase, ROOM)
end

function mod:OnCombatStart(delay)
    -- con el combate empezado (delay) se busca en que punto del ciclo va
    local left = ROOM_FIRST - delay
    local dancing = false
    while left <= 0 do
        dancing = not dancing
        left = left + (dancing and DANCE or ROOM)
    end
    if dancing then DancePhase(self, left) else RoomPhase(self, left) end
end
end)
