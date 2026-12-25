-- Centinela 6: ULD_Razorscale (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Razorscale.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Razorscale", "ULD", function()
local mod = C:NewMod("ULD_Razorscale")
mod:SetInstance("ULD", "asedio")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { EmotePhase2 = "is grounded permanently!", YellAir = "Give us a moment to prepare to build the turrets.", YellAir2 = "Fires out! Let's rebuild those turrets!", YellGround = "Move quickly! She won't remain grounded for long!" },
    esES = { EmotePhase2 = "ha aterrizado permanentemente!", YellAir = "Danos un momento para que nos preparemos para construir las torretas.", YellAir2 = "Listos para salir, ¡impedid que esos enanos se peguen a nuestra espalda!", YellGround = "¡Moveos! ¡No seguirá mucho más en el suelo!" },
})
mod:SetLocale({
    enUS = { warnTurretsReadySoon = "Last turret ready in 20 seconds", warnTurretsReady = "Last turret ready", timerTurret1 = "Turret 1", timerTurret2 = "Turret 2", timerTurret3 = "Turret 3", timerTurret4 = "Turret 4", timerGrounded = "On the ground" },
    esES = { warnTurretsReadySoon = "Última torreta lista en 20 s", warnTurretsReady = "Última torreta lista", timerTurret1 = "Torreta 1", timerTurret2 = "Torreta 2", timerTurret3 = "Torreta 3", timerTurret4 = "Torreta 4", timerGrounded = "En tierra" },
})

local warn1 = mod:NewAnnounce("custom", 48642, { key = "custom_warnTurretsReadySoon", text = function(m) return m.L.warnTurretsReadySoon end })
local warn2 = mod:NewAnnounce("custom", 48642, { key = "custom_warnTurretsReady", text = function(m) return m.L.warnTurretsReady end })
local spec3 = mod:NewSpecial("move", 64733)
local timer4 = mod:NewTimer("custom", 54, 48642, { key = "custom_timerTurret1", text = function(m) return m.L.timerTurret1 end })
local timer5 = mod:NewTimer("custom", 75, 48642, { key = "custom_timerTurret2", text = function(m) return m.L.timerTurret2 end })
local timer6 = mod:NewTimer("custom", 96, 48642, { key = "custom_timerTurret3", text = function(m) return m.L.timerTurret3 end })
local timer7 = mod:NewTimer("custom", 117, 48642, { key = "custom_timerTurret4", text = function(m) return m.L.timerTurret4 end })
local warn8 = mod:NewAnnounce("stack", 64771, { default = C.RoleFilter("tank") })
local spec9 = mod:NewSpecial("stack", 64771)
local spec10 = mod:NewSpecial("taunt", 64771)
local timer11 = mod:NewTimer("cd", 20.1, 64021)
local timer12 = mod:NewTimer("cast", 2.5, 64021)
local timer13 = mod:NewTimer("custom", 45, nil, { key = "custom_timerGrounded", text = function(m) return m.L.timerGrounded end })
local timer14 = mod:NewTimer("cd", 10.1, 64771, { default = C.RoleFilter("tank") })

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsDiff("n10")) then warn1:Schedule(54 - delay) end
    if (self:IsDiff("n10")) then warn2:Schedule(75 - delay) end
    if (self:IsDiff("n10")) then timer4:Start(54 - delay) end
    if (self:IsDiff("n10")) then timer5:Start(75 - delay) end
    if not (self:IsDiff("n10")) then warn1:Schedule(96 - delay) end
    if not (self:IsDiff("n10")) then warn2:Schedule(117 - delay) end
    if not (self:IsDiff("n10")) then timer4:Start(54 - delay) end
    if not (self:IsDiff("n10")) then timer5:Start(75 - delay) end
    if not (self:IsDiff("n10")) then timer6:Start(96 - delay) end
    if not (self:IsDiff("n10")) then timer7:Start(117 - delay) end
end

mod:On("SPELL_CAST_START", { 63317, 64021 }, function(self, args)
    timer12:Start()
    timer11:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64771 }, function(self, args)
    if args:IsPlayer() then spec9:Show(args and args.amount or 1) end
    if not args:IsPlayer() then spec10:Show(args and args.destName) end
    if not args:IsPlayer() then warn8:Show(args and args.destName, args and args.amount or 1) end
    warn8:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_DAMAGE", { 64733, 64704 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2.5) then spec3:Show() end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 64821 }, function(self, args)
    timer14:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 64771 }, function(self, args)
    if args:IsPlayer() then spec9:Show(args and args.amount or 1) end
    if not args:IsPlayer() then spec10:Show(args and args.destName) end
    if not args:IsPlayer() then warn8:Show(args and args.destName, args and args.amount or 1) end
    warn8:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_MISSED", { 64733, 64704 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2.5) then spec3:Show() end
end)

mod:OnEmote("EmotePhase2", function(self)
    local args = nil
    timer4:Stop()
    timer5:Stop()
    timer6:Stop()
    timer7:Stop()
    timer13:Stop()
    timer14:Start(19)
end)

mod:OnYell("YellAir", function(self)
    local args = nil
    if (self:IsDiff("n10")) then warn1:Schedule(40) end
    if (self:IsDiff("n10")) then warn2:Schedule(61) end
    if (self:IsDiff("n10")) then timer4:Start(40) end
    if (self:IsDiff("n10")) then timer5:Start(61) end
    if not (self:IsDiff("n10")) then warn1:Schedule(123) end
    if not (self:IsDiff("n10")) then warn2:Schedule(133) end
    if not (self:IsDiff("n10")) then timer4:Start(70) end
    if not (self:IsDiff("n10")) then timer5:Start(91) end
    if not (self:IsDiff("n10")) then timer6:Start(112) end
    if not (self:IsDiff("n10")) then timer7:Start(133) end
end)

mod:OnYell("YellAir2", function(self)
    local args = nil
    if (self:IsDiff("n10")) then warn1:Schedule(40) end
    if (self:IsDiff("n10")) then warn2:Schedule(61) end
    if (self:IsDiff("n10")) then timer4:Start(40) end
    if (self:IsDiff("n10")) then timer5:Start(61) end
    if not (self:IsDiff("n10")) then warn1:Schedule(123) end
    if not (self:IsDiff("n10")) then warn2:Schedule(133) end
    if not (self:IsDiff("n10")) then timer4:Start(70) end
    if not (self:IsDiff("n10")) then timer5:Start(91) end
    if not (self:IsDiff("n10")) then timer6:Start(112) end
    if not (self:IsDiff("n10")) then timer7:Start(133) end
end)

mod:OnYell("YellGround", function(self)
    local args = nil
    timer13:Start()
end)
end)
