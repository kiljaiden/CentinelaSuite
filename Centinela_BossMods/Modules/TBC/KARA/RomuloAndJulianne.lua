-- Centinela 6: KARA_RomuloAndJulianne (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/RomuloAndJulianne.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_RomuloAndJulianne", "KARA", function()
local mod = C:NewMod("KARA_RomuloAndJulianne")
mod:SetInstance("KARA", "opera")
mod:SetYells({
    enUS = { DBM_RJ_PHASE2_YELL = "Come, gentle night; and give me back my Romulo!", RJ_Pull = "What devil art thou, that dost torment me thus?" },
    esES = { DBM_RJ_PHASE2_YELL = "Adelante, gentil noche, ¡devuélveme a mi Romulo!", RJ_Pull = "¿Qué demonio sois que me atormentáis de questa manera?" },
})
mod:SetPullYell("RJ_Pull")

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase3_1", text = "3" })
local warn2 = mod:NewAnnounce("cast", 30878)
local warn3 = mod:NewAnnounce("target", 30841)
local warn4 = mod:NewAnnounce("target", 30887)
local warn5 = mod:NewAnnounce("stack", 30830, { default = C.RoleFilter("tank", "healer") })
local timer6 = mod:NewTimer("cast", 2.5, 30878)
local timer7 = mod:NewTimer("target", 8, 30841)
local timer8 = mod:NewTimer("target", 10, 30887)

mod:On("SPELL_CAST_START", { 30878 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 30822, 30830 }, function(self, args)
    warn5:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED", { 30841 }, function(self, args)
    warn3:Show((args and args.destName))
    timer7:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 30887 }, function(self, args)
    warn4:Show((args and args.destName))
    timer8:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 30841 }, function(self, args)
    timer7:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 30887 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 30822, 30830 }, function(self, args)
    warn5:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 30841 }, function(self, args)
    warn3:Show((args and args.destName))
    timer7:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 30887 }, function(self, args)
    warn4:Show((args and args.destName))
    timer8:Start(nil, args and args.destName)
end)

mod:OnYell("DBM_RJ_PHASE2_YELL", function(self)
    local args = nil
    warn1:Show("3")
end)
end)
