--[[
    Centinela Damage Meter - datos de hechizos de 3.3.5a (listas propias).
    Se guardan por NOMBRE localizado (todos los rangos de un hechizo comparten nombre); se rellenan al entrar.
]]
local _, NS = ...
local M = NS.M

-------------------------------------------------------------------------------
-- Escudos que absorben daño. prio: el juego gasta antes el de número menor.
-- school: solo absorbe esa escuela (máscara); magic: solo daño mágico.
-- ignore: escudo de encuentro (no es de un jugador): lo absorbido no se apunta a nadie.
-------------------------------------------------------------------------------
local SHIELDS = {
    [65686] = { prio = 0, ignore = true, school = 0x04 },  -- Esencia de luz (Gemelas Val'kyr)
    [65684] = { prio = 0, ignore = true, school = 0x20 },  -- Esencia oscura (Gemelas Val'kyr)
    [6143]  = { prio = 1, school = 0x10 },  -- Custodia de Escarcha
    [543]   = { prio = 1, school = 0x04 },  -- Custodia de Fuego
    [6229]  = { prio = 1, school = 0x20 },  -- Custodia de las Sombras
    [58597] = { prio = 2 },                 -- Escudo sagrado
    [28527] = { prio = 2 },                 -- Flor vil
    [47753] = { prio = 3 },                 -- Égida divina
    [64413] = { prio = 3 },                 -- Protección de los Reyes Antiguos (Val'anyr)
    [17]    = { prio = 4 },                 -- Palabra de poder: escudo
    [11426] = { prio = 5 },                 -- Barrera de hielo
    [1463]  = { prio = 5 },                 -- Escudo de maná
    [7812]  = { prio = 5 },                 -- Sacrificio (abisario)
    [48707] = { prio = 6, magic = true },   -- Caparazón antimagia
    [51052] = { prio = 6, magic = true },   -- Zona antimagia
    [62606] = { prio = 7, school = 0x01 },  -- Defensa salvaje
    [71586] = { prio = 7 },                 -- Piel endurecida (Llave esquelética corroída)
    [60218] = { prio = 7 },                 -- Esencia de telaraña
    [57350] = { prio = 7 },                 -- Barrera ilusoria
    [70845] = { prio = 7 },                 -- Estoicismo
    [55019] = { prio = 7 },                 -- Escudo sónico
    [31771] = { prio = 7 },                 -- Caparazón de disuasión
    [29506] = { prio = 7 },                 -- Caparazón del Excavador
}

-------------------------------------------------------------------------------
-- Cooldowns importantes (modo «CD usados»)
-------------------------------------------------------------------------------
local COOLDOWNS = {
    2825, 32182,                                   -- Ansia de sangre, Heroísmo
    33206, 47788, 64843, 64901, 10060, 34433, 47585, -- sacerdote
    6940, 1022, 64205, 31821, 633, 642, 498, 31884, 54428, -- paladín
    871, 12975, 1719, 46924, 55694, 20230,          -- guerrero
    48792, 42650, 51052, 55233, 51271, 49016, 48707, 49028, -- caballero de la Muerte
    61336, 22812, 740, 29166, 20484, 50334, 17116,  -- druida
    16190, 30823, 51533, 16188, 2894,               -- chamán
    5277, 31224, 57934, 13750, 51690,               -- pícaro
    34477, 19263, 19574, 3045,                      -- cazador
    45438, 12051, 12472, 12042, 11958, 55342,       -- mago
    47241, 18708, 29858, 698,                       -- brujo
}

-------------------------------------------------------------------------------
-- Especialización por hechizo propio (idea de Details): el icono de la barra pasa a la rama
-------------------------------------------------------------------------------
local SPECS = {
    -- guerrero
    { 47486, "Interface\\Icons\\Ability_Warrior_SavageBlow" },       -- Golpe mortal (Armas)
    { 23881, "Interface\\Icons\\Ability_Warrior_InnerRage" },        -- Sed de sangre (Furia)
    { 20243, "Interface\\Icons\\Ability_Warrior_DefensiveStance" },  -- Devastar (Protección)
    -- paladín
    { 20473, "Interface\\Icons\\Spell_Holy_HolyBolt" },              -- Choque Sagrado (Sagrado)
    { 53595, "Interface\\Icons\\Spell_Holy_DevotionAura" },          -- Martillo del honrado (Protección)
    { 31935, "Interface\\Icons\\Spell_Holy_DevotionAura" },          -- Escudo de vengador
    { 53385, "Interface\\Icons\\Spell_Holy_AuraOfLight" },           -- Tormenta divina (Reprensión)
    { 35395, "Interface\\Icons\\Spell_Holy_AuraOfLight" },           -- Golpe de cruzado
    -- cazador
    { 19574, "Interface\\Icons\\Ability_Hunter_BeastTaming" },       -- Cólera de las bestias
    { 53209, "Interface\\Icons\\Ability_Marksmanship" },             -- Disparo de quimera
    { 53301, "Interface\\Icons\\Ability_Hunter_SwiftStrike" },       -- Disparo explosivo
    -- pícaro
    { 1329,  "Interface\\Icons\\Ability_Rogue_Eviscerate" },         -- Mutilar
    { 51690, "Interface\\Icons\\Ability_BackStab" },                 -- Ola de asesinatos
    { 13877, "Interface\\Icons\\Ability_BackStab" },                 -- Aluvión de acero
    { 16511, "Interface\\Icons\\Ability_Stealth" },                  -- Hemorragia
    { 51713, "Interface\\Icons\\Ability_Stealth" },                  -- Danza de las Sombras
    -- sacerdote
    { 47540, "Interface\\Icons\\Spell_Holy_WordFortitude" },         -- Penitencia (Disciplina)
    { 33206, "Interface\\Icons\\Spell_Holy_WordFortitude" },         -- Supresión de dolor
    { 34861, "Interface\\Icons\\Spell_Holy_GuardianSpirit" },        -- Círculo de sanación (Sagrado)
    { 47788, "Interface\\Icons\\Spell_Holy_GuardianSpirit" },        -- Espíritu guardián
    { 15407, "Interface\\Icons\\Spell_Shadow_ShadowWordPain" },      -- Tortura mental (Sombras)
    { 34914, "Interface\\Icons\\Spell_Shadow_ShadowWordPain" },      -- Toque vampírico
    -- caballero de la Muerte
    { 55050, "Interface\\Icons\\Spell_Deathknight_BloodPresence" },  -- Golpe en el corazón (Sangre)
    { 49143, "Interface\\Icons\\Spell_Deathknight_FrostPresence" },  -- Golpe de Escarcha (Escarcha)
    { 49184, "Interface\\Icons\\Spell_Deathknight_FrostPresence" },  -- Explosión aullante
    { 55090, "Interface\\Icons\\Spell_Deathknight_UnholyPresence" }, -- Golpe de la Plaga (Profano)
    -- chamán
    { 51490, "Interface\\Icons\\Spell_Nature_Lightning" },           -- Tormenta de truenos (Elemental)
    { 17364, "Interface\\Icons\\Spell_Nature_LightningShield" },     -- Golpe de tormenta (Mejora)
    { 60103, "Interface\\Icons\\Spell_Nature_LightningShield" },     -- Latigazo de lava
    { 61295, "Interface\\Icons\\Spell_Nature_MagicImmunity" },       -- Mareas vivas (Restauración)
    { 974,   "Interface\\Icons\\Spell_Nature_MagicImmunity" },       -- Escudo de tierra
    -- mago
    { 44425, "Interface\\Icons\\Spell_Holy_MagicalSentry" },         -- Tromba Arcana (Arcano)
    { 44457, "Interface\\Icons\\Spell_Fire_FireBolt02" },            -- Bomba viva (Fuego)
    { 11366, "Interface\\Icons\\Spell_Fire_FireBolt02" },            -- Piroexplosión
    { 44572, "Interface\\Icons\\Spell_Frost_FrostBolt02" },          -- Congelación profunda (Escarcha)
    -- brujo
    { 48181, "Interface\\Icons\\Spell_Shadow_DeathCoil" },           -- Poseer (Aflicción)
    { 30108, "Interface\\Icons\\Spell_Shadow_DeathCoil" },           -- Aflicción inestable
    { 47241, "Interface\\Icons\\Spell_Shadow_Metamorphosis" },       -- Metamorfosis (Demonología)
    { 50796, "Interface\\Icons\\Spell_Shadow_RainOfFire" },          -- Descarga de caos (Destrucción)
    { 17962, "Interface\\Icons\\Spell_Shadow_RainOfFire" },          -- Conflagrar
    -- druida
    { 48505, "Interface\\Icons\\Spell_Nature_StarFall" },            -- Lluvia de estrellas (Equilibrio)
    { 33831, "Interface\\Icons\\Spell_Nature_StarFall" },            -- Fuerza de la naturaleza
    { 33878, "Interface\\Icons\\Ability_Racial_BearForm" },          -- Destrozar (oso) (Feral)
    { 33876, "Interface\\Icons\\Ability_Racial_BearForm" },          -- Destrozar (felino)
    { 48438, "Interface\\Icons\\Spell_Nature_HealingTouch" },        -- Crecimiento salvaje (Restauración)
    { 18562, "Interface\\Icons\\Spell_Nature_HealingTouch" },        -- Alivio presto
}

M.shieldByName = {}     -- nombre -> datos del escudo (con .id)
M.cooldownNames = {}    -- nombre -> id
M.specByName = {}       -- nombre -> icono de la rama

function M:BuildSpellLists()
    for id, data in pairs(SHIELDS) do
        local name = GetSpellInfo(id)
        if name then
            data.id = id
            M.shieldByName[name] = data
        end
    end
    for _, id in ipairs(COOLDOWNS) do
        local name = GetSpellInfo(id)
        if name then M.cooldownNames[name] = id end
    end
    for _, s in ipairs(SPECS) do
        local name = GetSpellInfo(s[1])
        if name then M.specByName[name] = s[2] end
    end
end

-- Iconos de clase
M.CLASS_TEX = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"
