-- Centinela 6: DIRE_ChoRush (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/DireMaul/ChoRush.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DIRE_ChoRush", "DIRE", function()
local mod = C:NewMod("DIRE_ChoRush")
mod:SetInstance("DIRE", "norte")
mod:SetYells({
    enUS = { Defeat = "The king is dead - OH NOES!  Summon Mizzle da Crafty!  He knows what to do next!" },
    esES = {  },
})
mod:SetKillYell("Defeat")

local spec1 = mod:NewSpecial("interrupt", 86620)

mod:On("SPELL_CAST_START", { 86620 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)
