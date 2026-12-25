--[[
    Centinela Boss Mods - NPC importantes de cada encuentro (los que salen bajo el marco del jefe, UI\Adds.lua)
      [id de criatura] = prioridad (1 = arriba)   o   { prioridad, segundos sin noticias para quitarlo }
    Los de esta lista salen en cuanto aparecen. Los demás enemigos del encuentro (y los de Classic, TBC y mazmorras)
    los añade solo la detección automática cuando alguien del grupo los tiene en objetivo.
    IDs comprobados con la base de criaturas de Questie (WotLK).
]]
local BM = Centinela.BM

BM.ADDS = {
    -- Ciudadela de la Corona de Hielo
    [36609] = 1, [37698] = 2, [36701] = 1, [36824] = 1,                     -- Rey Exánime: Val'kyr, horror, espíritu enfurecido, celador
    [37799] = { 4, 40 }, [39190] = { 4, 40 }, [36633] = { 3, 8 },           --   espíritus viles y malvados (flotan un rato), esferas de hielo
    [37695] = { 5, 15 },                                                    --   necrófagos de la fase 1
    [36619] = 1, [38711] = 1, [38712] = 1,                                  -- Tuétano: púas de hueso
    [37949] = 2, [38010] = 2, [38136] = 1, [37890] = 3, [38009] = 3, [38135] = 1,   -- Susurramuerte: adeptos y fanáticos
    [38508] = 1,                                                            -- Libramorte: bestias de sangre
    [36899] = 1, [36897] = 3,                                               -- Carapútrea: moco grande y pequeños
    [37697] = 1, [37562] = 1,                                               -- Putricidio: moco volátil, nube de gas
    [38454] = 1, [38369] = 2,                                               -- Príncipes: bomba cinética, núcleo oscuro
    [36791] = 1, [37863] = 2, [37868] = 2, [37886] = 3, [37934] = 4,        -- Valithria: esqueleto, supresor, archimago, abominación, zombi
    [36980] = 1,                                                            -- Sindragosa: tumbas de hielo
    -- Sagrario Rubí
    [39814] = 1, [40681] = 1, [40683] = { 3, 10 },                          -- Zarithrian; Halion: inferno viviente y ascuas
    -- Prueba del Cruzado
    [34800] = 1, [34826] = 1, [34825] = 1, [34813] = 1, [34815] = 2, [34607] = 1,
    -- Ulduar
    [33121] = 1,                                                            -- Ignis: ensamblajes
    [33846] = 1, [33388] = 2, [33453] = 2,                                  -- Tajoescama
    [33329] = 1, [34004] = 1, [33344] = 2, [33346] = 2,                     -- XT-002: corazón, chispa, machacador, bombabot
    [32933] = 1, [32934] = 1,                                               -- Kologarn: brazos
    [34035] = 1, [34014] = 2,                                               -- Auriaya: defensor feral, centinelas
    [32916] = 1, [32919] = 1, [33202] = 1, [33203] = 1, [32918] = 3,        -- Freya
    [34057] = 1,                                                            -- Mimiron: robot de asalto
    [33524] = 1,                                                            -- Vezax: ánimus de saronita
    [33136] = 2, [33966] = 1, [33983] = 1, [33985] = 1, [33988] = 1, [33943] = 2,   -- Yogg-Saron
    [32955] = 1, [33052] = 1, [34097] = 2,                                  -- Algalon
    -- Naxxramas
    [16573] = 1, [16486] = 1, [16506] = 1, [16505] = 2, [16803] = 1, [16429] = 2, [16428] = 2, [16441] = 1,
    -- Sagrario Obsidiana, Ojo de la Eternidad, Onyxia y Cámara de Archavon
    [31218] = 1, [31219] = 1, [30084] = 1, [30245] = 1, [30249] = 2, [36561] = 1, [33998] = 1, [38456] = 1,
}

-- Enjambres: siempre en una sola fila con su número («Espíritu vil x8»). Los que no están aquí se juntan solos
-- cuando hay más de 4 iguales, menos los de prioridad 1 (Val'kyr, espíritus enfurecidos...), que van uno por fila.
BM.ADDS_GROUP = {
    [37799] = true, [39190] = true, [36633] = true, [37695] = true,      -- Rey Exánime: espíritus viles y malvados, esferas, necrófagos
    [36897] = true, [40683] = true, [32918] = true,      -- mocos pequeños, ascuas de Halion, azotadores de Freya
}
-- Explotan al llegar a su víctima y desaparecen sin morir en el registro: su golpe los da por acabados
BM.ADDS_BURST = { [37799] = true, [39190] = true }
-- Solo se ven mientras llevan a un jugador (las Val'kyr que ya lo soltaron se quedan volando sobre el Rey Exánime)
BM.ADDS_CARRIER = { [36609] = true }
