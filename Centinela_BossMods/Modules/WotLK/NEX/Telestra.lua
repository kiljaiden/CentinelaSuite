-- Centinela 6: NEX_Telestra (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheNexus/GrandMagusTelestra.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NEX_Telestra", "NEX", function()
local mod = C:NewMod("NEX_Telestra")
mod:SetInstance("NEX", "salas")
mod:SetYells({
    enUS = { SplitTrigger1 = "There's plenty of me to go around.", SplitTrigger2 = "I'll give you more than you can handle.", MergeTrigger = "Now to finish the job!" },
    esES = { SplitTrigger1 = "¡Tendréis más de lo que podéis soportar!", SplitTrigger2 = "¡Tendréis más de lo que podéis soportar!", MergeTrigger = "Ahora, ¡a terminar el trabajo!" },
})
mod:SetLocale({
    enUS = { WarningSplitNow = "Split", WarningMerge = "Merge" },
    esES = { WarningSplitNow = "Se divide", WarningMerge = "Se une" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_WarningSplitNow", text = function(m) return m.L.WarningSplitNow end })
local warn2 = mod:NewAnnounce("custom", nil, { key = "custom_WarningMerge", text = function(m) return m.L.WarningMerge end })

mod:OnYell("SplitTrigger1", function(self)
    local args = nil
    warn1:Show()
end)

mod:OnYell("SplitTrigger2", function(self)
    local args = nil
    warn1:Show()
end)

mod:OnYell("MergeTrigger", function(self)
    local args = nil
    warn2:Show()
end)
end)
