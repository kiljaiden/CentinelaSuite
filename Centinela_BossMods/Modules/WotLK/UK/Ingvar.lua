-- Centinela 6: UK_Ingvar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardeKeep/IngvarThePlunderer.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UK_Ingvar", "UK", function()
local mod = C:NewMod("UK_Ingvar")
mod:SetInstance("UK", "ingvar")
mod:SetYells({
    enUS = { YellCombatEnd = "No! I can do... better! I can..." },
    esES = { YellCombatEnd = "¡No! Puedo hacerlo... ¡mejor! Puedo..." },
})
mod:SetKillYell("YellCombatEnd")

local warn1 = mod:NewAnnounce("target", 42730)
local spec2 = mod:NewSpecial("stop", 42729)
local spec3 = mod:NewSpecial("spell", 42723, { default = C.RoleFilter("tank") })
local timer4 = mod:NewTimer("cast", 3, 42723)
local timer5 = mod:NewTimer("cd", 13, 42723)
local timer6 = mod:NewTimer("target", 10, 42723)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(15)
end

mod:On("SPELL_CAST_START", { 42723, 42669, 59706 }, function(self, args)
    spec3:Show()
    timer4:Start()
    timer5:Start()
end)

mod:On("SPELL_CAST_START", { 42708, 42729, 59708, 59734 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 42730, 59735 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 42730, 59735 }, function(self, args)
    timer6:Stop()
end)
end)
