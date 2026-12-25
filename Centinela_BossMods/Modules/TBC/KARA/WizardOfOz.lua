-- Centinela 6: KARA_WizardOfOz (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/WizardOfOz.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_WizardOfOz", "KARA", function()
local mod = C:NewMod("KARA_WizardOfOz")
mod:SetInstance("KARA", "opera")
mod:SetYells({
    enUS = { DBM_OZ_YELL_ROAR = "I'm not afraid a' you! Do you wanna' fight? Huh, do ya'? C'mon! I'll fight ya' with both paws behind my back!", DBM_OZ_YELL_STRAWMAN = "Now what should I do with you? I simply can't make up my mind.", DBM_OZ_YELL_TINHEAD = "I could really use a heart. Say, can I have yours?", DBM_OZ_YELL_CRONE = "Woe to each and every one of you, my pretties!", DBM_OZ_YELL_DOROTHEE = "Oh Tito, we simply must find a way home! The old wizard could be our only hope! Strawman, Roar, Tinhead, will you - wait... oh golly, look we have visitors!" },
    esES = { DBM_OZ_YELL_ROAR = "¡No os tengo miedo! ¿Queréis pelea? ¿Eh? ¡Vamos, con las garras a la espalda os reto!", DBM_OZ_YELL_STRAWMAN = "¿Ahora que tengo que hacer contigo? No me puedo decidir.", DBM_OZ_YELL_TINHEAD = "¿Me vendría bien un corazón Digamos, ¿el tuyo?", DBM_OZ_YELL_CRONE = "¡Pronto acabará todo!", DBM_OZ_YELL_DOROTHEE = "¡Oh, Tito, solo tenemos que buscar la manera de volver a casa! ¡El viejo zahorí puede ser nuestra única esperanza! Espantapájaros, Rugido, Cabezalata, podeis- esperad... ¡Oh, caray, mirad tenemos visita!" },
})
mod:SetPullYell("DBM_OZ_YELL_DOROTHEE")
mod:SetLocale({
    enUS = { DBM_OZ_WARN_ROAR = "Roar", DBM_OZ_WARN_STRAWMAN = "Strawman", DBM_OZ_WARN_TINHEAD = "Tinhead", DBM_OZ_WARN_TITO = "Tito", DBM_OZ_WARN_CRONE = "The Crone" },
    esES = { DBM_OZ_WARN_ROAR = "Rugido", DBM_OZ_WARN_STRAWMAN = "Espantapájaros", DBM_OZ_WARN_TINHEAD = "Cabezalata", DBM_OZ_WARN_TITO = "Tito", DBM_OZ_WARN_CRONE = "La Vieja Bruja" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_DBM_OZ_WARN_ROAR", text = function(m) return m.L.DBM_OZ_WARN_ROAR end })
local warn2 = mod:NewAnnounce("custom", nil, { key = "custom_DBM_OZ_WARN_STRAWMAN", text = function(m) return m.L.DBM_OZ_WARN_STRAWMAN end })
local warn3 = mod:NewAnnounce("custom", nil, { key = "custom_DBM_OZ_WARN_TINHEAD", text = function(m) return m.L.DBM_OZ_WARN_TINHEAD end })
local warn4 = mod:NewAnnounce("custom", nil, { key = "custom_DBM_OZ_WARN_TITO", text = function(m) return m.L.DBM_OZ_WARN_TITO end })
local warn5 = mod:NewAnnounce("custom", nil, { key = "custom_DBM_OZ_WARN_CRONE", text = function(m) return m.L.DBM_OZ_WARN_CRONE end })
local warn6 = mod:NewAnnounce("spell", 31013)
local warn7 = mod:NewAnnounce("target", 31046)
local warn8 = mod:NewAnnounce("spell", 32337)
local timer9 = mod:NewTimer("cd", 19, 31013)
local timer10 = mod:NewTimer("custom", 12, 5209, { key = "custom_DBM_OZ_WARN_ROAR", text = function(m) return m.L.DBM_OZ_WARN_ROAR end })
local timer11 = mod:NewTimer("custom", 21, nil, { key = "custom_DBM_OZ_WARN_STRAWMAN", text = function(m) return m.L.DBM_OZ_WARN_STRAWMAN end, icon = "Interface\\Icons\\Inv_helmet_34" })
local timer12 = mod:NewTimer("custom", 29, nil, { key = "custom_DBM_OZ_WARN_TINHEAD", text = function(m) return m.L.DBM_OZ_WARN_TINHEAD end, icon = "Interface\\Icons\\Inv_helmet_02" })

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(12 - delay)
    timer11:Start(21 - delay)
    timer12:Start(29 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 31046 }, function(self, args)
    warn7:Show((args and args.destName))
end)

mod:On("SPELL_CAST_START", { 31014 }, function(self, args)
    warn4:Schedule(1)
end)

mod:On("SPELL_CAST_START", { 32337 }, function(self, args)
    warn8:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 31013 }, function(self, args)
    warn6:Show()
    timer9:Start()
end)

mod:OnYell("DBM_OZ_YELL_ROAR", function(self)
    local args = nil
    warn1:Show()
end)

mod:OnYell("DBM_OZ_YELL_STRAWMAN", function(self)
    local args = nil
    warn2:Show()
end)

mod:OnYell("DBM_OZ_YELL_TINHEAD", function(self)
    local args = nil
    warn3:Show()
end)

mod:OnYell("DBM_OZ_YELL_CRONE", function(self)
    local args = nil
    warn5:Show()
end)
end)
