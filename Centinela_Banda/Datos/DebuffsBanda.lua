--[[
    Centinela Marcos de Banda - debuffs de banda (idea de Grid2 RaidDebuffs; datos escritos de cero)
    Por instancia: nombres de zona (español e inglés) y los perjuicios importantes con su prioridad
    (más alta = gana en el icono central). Se comparan por NOMBRE del hechizo, así valen todas las dificultades.
    Si algún ID no existe en el servidor, simplemente se ignora. Se pueden añadir más desde las opciones.
]]
local _, NS = ...

NS.DEBUFFS_BANDA = {
    -- ===================== WotLK =====================
    {
        key = "ICC", nombre = "Ciudadela de la Corona de Hielo",
        zonas = { "Ciudadela de la Corona de Hielo", "Icecrown Citadel" },
        hechizos = {
            69065, 90,  -- Empalado (Tuétano)
            69146, 60,  -- Llama de escarcha
            71289, 95,  -- Dominar mente (Lady)
            71001, 50,  -- Muerte y descomposición
            71237, 70,  -- Maldición de torpor
            72293, 80,  -- Marca del campeón caído (Libramorte)
            72385, 60,  -- Sangre hirviente
            72410, 50,  -- Runa de sangre
            69279, 90,  -- Espora de gas (Panzachancro)
            69240, 70,  -- Gas vil
            72219, 60,  -- Hinchazón gástrica
            69674, 95,  -- Infección mutada (Carapútrea)
            69508, 50,  -- Rociada de moco
            70672, 90,  -- Hinchazón gaseosa (Putricidio)
            70447, 85,  -- Adhesivo de moco volátil
            70911, 95,  -- Peste desatada
            72451, 70,  -- Peste mutada
            71278, 60,  -- Gas asfixiante
            72999, 70,  -- Prisión de las Sombras (Príncipes)
            71822, 50,  -- Resonancia de las Sombras
            70867, 80,  -- Esencia de la Reina de Sangre
            70877, 90,  -- Sed de sangre frenética
            70923, 100, -- Frenesí incontrolable
            71340, 95,  -- Pacto de los Caídos Oscuros
            71861, 85,  -- Sombras enjambre
            70633, 60,  -- Rociada de tripas (Valithria)
            70751, 50,  -- Corrosión
            69766, 70,  -- Inestabilidad (Sindragosa)
            70106, 60,  -- Helado hasta los huesos
            70128, 75,  -- Bufido místico
            70126, 100, -- Señal de escarcha
            69762, 90,  -- Magia desencadenada
            70337, 100, -- Peste necrótica (Rey Exánime)
            70541, 70,  -- Infestar
            72743, 90,  -- Profanar
            68980, 95,  -- Cosechar alma
            69409, 85,  -- Segador de almas
        },
    },
    {
        key = "RS", nombre = "El Sagrario Rubí",
        zonas = { "El Sagrario Rubí", "The Ruby Sanctum" },
        hechizos = {
            74562, 100, -- Combustión ardiente (Halion)
            74792, 100, -- Consumo de alma
            74505, 60,  -- Marca enervante (Baltharus)
            74456, 80,  -- Conflagración (Saviana)
            74367, 60,  -- Hender armadura (Zarithrian)
        },
    },
    {
        key = "TOC", nombre = "Prueba del Cruzado",
        zonas = { "Prueba del Cruzado", "Trial of the Crusader", "Prueba del Gran Cruzado" },
        hechizos = {
            66331, 60,  -- Empalar (Gormok)
            66406, 80,  -- ¡Snoboleado!
            66823, 80,  -- Toxina paralizante (Fauceácida)
            66869, 80,  -- Bilis ardiente (Aterraescama)
            66689, 70,  -- Aliento ártico (Aullahielo)
            66197, 90,  -- Llama de la Legión (Jaraxxus)
            66237, 95,  -- Incinerar carne
            66334, 60,  -- Beso de la Señora
            65950, 70,  -- Toque de Luz (Gemelas)
            66001, 70,  -- Toque de Oscuridad
            66013, 90,  -- Frío penetrante (Anub'arak)
            67574, 100, -- Perseguido por Anub'arak
            66012, 60,  -- Tajo helado
        },
    },
    {
        key = "ULD", nombre = "Ulduar",
        zonas = { "Ulduar" },
        hechizos = {
            62717, 80,  -- Olla de escoria (Ignis)
            63024, 95,  -- Bomba de gravedad (Desarmador XT-002)
            63018, 95,  -- Luz abrasadora
            64290, 80,  -- Agarre de piedra (Kologarn)
            63355, 50,  -- Triturar armadura
            61888, 60,  -- Poder abrumador (Asamblea de Hierro)
            61903, 70,  -- Puñetazo de fusión
            62469, 50,  -- Congelar (Hodir)
            61969, 100, -- Congelación instantánea
            62130, 60,  -- Golpe desequilibrante (Thorim)
            62283, 90,  -- Raíces de hierro (Freya)
            62589, 90,  -- Furia de la naturaleza
            63666, 70,  -- Proyectil de napalm (Mimiron)
            63276, 95,  -- Marca del Sin Rostro (Vezax)
            63830, 90,  -- Malestar de la mente (Yogg-Saron)
            63138, 70,  -- Fervor de Sara
            64125, 100, -- Estrujar
            63802, 80,  -- Vínculo cerebral
        },
    },
    {
        key = "NAXX", nombre = "Naxxramas",
        zonas = { "Naxxramas" },
        hechizos = {
            28622, 100, -- Trampa de telaraña (Maexxna)
            28169, 95,  -- Inyección mutante (Grobbulus)
            25646, 60,  -- Herida mortal (Gluth)
            29213, 70,  -- Maldición del Pestífero (Noth)
            28796, 50,  -- Descarga de veneno (Faerlina)
            28522, 100, -- Descarga de hielo (Sapphiron)
            28542, 70,  -- Drenaje de vida
            27808, 100, -- Explosión de Escarcha (Kel'Thuzad)
            27819, 90,  -- Detonar maná
            28410, 95,  -- Cadenas de Kel'Thuzad
        },
    },
    {
        key = "EOE", nombre = "El Ojo de la Eternidad",
        zonas = { "El Ojo de la Eternidad", "The Eye of Eternity" },
        hechizos = { 56272, 60 },       -- Aliento arcano (Malygos)
    },
    {
        key = "OS", nombre = "El Sagrario Obsidiana",
        zonas = { "El Sagrario Obsidiana", "The Obsidian Sanctum" },
        hechizos = { 57491, 60 },       -- Tsunami de llamas
    },
    {
        key = "VOA", nombre = "La Cámara de Archavon",
        zonas = { "La Cámara de Archavon", "Vault of Archavon" },
        hechizos = { 72090, 60, 66684, 60 },  -- Orbe congelado (Toravon), Brasa en llamas (Koralon)
    },
    -- ===================== TBC =====================
    {
        key = "SWP", nombre = "Meseta de La Fuente del Sol",
        zonas = { "Meseta de La Fuente del Sol", "Sunwell Plateau" },
        hechizos = {
            46394, 80,  -- Quemar (Brutallus)
            45150, 60,  -- Tajo de meteoro
            45665, 90,  -- Encapsular (Brumavil)
            45342, 90,  -- Conflagración (Gemelas)
            45347, 70,  -- Tocado por la oscuridad
            45348, 70,  -- Tocado por las llamas
            45996, 80,  -- Oscuridad (M'uru)
            45641, 100, -- Flor de fuego (Kil'jaeden)
        },
    },
    {
        key = "BT", nombre = "El Templo Oscuro",
        zonas = { "El Templo Oscuro", "Black Temple" },
        hechizos = {
            39837, 90,  -- Espina empaladora (Najentus)
            40251, 100, -- Sombra de la muerte (Teron)
            41001, 90,  -- Atracción fatal (Shahraz)
            41917, 100, -- Maligno de las sombras parasitario (Illidan)
        },
    },
    {
        key = "HYJAL", nombre = "La Batalla del Monte Hyjal",
        zonas = { "La Batalla del Monte Hyjal", "Hyjal Summit" },
        hechizos = { 31944, 80, 31347, 100, 31972, 70 },   -- Fuego maldito, Fatalidad (Azgalor), Agarre (Archimonde)
    },
    {
        key = "SSC", nombre = "Caverna Santuario Serpiente",
        zonas = { "Caverna Santuario Serpiente", "Serpentshrine Cavern" },
        hechizos = { 38280, 100 },      -- Carga estática (Vashj)
    },
    {
        key = "TK", nombre = "El Castillo de la Tempestad",
        zonas = { "El Ojo", "The Eye", "El Castillo de la Tempestad", "Tempest Keep" },
        hechizos = { 42783, 100 },      -- Cólera del Astromante (Solarian)
    },
    {
        key = "KARA", nombre = "Karazhan",
        zonas = { "Karazhan" },
        hechizos = { 37066, 70, 29522, 80, 30843, 90 },   -- Garrote (Moroes), Fuego Sagrado (Doncella), Debilitar (Príncipe)
    },
}

-- Índice por zona -> lista de instancias (se completa al cargar)
NS.DEBUFFS_POR_ZONA = {}
for _, inst in ipairs(NS.DEBUFFS_BANDA) do
    for _, z in ipairs(inst.zonas) do NS.DEBUFFS_POR_ZONA[z] = inst end
end
