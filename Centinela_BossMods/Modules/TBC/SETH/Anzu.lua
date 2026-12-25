-- Centinela 6: SETH_Anzu (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_SethekkHalls/Anzu.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SETH_Anzu", "SETH", function()
local mod = C:NewMod("SETH_Anzu")
mod:SetInstance("SETH", "recorrido")
mod:SetYells({
    enUS = { BirdStone = "returns to stone." },
    esES = { BirdStone = "ha vuelto a la piedra." },
})

local warn1 = mod:NewAnnounce("target", 40321)
local warn2 = mod:NewAnnounce("target", 40303)
local spec3 = mod:NewSpecial("spell", 40184)
local timer4 = mod:NewTimer("cast", 5, 40184)
local timer5 = mod:NewTimer("active", 6, 40184)
local timer6 = mod:NewTimer("target", 6, 40321)
local timer7 = mod:NewTimer("target", 8, 40303)
local timer8 = mod:NewTimer("cd", 30, 40184)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start()
end

mod:On("SPELL_CAST_START", { 40184 }, function(self, args)
    spec3:Show()
    timer4:Start()
    timer8:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 40321 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 40184 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 40303 }, function(self, args)
    warn2:Show((args and args.destName))
    timer7:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 40303 }, function(self, args)
    timer7:Stop(args and args.destName)
end)
end)
