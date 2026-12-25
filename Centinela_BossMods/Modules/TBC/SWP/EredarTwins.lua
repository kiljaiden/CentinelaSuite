-- Centinela 6: SWP_EredarTwins (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/EredarTwins.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_EredarTwins", "SWP", function()
local mod = C:NewMod("SWP_EredarTwins")
mod:SetInstance("SWP", "salon")
mod:SetBerserk(300)
mod:SetYells({
    enUS = { Nova = "directs Shadow Nova at (.+)%.", Conflag = "directs Conflagration at (.+)%." },
    esES = { Nova = "dirige Nova de las Sombras hacia (.+)%.", Conflag = "dirige Conflagración hacia (.+)%." },
})

local warn1 = mod:NewAnnounce("spell", 45248)
local warn2 = mod:NewAnnounce("target", 45256)
local warn3 = mod:NewAnnounce("target", 45333)
local warn4 = mod:NewAnnounce("target", 45329)
local spec5 = mod:NewSpecial("you", 45333)
local spec6 = mod:NewSpecial("near", 45333)
local say7 = mod:NewSay(45333)
local spec8 = mod:NewSpecial("you", 45329)
local spec9 = mod:NewSpecial("near", 45329)
local say10 = mod:NewSay(45329)
local spec11 = mod:NewSpecial("dispel", 45230)
local spec12 = mod:NewSpecial("stack", 45347, { default = false })
local spec13 = mod:NewSpecial("stack", 45348, { default = false })
local timer14 = mod:NewTimer("next", 10, 45248)
local timer15 = mod:NewTimer("cd", 23.5, 45256)
local timer16 = mod:NewTimer("cd", 22.91, 45333)
local timer17 = mod:NewTimer("cd", 20, 45329)
local timer18 = mod:NewTimer("cast", 3.5, 45333, { default = false })
local timer19 = mod:NewTimer("cast", 3.5, 45329, { default = false })

function mod:OnCombatStart(delay)
    local args = nil
    timer16:Start()
    timer14:Start(10 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 45230 }, function(self, args)
    spec11:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 45347 }, function(self, args)
    if args:IsPlayer() then spec12:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_APPLIED", { 45348 }, function(self, args)
    if args:IsPlayer() then spec13:Show(args and args.amount or 1) end
end)

mod:On("SPELL_DAMAGE", { 45256 }, function(self, args)
    warn2:Show((args and args.destName))
    timer15:Start()
end)

mod:On("SPELL_MISSED", { 45256 }, function(self, args)
    timer15:Start()
end)

mod:On("SPELL_CAST_START", { 45248 }, function(self, args)
    warn1:Show()
    timer14:Start()
end)

mod:On("SPELL_CAST_START", { 45329 }, function(self, args)
    timer19:Start()
    timer17:Start()
end)

mod:On("SPELL_CAST_START", { 45342 }, function(self, args)
    timer18:Start()
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45230 }, function(self, args)
    spec11:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45347 }, function(self, args)
    if args:IsPlayer() then spec12:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45348 }, function(self, args)
    if args:IsPlayer() then spec13:Show(args and args.amount or 1) end
end)

mod:OnEmote("Nova", function(self)
    local args = nil
    timer19:Start()
    timer17:Start()
    spec8:Show()
    say10:Say()
    spec9:Show()
    warn4:Show((args and args.destName))
end)

mod:OnEmote("Conflag", function(self)
    local args = nil
    timer18:Start()
    timer16:Start()
    spec5:Show()
    say7:Say()
    spec6:Show()
    warn3:Show((args and args.destName))
end)
end)
