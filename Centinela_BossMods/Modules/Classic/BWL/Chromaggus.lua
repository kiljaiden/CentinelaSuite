-- Centinela 6: BWL_Chromaggus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Chromaggus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Chromaggus", "BWL", function()
local mod = C:NewMod("BWL_Chromaggus")
mod:SetInstance("BWL", "dracos")
mod:SetYells({
    enUS = { VulnEmote = "flinches as its skin shimmers." },
    esES = { VulnEmote = "se estremece mientras su piel empieza a brillar." },
})
mod:SetLocale({
    enUS = { TimerVulnCD = "Vulnerability CD" },
    esES = { TimerVulnCD = "TdR de Vulnerabilidad" },
})

local warn1 = mod:NewAnnounce("spell", 23155, { default = false })
local warn2 = mod:NewAnnounce("spell", 23169, { default = false })
local warn3 = mod:NewAnnounce("spell", 23153, { default = false })
local warn4 = mod:NewAnnounce("spell", 23154, { default = false })
local warn5 = mod:NewAnnounce("spell", 23128)
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase2_6", text = "2" })
local warn7 = mod:NewAnnounce("count", 23174)
local spec8 = mod:NewSpecial("you", 23170)
local spec9 = mod:NewSpecial("dispel", 23128)
local timer10 = mod:NewTimer("active", 8, 23128)
local timer11 = mod:NewTimer("custom", 17, nil, { key = "custom_TimerVulnCD", text = function(m) return m.L.TimerVulnCD end })

mod:On("SPELL_AURA_APPLIED", { 23155 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
    if args:IsPlayer() and self:Throttle("warn7_Show", 3) then warn7:Show(self:Count("warn7")) end
end)

mod:On("SPELL_AURA_APPLIED", { 23169 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
    if args:IsPlayer() and self:Throttle("warn7_Show", 3) then warn7:Show(self:Count("warn7")) end
end)

mod:On("SPELL_AURA_APPLIED", { 23153 }, function(self, args)
    if self:Throttle("warn3_Show", 3) then warn3:Show() end
    if args:IsPlayer() and self:Throttle("warn7_Show", 3) then warn7:Show(self:Count("warn7")) end
end)

mod:On("SPELL_AURA_APPLIED", { 23154 }, function(self, args)
    if self:Throttle("warn4_Show", 3) then warn4:Show() end
    if args:IsPlayer() and self:Throttle("warn7_Show", 3) then warn7:Show(self:Count("warn7")) end
end)

mod:On("SPELL_AURA_APPLIED", { 23170 }, function(self, args)
    if args:IsPlayer() then spec8:Show() end
    if args:IsPlayer() then warn7:Show(self:Count("warn7")) end
end)

mod:On("SPELL_AURA_APPLIED", { 23128 }, function(self, args)
    spec9:Show(args and args.destName)
    warn5:Show()
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 23537 }, function(self, args)
    warn6:Show("2")
end)

mod:On("SPELL_AURA_REMOVED", { 23128 }, function(self, args)
    timer10:Stop()
end)

mod:OnEmote("VulnEmote", function(self)
    local args = nil
    timer11:Start()
end)
end)
