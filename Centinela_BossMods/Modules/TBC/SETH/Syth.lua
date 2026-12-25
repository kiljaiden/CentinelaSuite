-- Centinela 6: SETH_Syth (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_SethekkHalls/Syth.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SETH_Syth", "SETH", function()
local mod = C:NewMod("SETH_Syth")
mod:SetInstance("SETH", "recorrido")
mod:SetLocale({
    enUS = { warnSummon = "Summon Elementals" },
    esES = { warnSummon = "Invoca elementales",   },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_warnSummon", text = function(m) return m.L.warnSummon end })

mod:On("SPELL_SUMMON", { 33537, 33538, 33539, 33540 }, function(self, args)
    if self:Throttle("warn1_Show", 2.5) then warn1:Show() end
end)
end)
