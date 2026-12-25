-- Centinela 6 - bandas y mazmorras de 3.3.5a en secciones (Ventana de Banda / Mazmorra).
-- GENERADO por tools/gen_jefes6.js con el reparto de tools/secciones.js. No editar a mano.
-- Jefe: "id" (tiene modulo) o { id, name, sinModulo = true } (sin modulo de avisos: la ventana lo cuenta igual;
-- si el id esta en el catalogo del motor, la deteccion la da el modulo generico).
-- final = jefe final de la seccion (nil si varia: Opera de Karazhan). opcionales = pueden no salir (heroico, aleatorios, raros).
-- luacheck: ignore 631
local C = Centinela
C.Secciones = C.Secciones or {}
local S = C.Secciones

-------------------------------------------------------------------------------
-- WotLK
-------------------------------------------------------------------------------
S["ICC"] = { name = "Ciudadela de la Corona de Hielo", nameEn = "Icecrown Citadel", tipo = "raid", exp = "WotLK",
  mapNames = { "Ciudadela de la Corona de Hielo", "Icecrown Citadel" },
  secciones = {
    { key = "inferior", name = "Ciudadela inferior", jefes = { "ICC_Marrowgar", "ICC_Deathwhisper", "ICC_Gunship", "ICC_Saurfang" }, final = "ICC_Saurfang" },
    { key = "plaga", name = "Talleres de la Plaga", jefes = { "ICC_Rotface", "ICC_Festergut", "ICC_Putricide" }, final = "ICC_Putricide" },
    { key = "carmesi", name = "Salas Carmesí", jefes = { "ICC_BloodPrinces", "ICC_BloodQueen" }, final = "ICC_BloodQueen" },
    { key = "alaescarcha", name = "Salas Alaescarcha", jefes = { "ICC_Valithria", "ICC_Sindragosa" }, final = "ICC_Sindragosa" },
    { key = "trono", name = "Trono Helado", jefes = { "ICC_LichKing" }, final = "ICC_LichKing" },
  } }

S["RS"] = { name = "El Sagrario Rubí", nameEn = "The Ruby Sanctum", tipo = "raid", exp = "WotLK",
  mapNames = { "El Sagrario Rubí", "The Ruby Sanctum" },
  secciones = {
    { key = "tenientes", name = "Guardianes del Sagrario", jefes = { "RS_Baltharus", "RS_Saviana", "RS_Zarithrian" }, final = "RS_Zarithrian", opcionales = { "RS_Saviana" } },
    { key = "crepusculo", name = "Reino del Crepúsculo", jefes = { "RS_Halion" }, final = "RS_Halion" },
  } }

S["TOC"] = { name = "Prueba del Cruzado", nameEn = "Trial of the Crusader", tipo = "raid", exp = "WotLK",
  mapNames = { "Prueba del Cruzado", "Trial of the Crusader" },
  secciones = {
    { key = "coliseo", name = "El Coliseo", jefes = { "TOC_Beasts", "TOC_Jaraxxus", "TOC_Champions", "TOC_Twins" }, final = "TOC_Twins" },
    { key = "inframundo", name = "El Inframundo", jefes = { "TOC_Anubarak" }, final = "TOC_Anubarak" },
  } }

S["ULD"] = { name = "Ulduar", nameEn = "Ulduar", tipo = "raid", exp = "WotLK",
  mapNames = { "Ulduar" },
  secciones = {
    { key = "asedio", name = "Antesala del asedio", jefes = { "ULD_Leviathan", "ULD_Ignis", "ULD_Razorscale", "ULD_XT002" }, final = "ULD_XT002", opcionales = { "ULD_Ignis", "ULD_Razorscale" } },
    { key = "antecamara", name = "Antecámara de Ulduar", jefes = { "ULD_Assembly", "ULD_Kologarn", "ULD_Auriaya" }, final = "ULD_Kologarn" },
    { key = "guardianes", name = "Los Guardianes", jefes = { "ULD_Hodir", "ULD_Thorim", "ULD_Freya", "ULD_Mimiron" }, final = "ULD_Mimiron" },
    { key = "locura", name = "Descenso a la locura", jefes = { "ULD_Vezax", "ULD_YoggSaron" }, final = "ULD_YoggSaron" },
    { key = "observatorio", name = "Observatorio Celestial", jefes = { "ULD_Algalon" }, final = "ULD_Algalon", opcionales = { "ULD_Algalon" } },
  } }

S["NAXX"] = { name = "Naxxramas", nameEn = "Naxxramas", tipo = "raid", exp = "WotLK",
  mapNames = { "Naxxramas" },
  secciones = {
    { key = "aracnido", name = "Arrabal Arácnido", jefes = { "NAXX_Anubrekhan", "NAXX_Faerlina", "NAXX_Maexxna" }, final = "NAXX_Maexxna" },
    { key = "peste", name = "Arrabal de la Peste", jefes = { "NAXX_Noth", "NAXX_Heigan", "NAXX_Loatheb" }, final = "NAXX_Loatheb" },
    { key = "militar", name = "Arrabal Militar", jefes = { "NAXX_Razuvious", "NAXX_Gothik", "NAXX_Horsemen" }, final = "NAXX_Horsemen" },
    { key = "ensamblaje", name = "Arrabal de los Abominables", jefes = { "NAXX_Patchwerk", "NAXX_Grobbulus", "NAXX_Gluth", "NAXX_Thaddius" }, final = "NAXX_Thaddius" },
    { key = "escarcha", name = "Guarida de Escarcha", jefes = { "NAXX_Sapphiron", "NAXX_KelThuzad" }, final = "NAXX_KelThuzad" },
  } }

S["OS"] = { name = "El Sagrario Obsidiana", nameEn = "The Obsidian Sanctum", tipo = "raid", exp = "WotLK",
  mapNames = { "El Sagrario Obsidiana", "The Obsidian Sanctum" },
  secciones = {
    { key = "sagrario", name = "El Sagrario Obsidiana", jefes = { "OS_Sartharion" }, final = "OS_Sartharion" },
  } }

S["EOE"] = { name = "El Ojo de la Eternidad", nameEn = "The Eye of Eternity", tipo = "raid", exp = "WotLK",
  mapNames = { "El Ojo de la Eternidad", "The Eye of Eternity" },
  secciones = {
    { key = "ojo", name = "El Ojo de la Eternidad", jefes = { "EOE_Malygos" }, final = "EOE_Malygos" },
  } }

S["VOA"] = { name = "Cámara de Archavon", nameEn = "Vault of Archavon", tipo = "raid", exp = "WotLK",
  mapNames = { "Cámara de Archavon", "Vault of Archavon", "La Cámara de Archavon" },
  secciones = {
    { key = "camara", name = "Cámara de los Vigías", jefes = { "VOA_Archavon", "VOA_Emalon", "VOA_Koralon", "VOA_Toravon" }, final = "VOA_Toravon", opcionales = { "VOA_Emalon", "VOA_Koralon", "VOA_Toravon" } },
  } }

S["ONY"] = { name = "Guarida de Onyxia", nameEn = "Onyxia's Lair", tipo = "raid", exp = "WotLK",
  mapNames = { "Guarida de Onyxia", "Onyxia's Lair" },
  secciones = {
    { key = "guarida", name = "Guarida de Onyxia", jefes = { "ONY_Onyxia" }, final = "ONY_Onyxia" },
  } }

S["UK"] = { name = "Fortaleza de Utgarde", nameEn = "Utgarde Keep", tipo = "party", exp = "WotLK",
  mapNames = { "Fortaleza de Utgarde", "Utgarde Keep" },
  secciones = {
    { key = "forjas", name = "Forjas de Utgarde", jefes = { "UK_Keleseth", "UK_Skarvald" }, final = "UK_Skarvald" },
    { key = "ingvar", name = "Salón de Ingvar", jefes = { "UK_Ingvar" }, final = "UK_Ingvar" },
  } }

S["NEX"] = { name = "El Nexo", nameEn = "The Nexus", tipo = "party", exp = "WotLK",
  mapNames = { "El Nexo", "The Nexus" },
  secciones = {
    { key = "salas", name = "Salas heladas", jefes = { "NEX_Commander", "NEX_Telestra", "NEX_Anomalus", "NEX_Ormorok" }, final = "NEX_Ormorok", opcionales = { "NEX_Commander" } },
    { key = "corazon", name = "Corazón del Nexo", jefes = { "NEX_Keristrasza" }, final = "NEX_Keristrasza" },
  } }

S["AN"] = { name = "Azjol-Nerub", nameEn = "Azjol-Nerub", tipo = "party", exp = "WotLK",
  mapNames = { "Azjol-Nerub" },
  secciones = {
    { key = "puerta", name = "La Puerta", jefes = { "AN_Krikthir" }, final = "AN_Krikthir" },
    { key = "profundidades", name = "Las Profundidades", jefes = { "AN_Hadronox", "AN_Anubarak" }, final = "AN_Anubarak" },
  } }

S["AK"] = { name = "Ahn'kahet: El Antiguo Reino", nameEn = "Ahn'kahet: The Old Kingdom", tipo = "party", exp = "WotLK",
  mapNames = { "Ahn'kahet: El Antiguo Reino", "Ahn'kahet: The Old Kingdom" },
  secciones = {
    { key = "reino", name = "El Antiguo Reino", jefes = { "AK_Nadox", "AK_Amanitar", "AK_Taldaram" }, final = "AK_Taldaram", opcionales = { "AK_Amanitar" } },
    { key = "olvidados", name = "Los Olvidados", jefes = { "AK_Jedoga", "AK_Volazj" }, final = "AK_Volazj" },
  } }

S["DTK"] = { name = "Fortaleza de Drak'Tharon", nameEn = "Drak'Tharon Keep", tipo = "party", exp = "WotLK",
  mapNames = { "Fortaleza de Drak'Tharon", "Drak'Tharon Keep" },
  secciones = {
    { key = "fortaleza", name = "La Fortaleza", jefes = { "DTK_Trollgore", "DTK_Novos" }, final = "DTK_Novos" },
    { key = "altar", name = "Altar del Profeta", jefes = { "DTK_Dred", "DTK_Tharonja" }, final = "DTK_Tharonja" },
  } }

S["VH"] = { name = "Bastión Violeta", nameEn = "The Violet Hold", tipo = "party", exp = "WotLK",
  mapNames = { "Bastión Violeta", "The Violet Hold", "El Bastión Violeta" },
  secciones = {
    { key = "celdas", name = "Las Celdas", jefes = { "VH_Erekem", "VH_Moragg", { id = "VH_Ichoron", name = "Ichoron", nameEn = "Ichoron", sinModulo = true }, { id = "VH_Xevozz", name = "Xevozz", nameEn = "Xevozz", sinModulo = true }, { id = "VH_Lavanthor", name = "Lavanthor", nameEn = "Lavanthor", sinModulo = true }, "VH_Zuramat", "VH_Cyanigosa" }, final = "VH_Cyanigosa", opcionales = { "VH_Erekem", "VH_Moragg", "VH_Ichoron", "VH_Xevozz", "VH_Lavanthor", "VH_Zuramat" } },
  } }

S["GD"] = { name = "Gundrak", nameEn = "Gundrak", tipo = "party", exp = "WotLK",
  mapNames = { "Gundrak" },
  secciones = {
    { key = "santuarios", name = "Los Santuarios", jefes = { "GD_Sladran", "GD_Moorabi", "GD_Colossus" }, final = "GD_Colossus" },
    { key = "galdarah", name = "Altar de Gal'darah", jefes = { "GD_Eck", "GD_Galdarah" }, final = "GD_Galdarah", opcionales = { "GD_Eck" } },
  } }

S["HOS"] = { name = "Cámaras de Piedra", nameEn = "Halls of Stone", tipo = "party", exp = "WotLK",
  mapNames = { "Cámaras de Piedra", "Halls of Stone" },
  secciones = {
    { key = "galeria", name = "Galería de los Escultores", jefes = { "HOS_Krystallus", "HOS_Maiden" }, final = "HOS_Maiden" },
    { key = "tribunal", name = "Tribunal de los Tiempos", jefes = { { id = "HOS_Tribunal", name = "El Tribunal de los Tiempos", nameEn = "Tribunal of Ages", sinModulo = true }, "HOS_Sjonnir" }, final = "HOS_Sjonnir" },
  } }

S["HOL"] = { name = "Cámaras de Relámpagos", nameEn = "Halls of Lightning", tipo = "party", exp = "WotLK",
  mapNames = { "Cámaras de Relámpagos", "Halls of Lightning" },
  secciones = {
    { key = "forja", name = "La Forja", jefes = { "HOL_Bjarngrim", "HOL_Volkhan" }, final = "HOL_Volkhan", opcionales = { "HOL_Bjarngrim" } },
    { key = "relampagos", name = "Cámara de Relámpagos", jefes = { "HOL_Ionar", "HOL_Loken" }, final = "HOL_Loken" },
  } }

S["OCC"] = { name = "El Oculus", nameEn = "The Oculus", tipo = "party", exp = "WotLK",
  mapNames = { "El Oculus", "The Oculus" },
  secciones = {
    { key = "interrogatorio", name = "Interrogatorio", jefes = { { id = "OCC_Drakos", name = "Drakos el Interrogador", nameEn = "Drakos the Interrogator", sinModulo = true } }, final = "OCC_Drakos" },
    { key = "anillos", name = "Los Anillos", jefes = { "OCC_Varos", "OCC_Urom" }, final = "OCC_Urom" },
    { key = "eregos", name = "Guardián de Ley", jefes = { "OCC_Eregos" }, final = "OCC_Eregos" },
  } }

S["COS"] = { name = "La Matanza de Stratholme", nameEn = "The Culling of Stratholme", tipo = "party", exp = "WotLK",
  mapNames = { "La Matanza de Stratholme", "The Culling of Stratholme" },
  secciones = {
    { key = "calles", name = "Calles de Stratholme", jefes = { "COS_Meathook", "COS_Salramm" }, final = "COS_Salramm" },
    { key = "ayuntamiento", name = "Ayuntamiento y Mal'Ganis", jefes = { "COS_Epoch", { id = "COS_Corruptor", name = "Corruptor Infinito", nameEn = "Infinite Corruptor", sinModulo = true }, "COS_MalGanis" }, final = "COS_MalGanis", opcionales = { "COS_Corruptor" } },
  } }

S["UP"] = { name = "Pináculo de Utgarde", nameEn = "Utgarde Pinnacle", tipo = "party", exp = "WotLK",
  mapNames = { "Pináculo de Utgarde", "Utgarde Pinnacle" },
  secciones = {
    { key = "svala", name = "Sala de Svala", jefes = { "UP_Svala", "UP_Gortok" }, final = "UP_Gortok" },
    { key = "ymiron", name = "Trono de Ymiron", jefes = { "UP_Skadi", "UP_Ymiron" }, final = "UP_Ymiron" },
  } }

S["TOC5"] = { name = "Prueba del Campeón", nameEn = "Trial of the Champion", tipo = "party", exp = "WotLK",
  mapNames = { "Prueba del Campeón", "Trial of the Champion" },
  secciones = {
    { key = "justas", name = "Las Justas", jefes = { "TOC5_Champions" }, final = "TOC5_Champions" },
    { key = "campeon", name = "Campeón Argenta y Caballero Negro", jefes = { "TOC5_Eadric", "TOC5_Paletress", "TOC5_BlackKnight" }, final = "TOC5_BlackKnight", opcionales = { "TOC5_Eadric", "TOC5_Paletress" } },
  } }

S["FOS"] = { name = "La Forja de Almas", nameEn = "The Forge of Souls", tipo = "party", exp = "WotLK",
  mapNames = { "La Forja de Almas", "The Forge of Souls" },
  secciones = {
    { key = "forja", name = "La Forja de Almas", jefes = { "FOS_Bronjahm", "FOS_Devourer" }, final = "FOS_Devourer" },
  } }

S["POS"] = { name = "Foso de Saron", nameEn = "Pit of Saron", tipo = "party", exp = "WotLK",
  mapNames = { "Foso de Saron", "Pit of Saron" },
  secciones = {
    { key = "minas", name = "Las Minas", jefes = { "POS_Garfrost", "POS_IckKrick" }, final = "POS_IckKrick" },
    { key = "tyrannus", name = "Túnel y Tyrannus", jefes = { "POS_Tyrannus" }, final = "POS_Tyrannus" },
  } }

S["HOR"] = { name = "Cámaras de Reflexión", nameEn = "Halls of Reflection", tipo = "party", exp = "WotLK",
  mapNames = { "Cámaras de Reflexión", "Halls of Reflection" },
  secciones = {
    { key = "oleadas", name = "Las Oleadas", jefes = { "HOR_Falric", "HOR_Marwyn" }, final = "HOR_Marwyn" },
    { key = "huida", name = "La Huida", jefes = { { id = "HOR_LichKing", name = "Escapada de Arthas", nameEn = "Escape from Arthas", sinModulo = true } }, final = "HOR_LichKing" },
  } }

-------------------------------------------------------------------------------
-- TBC
-------------------------------------------------------------------------------
S["KARA"] = { name = "Karazhan", nameEn = "Karazhan", tipo = "raid", exp = "TBC",
  mapNames = { "Karazhan" },
  secciones = {
    { key = "establos", name = "Establos y salón de baile", jefes = { "KARA_Attumen", "KARA_Moroes", "KARA_MaidenOfVirtue" }, final = "KARA_MaidenOfVirtue", opcionales = { "KARA_MaidenOfVirtue" } },
    { key = "opera", name = "Teatro de la Ópera", jefes = { "KARA_BigBadWolf", "KARA_RomuloAndJulianne", "KARA_WizardOfOz" }, opcionales = { "KARA_BigBadWolf", "KARA_RomuloAndJulianne", "KARA_WizardOfOz" } },
    { key = "biblioteca", name = "Galería y biblioteca", jefes = { "KARA_Curator", "KARA_TerestianIllhoof", "KARA_ShadeOfAran", "KARA_Netherspite" }, final = "KARA_Netherspite", opcionales = { "KARA_TerestianIllhoof" } },
    { key = "cumbre", name = "Cumbre de la torre", jefes = { "KARA_Chess", "KARA_PrinceMalchezaar", "KARA_Nightbane" }, final = "KARA_PrinceMalchezaar", opcionales = { "KARA_Nightbane" } },
  } }

S["GRUUL"] = { name = "Guarida de Gruul", nameEn = "Gruul's Lair", tipo = "raid", exp = "TBC",
  mapNames = { "Guarida de Gruul", "Gruul's Lair" },
  secciones = {
    { key = "guarida", name = "Guarida de Gruul", jefes = { "GRUUL_Maulgar", "GRUUL_Gruul" }, final = "GRUUL_Gruul" },
  } }

S["MAG"] = { name = "Guarida de Magtheridon", nameEn = "Magtheridon's Lair", tipo = "raid", exp = "TBC",
  mapNames = { "Guarida de Magtheridon", "Magtheridon's Lair" },
  secciones = {
    { key = "guarida", name = "Guarida de Magtheridon", jefes = { "MAG_Magtheridon" }, final = "MAG_Magtheridon" },
  } }

S["SSC"] = { name = "Reserva Colmillo Torcido: Caverna Santuario Serpiente", nameEn = "Serpentshrine Cavern", tipo = "raid", exp = "TBC",
  mapNames = { "Reserva Colmillo Torcido: Caverna Santuario Serpiente", "Serpentshrine Cavern", "Coilfang: Serpentshrine Cavern", "Caverna Santuario Serpiente" },
  secciones = {
    { key = "caverna", name = "La Caverna", jefes = { "SSC_Hydross", "SSC_TheLurkerBelow", "SSC_Leotheras", "SSC_Fathomlord", "SSC_Tidewalker" }, final = "SSC_Tidewalker" },
    { key = "vashj", name = "Trono de Vashj", jefes = { "SSC_Vashj" }, final = "SSC_Vashj" },
  } }

S["TK"] = { name = "El Castillo de la Tempestad", nameEn = "Tempest Keep", tipo = "raid", exp = "TBC",
  mapNames = { "El Castillo de la Tempestad", "Tempest Keep", "El Ojo", "The Eye" },
  secciones = {
    { key = "puentes", name = "Los Puentes", jefes = { "TK_Alar", "TK_VoidReaver", "TK_Solarian" }, final = "TK_Solarian" },
    { key = "kaelthas", name = "Puente del Tempestad", jefes = { "TK_KaelThas" }, final = "TK_KaelThas" },
  } }

S["HYJAL"] = { name = "Batalla del Monte Hyjal", nameEn = "Hyjal Summit", tipo = "raid", exp = "TBC",
  mapNames = { "Batalla del Monte Hyjal", "Hyjal Summit", "Batalla de El Monte Hyjal", "The Battle for Mount Hyjal", "La Cima Hyjal", "Cima Hyjal" },
  secciones = {
    { key = "alianza", name = "Base de la Alianza", jefes = { "HYJAL_RageWinterchill", "HYJAL_Anetheron" }, final = "HYJAL_Anetheron" },
    { key = "horda", name = "Campamento de la Horda", jefes = { "HYJAL_Kazrogal", "HYJAL_Azgalor" }, final = "HYJAL_Azgalor" },
    { key = "cima", name = "Árbol del Mundo", jefes = { "HYJAL_Archimonde" }, final = "HYJAL_Archimonde" },
  } }

S["BT"] = { name = "El Templo Oscuro", nameEn = "Black Temple", tipo = "raid", exp = "TBC",
  mapNames = { "El Templo Oscuro", "Black Temple" },
  secciones = {
    { key = "bajos", name = "Bajos del templo", jefes = { "BT_Najentus", "BT_Supremus" }, final = "BT_Supremus" },
    { key = "santuario", name = "Santuario de las Sombras", jefes = { "BT_ShadeOfAkama", "BT_TeronGorefiend", "BT_Bloodboil" }, final = "BT_Bloodboil" },
    { key = "pesar", name = "Salas del Pesar", jefes = { "BT_EssenceOfSouls", "BT_Shahraz" }, final = "BT_Shahraz" },
    { key = "cima", name = "Cima del templo", jefes = { "BT_IllidariCouncil", "BT_Illidan" }, final = "BT_Illidan" },
  } }

S["ZA"] = { name = "Zul'Aman", nameEn = "Zul'Aman", tipo = "raid", exp = "TBC",
  mapNames = { "Zul'Aman" },
  secciones = {
    { key = "avatares", name = "Los Avatares", jefes = { "ZA_Akilzon", "ZA_Nalorakk", "ZA_Janalai", "ZA_Halazzi" }, final = "ZA_Halazzi" },
    { key = "trono", name = "Trono de Zul'jin", jefes = { "ZA_Malacrass", "ZA_Zuljin" }, final = "ZA_Zuljin" },
  } }

S["SWP"] = { name = "La Fuente del Sol", nameEn = "Sunwell Plateau", tipo = "raid", exp = "TBC",
  mapNames = { "La Fuente del Sol", "Sunwell Plateau", "The Sunwell", "Meseta de La Fuente del Sol" },
  secciones = {
    { key = "patio", name = "Patio de la Fuente", jefes = { "SWP_Kalecgos", "SWP_Brutallus", "SWP_Felmyst" }, final = "SWP_Felmyst" },
    { key = "salon", name = "Salón del Pozo", jefes = { "SWP_EredarTwins", "SWP_Muru" }, final = "SWP_Muru" },
    { key = "fuente", name = "La Fuente del Sol", jefes = { "SWP_Kiljaeden" }, final = "SWP_Kiljaeden" },
  } }

S["RAMP"] = { name = "Ciudadela del Fuego Infernal: Murallas", nameEn = "Hellfire Ramparts", tipo = "party", exp = "TBC",
  mapNames = { "Ciudadela del Fuego Infernal: Murallas", "Hellfire Ramparts", "Hellfire Citadel: Ramparts" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { { id = "RAMP_Gargolmar", name = "Guardián vigía Gargolmar", nameEn = "Watchkeeper Gargolmar", sinModulo = true }, "RAMP_Omor", "RAMP_Vazruden" }, final = "RAMP_Vazruden" },
  } }

S["BF"] = { name = "Ciudadela del Fuego Infernal: Horno de Sangre", nameEn = "The Blood Furnace", tipo = "party", exp = "TBC",
  mapNames = { "Ciudadela del Fuego Infernal: Horno de Sangre", "The Blood Furnace", "Hellfire Citadel: The Blood Furnace" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "BF_Maker", { id = "BF_Broggok", name = "Broggok", nameEn = "Broggok", sinModulo = true }, { id = "BF_Kelidan", name = "Keli'dan el Ultrajador", nameEn = "Keli'dan the Breaker", sinModulo = true } }, final = "BF_Kelidan" },
  } }

S["SHH"] = { name = "Ciudadela del Fuego Infernal: Salas Arrasadas", nameEn = "The Shattered Halls", tipo = "party", exp = "TBC",
  mapNames = { "Ciudadela del Fuego Infernal: Salas Arrasadas", "The Shattered Halls", "Hellfire Citadel: The Shattered Halls" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "SHH_Nethekurse", { id = "SHH_Omrogg", name = "Belisario O'mrogg", nameEn = "Warbringer O'mrogg", sinModulo = true } }, final = "SHH_Omrogg" },
    { key = "tramo2", name = "Tramo final", jefes = { "SHH_Kargath", { id = "SHH_Porung", name = "Guardia de sangre Porung", nameEn = "Blood Guard Porung", sinModulo = true } }, final = "SHH_Kargath", opcionales = { "SHH_Porung" } },
  } }

S["SP"] = { name = "Colmillo Torcido: Recinto de los Esclavos", nameEn = "The Slave Pens", tipo = "party", exp = "TBC",
  mapNames = { "Colmillo Torcido: Recinto de los Esclavos", "The Slave Pens", "Coilfang: The Slave Pens" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "SP_Mennu", "SP_Rokmar", { id = "SP_Quagmirran", name = "Quagmirran", nameEn = "Quagmirran", sinModulo = true } }, final = "SP_Quagmirran" },
  } }

S["UB"] = { name = "Colmillo Torcido: La Sotiénaga", nameEn = "The Underbog", tipo = "party", exp = "TBC",
  mapNames = { "Colmillo Torcido: La Sotiénaga", "The Underbog", "Coilfang: The Underbog" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "UB_Hungarfen", "UB_Ghazan" }, final = "UB_Ghazan" },
    { key = "tramo2", name = "Tramo final", jefes = { "UB_Muselek", "UB_Stalker" }, final = "UB_Stalker" },
  } }

S["SV"] = { name = "Colmillo Torcido: Cámara de Vapor", nameEn = "The Steamvault", tipo = "party", exp = "TBC",
  mapNames = { "Colmillo Torcido: Cámara de Vapor", "The Steamvault", "Coilfang: The Steamvault" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "SV_Thespia", "SV_Steamrigger", "SV_Kalithresh" }, final = "SV_Kalithresh" },
  } }

S["MT"] = { name = "Auchindoun: Tumbas de Maná", nameEn = "Mana-Tombs", tipo = "party", exp = "TBC",
  mapNames = { "Auchindoun: Tumbas de Maná", "Mana-Tombs", "Auchindoun: Mana-Tombs" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "MT_Pandemonius", "MT_Tavarok" }, final = "MT_Tavarok" },
    { key = "tramo2", name = "Tramo final", jefes = { "MT_Shaffar", "MT_Yor" }, final = "MT_Shaffar", opcionales = { "MT_Yor" } },
  } }

S["AC"] = { name = "Auchindoun: Criptas Auchenai", nameEn = "Auchenai Crypts", tipo = "party", exp = "TBC",
  mapNames = { "Auchindoun: Criptas Auchenai", "Auchenai Crypts", "Auchindoun: Auchenai Crypts" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { { id = "AC_Shirrak", name = "Shirrak el Vigía de los Muertos", nameEn = "Shirrak the Dead Watcher", sinModulo = true }, "AC_Maladaar" }, final = "AC_Maladaar" },
  } }

S["SETH"] = { name = "Auchindoun: Salas Sethekk", nameEn = "Sethekk Halls", tipo = "party", exp = "TBC",
  mapNames = { "Auchindoun: Salas Sethekk", "Sethekk Halls", "Auchindoun: Sethekk Halls" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "SETH_Syth", "SETH_Ikiss", "SETH_Anzu" }, final = "SETH_Ikiss", opcionales = { "SETH_Anzu" } },
  } }

S["SLAB"] = { name = "Auchindoun: Laberinto de las Sombras", nameEn = "Shadow Labyrinth", tipo = "party", exp = "TBC",
  mapNames = { "Auchindoun: Laberinto de las Sombras", "Shadow Labyrinth", "Auchindoun: Shadow Labyrinth" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "SLAB_Hellmaw", "SLAB_Inciter" }, final = "SLAB_Inciter" },
    { key = "tramo2", name = "Tramo final", jefes = { "SLAB_Vorpil", "SLAB_Murmur" }, final = "SLAB_Murmur" },
  } }

S["OHB"] = { name = "La Fuga de Durnholde", nameEn = "Old Hillsbrad Foothills", tipo = "party", exp = "TBC",
  mapNames = { "La Fuga de Durnholde", "Old Hillsbrad Foothills", "The Escape From Durnholde", "Antiguas Laderas de Trabalomas" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "OHB_Drake", "OHB_Skarloc", "OHB_EpochHunter" }, final = "OHB_EpochHunter" },
  } }

S["BM"] = { name = "Apertura de El Portal Oscuro", nameEn = "The Black Morass", tipo = "party", exp = "TBC",
  mapNames = { "Apertura de El Portal Oscuro", "The Black Morass", "Opening of the Dark Portal", "La Ciénaga Negra" },
  secciones = {
    { key = "recorrido", name = "Recorrido", jefes = { "BM_Deja", "BM_Temporus", "BM_Aeonus" }, final = "BM_Aeonus" },
  } }

S["MECH"] = { name = "El Castillo de la Tempestad: El Mechanar", nameEn = "The Mechanar", tipo = "party", exp = "TBC",
  mapNames = { "El Castillo de la Tempestad: El Mechanar", "The Mechanar", "Tempest Keep: The Mechanar" },
  secciones = {
    { key = "vigias", name = "Los Vigías de las puertas", jefes = { "MECH_Gyrokill", "MECH_Ironhand" }, final = "MECH_Ironhand" },
    { key = "mechanar", name = "El Mechanar", jefes = { "MECH_Capacitus", { id = "MECH_Sepethrea", name = "Abisálica Sepethrea", nameEn = "Nethermancer Sepethrea", sinModulo = true }, "MECH_Pathaleon" }, final = "MECH_Pathaleon" },
  } }

S["BOT"] = { name = "El Castillo de la Tempestad: El Invernáculo", nameEn = "The Botanica", tipo = "party", exp = "TBC",
  mapNames = { "El Castillo de la Tempestad: El Invernáculo", "The Botanica", "Tempest Keep: The Botanica" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "BOT_Sarannis", "BOT_Freywinn", "BOT_Thorngrin" }, final = "BOT_Thorngrin" },
    { key = "tramo2", name = "Tramo final", jefes = { "BOT_Laj", "BOT_WarpSplinter" }, final = "BOT_WarpSplinter" },
  } }

S["ARC"] = { name = "El Castillo de la Tempestad: El Arcatraz", nameEn = "The Arcatraz", tipo = "party", exp = "TBC",
  mapNames = { "El Castillo de la Tempestad: El Arcatraz", "The Arcatraz", "Tempest Keep: The Arcatraz" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "ARC_Zereketh", "ARC_Dalliah" }, final = "ARC_Dalliah" },
    { key = "tramo2", name = "Tramo final", jefes = { "ARC_Soccothrates", "ARC_Skyriss" }, final = "ARC_Skyriss" },
  } }

S["MGT"] = { name = "Bancal del Magister", nameEn = "Magisters' Terrace", tipo = "party", exp = "TBC",
  mapNames = { "Bancal del Magister", "Magisters' Terrace", "Magister's Terrace" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "MGT_Selin", { id = "MGT_Vexallus", name = "Vexallus", nameEn = "Vexallus", sinModulo = true } }, final = "MGT_Vexallus" },
    { key = "tramo2", name = "Tramo final", jefes = { "MGT_Delrissa", "MGT_Kaelthas" }, final = "MGT_Kaelthas" },
  } }

-------------------------------------------------------------------------------
-- Classic
-------------------------------------------------------------------------------
S["MC"] = { name = "Núcleo de Magma", nameEn = "Molten Core", tipo = "raid", exp = "Classic",
  mapNames = { "Núcleo de Magma", "Molten Core" },
  secciones = {
    { key = "nucleo", name = "El Núcleo", jefes = { "MC_Lucifron", "MC_Magmadar", "MC_Gehennas", "MC_Garr", "MC_Shazzrah", "MC_Geddon", "MC_Sulfuron", "MC_Golemagg" }, final = "MC_Golemagg" },
    { key = "ragnaros", name = "Guarida de Ragnaros", jefes = { "MC_Majordomo", "MC_Ragnaros" }, final = "MC_Ragnaros" },
  } }

S["BWL"] = { name = "Guarida de Alanegra", nameEn = "Blackwing Lair", tipo = "raid", exp = "Classic",
  mapNames = { "Guarida de Alanegra", "Blackwing Lair", "Guarida Alanegra" },
  secciones = {
    { key = "criadero", name = "Criadero de Sangrevaja", jefes = { "BWL_Razorgore", "BWL_Vaelastrasz", "BWL_Broodlord" }, final = "BWL_Broodlord" },
    { key = "dracos", name = "Salas de los dracos", jefes = { "BWL_Firemaw", "BWL_Ebonroc", "BWL_Flamegor", "BWL_Chromaggus" }, final = "BWL_Chromaggus" },
    { key = "nefarian", name = "Guarida de Nefarian", jefes = { "BWL_Nefarian" }, final = "BWL_Nefarian" },
  } }

S["ZG20"] = { name = "Zul'Gurub", nameEn = "Zul'Gurub", tipo = "raid", exp = "Classic",
  mapNames = { "Zul'Gurub" },
  secciones = {
    { key = "sacerdotes", name = "Sumos sacerdotes", jefes = { "ZG20_Jeklik", "ZG20_Venoxis", "ZG20_Marli", "ZG20_Thekal", "ZG20_Arlokk" }, final = "ZG20_Arlokk" },
    { key = "altares", name = "Altares y lagos", jefes = { "ZG20_Bloodlord", "ZG20_Jindo", "ZG20_EdgeOfMadness", "ZG20_Gahzranka" }, final = "ZG20_Jindo", opcionales = { "ZG20_EdgeOfMadness", "ZG20_Gahzranka" } },
    { key = "hakkar", name = "Altar de Hakkar", jefes = { "ZG20_Hakkar" }, final = "ZG20_Hakkar" },
  } }

S["AQ20"] = { name = "Ruinas de Ahn'Qiraj", nameEn = "Ruins of Ahn'Qiraj", tipo = "raid", exp = "Classic",
  mapNames = { "Ruinas de Ahn'Qiraj", "Ruins of Ahn'Qiraj" },
  secciones = {
    { key = "ruinas", name = "Las Ruinas", jefes = { "AQ20_Kurinnaxx", "AQ20_Rajaxx", "AQ20_Moam", "AQ20_Buru", "AQ20_Ayamiss" }, final = "AQ20_Ayamiss", opcionales = { "AQ20_Moam", "AQ20_Buru" } },
    { key = "osirio", name = "Osirio el Sinmarcas", jefes = { "AQ20_Ossirian" }, final = "AQ20_Ossirian" },
  } }

S["AQ40"] = { name = "Templo de Ahn'Qiraj", nameEn = "Temple of Ahn'Qiraj", tipo = "raid", exp = "Classic",
  mapNames = { "Templo de Ahn'Qiraj", "Temple of Ahn'Qiraj", "Ahn'Qiraj Temple", "Ahn'Qiraj" },
  secciones = {
    { key = "templo", name = "El Templo", jefes = { "AQ40_Skeram", "AQ40_ThreeBugs", "AQ40_Sartura", "AQ40_Fankriss", "AQ40_Viscidus", "AQ40_Huhuran" }, final = "AQ40_Huhuran", opcionales = { "AQ40_ThreeBugs", "AQ40_Viscidus" } },
    { key = "emperadores", name = "Cámara de los Emperadores", jefes = { "AQ40_TwinEmps", "AQ40_Ouro" }, final = "AQ40_TwinEmps", opcionales = { "AQ40_Ouro" } },
    { key = "cthun", name = "Guarida de C'Thun", jefes = { "AQ40_CThun" }, final = "AQ40_CThun" },
  } }

S["SM"] = { name = "Monasterio Escarlata", nameEn = "Scarlet Monastery", tipo = "party", exp = "Classic",
  mapNames = { "Monasterio Escarlata", "Scarlet Monastery", "Monasterio Escarlata - Cementerio", "Monasterio Escarlata - Biblioteca", "Monasterio Escarlata - Arsenal", "Monasterio Escarlata - Catedral", "Scarlet Monastery: Graveyard", "Scarlet Monastery: Library", "Scarlet Monastery: Armory", "Scarlet Monastery: Cathedral" },
  secciones = {
    { key = "cementerio", name = "Cementerio", jefes = { "SM_InterrogatorVishas", "SM_BloodmageThalnos" }, final = "SM_BloodmageThalnos" },
    { key = "biblioteca", name = "Biblioteca", jefes = { "SM_HoundmasterLoksey", "SM_ArcanistDoan" }, final = "SM_ArcanistDoan" },
    { key = "arsenal", name = "Arsenal", jefes = { "SM_Herod" }, final = "SM_Herod" },
    { key = "catedral", name = "Catedral", jefes = { "SM_HighInquisitorFairbanks", "SM_MograineandWhitemane" }, final = "SM_MograineandWhitemane" },
  } }

S["DIRE"] = { name = "La Masacre", nameEn = "Dire Maul", tipo = "party", exp = "Classic",
  mapNames = { "La Masacre", "Dire Maul", "La Masacre - Este", "La Masacre - Oeste", "La Masacre - Norte", "Dire Maul: East", "Dire Maul: West", "Dire Maul: North" },
  secciones = {
    { key = "este", name = "La Masacre: Este", jefes = { { id = "DIRE_ZevrimThornhoof", name = "Zevrim Pezuñahendida", nameEn = "Zevrim Thornhoof", sinModulo = true }, "DIRE_Hydrospawn", "DIRE_Lethtendris", "DIRE_Alzzin" }, final = "DIRE_Alzzin" },
    { key = "oeste", name = "La Masacre: Oeste", jefes = { "DIRE_TendrisWarpwood", "DIRE_IllyannaRavensoak", "DIRE_MagisterKelendris", "DIRE_Immolthar", "DIRE_PrinceTortheldrin" }, final = "DIRE_PrinceTortheldrin" },
    { key = "norte", name = "La Masacre: Norte", jefes = { "DIRE_GuardMoldar", "DIRE_StomperKreeg", "DIRE_GuardFengus", "DIRE_GuardSlipkik", "DIRE_CaptainKromcrush", "DIRE_ChoRush", "DIRE_KingGordok" }, final = "DIRE_KingGordok" },
  } }

S["BRS"] = { name = "Cumbre de Roca Negra", nameEn = "Blackrock Spire", tipo = "party", exp = "Classic",
  mapNames = { "Cumbre de Roca Negra", "Blackrock Spire", "Cumbre Roca Negra inferior", "Lower Blackrock Spire", "Upper Blackrock Spire" },
  secciones = {
    { key = "inferior", name = "Cumbre inferior", jefes = { "BRS_HighlordOmokk", "BRS_ShadowHunterVoshgajin", "BRS_WarMasterVoone", "BRS_MotherSmolderweb", "BRS_UrokDoomhowl", "BRS_QuartermasterZigris", "BRS_Halycon", "BRS_Gizrul", "BRS_OverlordWyrmthalak" }, final = "BRS_OverlordWyrmthalak", opcionales = { "BRS_MotherSmolderweb", "BRS_UrokDoomhowl" } },
    { key = "superior", name = "Cumbre superior", jefes = { { id = "BRS_PyroguardEmberseer", name = "Piroguardia Brasadivino", nameEn = "Pyroguard Emberseer", sinModulo = true }, { id = "BRS_SolakarFlamewreath", name = "Solakar Corona de Fuego", nameEn = "Solakar Flamewreath", sinModulo = true }, { id = "BRS_JedRunewatcher", name = "Jed Runewatcher", nameEn = "Jed Runewatcher", sinModulo = true }, { id = "BRS_GoralukAnvilcrack", name = "Goraluk Anvilcrack", nameEn = "Goraluk Anvilcrack", sinModulo = true }, { id = "BRS_WarchiefRendBlackhand", name = "Jefe de Guerra Rend Puño Negro", nameEn = "Warchief Rend Blackhand", sinModulo = true }, { id = "BRS_TheBeast", name = "La Bestia", nameEn = "The Beast", sinModulo = true }, { id = "BRS_LordValthalak", name = "Lord Valthalak", nameEn = "Lord Valthalak", sinModulo = true }, "BRS_GeneralDrakkisath" }, final = "BRS_GeneralDrakkisath", opcionales = { "BRS_JedRunewatcher", "BRS_GoralukAnvilcrack", "BRS_LordValthalak" } },
  } }

S["RFC"] = { name = "Sima Ígnea", nameEn = "Ragefire Chasm", tipo = "party", exp = "Classic",
  mapNames = { "Sima Ígnea", "Ragefire Chasm" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { { id = "RFC_Oggleflint", name = "Ogglesílex", nameEn = "Oggleflint", sinModulo = true }, "RFC_Jergosh" }, final = "RFC_Jergosh" },
    { key = "tramo2", name = "Tramo final", jefes = { "RFC_Bazzalan", "RFC_Taragaman" }, final = "RFC_Taragaman" },
  } }

S["WC"] = { name = "Cuevas de los Lamentos", nameEn = "Wailing Caverns", tipo = "party", exp = "Classic",
  mapNames = { "Cuevas de los Lamentos", "Wailing Caverns" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "WC_LadyAnacondra", "WC_LordCobrahn", { id = "WC_Kresh", name = "Kresh", nameEn = "Kresh", sinModulo = true }, "WC_LordPythas" }, final = "WC_LordPythas" },
    { key = "tramo2", name = "Tramo final", jefes = { { id = "WC_Skum", name = "Skum", nameEn = "Skum", sinModulo = true }, "WC_LordSerpentis", "WC_VerantheEverliving", "WC_MutanustheDevourer", "WC_DeviateFaerieDragon" }, final = "WC_MutanustheDevourer", opcionales = { "WC_DeviateFaerieDragon" } },
  } }

S["DM"] = { name = "Minas de la Muerte", nameEn = "The Deadmines", tipo = "party", exp = "Classic",
  mapNames = { "Minas de la Muerte", "The Deadmines", "Deadmines" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "DM_RhahkZor", "DM_SneedsShredder", "DM_Gilnid", "DM_MrSmite" }, final = "DM_MrSmite" },
    { key = "tramo2", name = "Tramo final", jefes = { "DM_Cookie", "DM_CaptainGreenskin", "DM_EdwinVanCleef", "DM_MinerJohnson" }, final = "DM_EdwinVanCleef", opcionales = { "DM_MinerJohnson" } },
  } }

S["SFK"] = { name = "Castillo de Colmillo Oscuro", nameEn = "Shadowfang Keep", tipo = "party", exp = "Classic",
  mapNames = { "Castillo de Colmillo Oscuro", "Shadowfang Keep" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { { id = "SFK_Rethilgore", name = "Rethilgore", nameEn = "Rethilgore", sinModulo = true }, { id = "SFK_RazorclawtheButcher", name = "Zarpador el Carnicero", nameEn = "Razorclawthe Butcher", sinModulo = true }, "SFK_BaronSilverlaine", { id = "SFK_CommanderSpringvale", name = "Comandante Vallefont", nameEn = "Commander Springvale", sinModulo = true } }, final = "SFK_CommanderSpringvale" },
    { key = "tramo2", name = "Tramo final", jefes = { { id = "SFK_OdotheBlindwatcher", name = "Odo el vigía ciego", nameEn = "Odothe Blindwatcher", sinModulo = true }, "SFK_FenrustheDevourer", "SFK_WolfMasterNandos", "SFK_ArchmageArugal", { id = "SFK_DeathswornCaptain", name = "Deathsworn Captain", nameEn = "Deathsworn Captain", sinModulo = true } }, final = "SFK_ArchmageArugal", opcionales = { "SFK_DeathswornCaptain" } },
  } }

S["BFD"] = { name = "Cavernas de Brazanegra", nameEn = "Blackfathom Deeps", tipo = "party", exp = "Classic",
  mapNames = { "Cavernas de Brazanegra", "Blackfathom Deeps" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "BFD_GhamooRa", "BFD_LadySerevess", "BFD_Gelihast" }, final = "BFD_Gelihast" },
    { key = "tramo2", name = "Tramo final", jefes = { { id = "BFD_OldSerrakis", name = "Viejo Serra'kis", nameEn = "Old Serra'kis", sinModulo = true }, "BFD_TwilightLordKelris", "BFD_Akumai" }, final = "BFD_Akumai" },
  } }

S["STOCK"] = { name = "Mazmorras de Ventormenta", nameEn = "The Stockade", tipo = "party", exp = "Classic",
  mapNames = { "Mazmorras de Ventormenta", "The Stockade", "Stormwind Stockade" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { { id = "STOCK_Targorr", name = "Targor el Pavoroso", nameEn = "Targorr", sinModulo = true }, { id = "STOCK_KamDeepfury", name = "Kam Furiahonda", nameEn = "Kam Deepfury", sinModulo = true }, "STOCK_Hamhock" }, final = "STOCK_Hamhock" },
    { key = "tramo2", name = "Tramo final", jefes = { { id = "STOCK_DextrenWard", name = "Dextren Ward", nameEn = "Dextren Ward", sinModulo = true }, "STOCK_BazilThredd", { id = "STOCK_BruegalIronknuckle", name = "Bruegal Ironknuckle", nameEn = "Bruegal Ironknuckle", sinModulo = true } }, final = "STOCK_BazilThredd", opcionales = { "STOCK_BruegalIronknuckle" } },
  } }

S["GNOMER"] = { name = "Gnomeregan", nameEn = "Gnomeregan", tipo = "party", exp = "Classic",
  mapNames = { "Gnomeregan" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { { id = "GNOMER_Grubbis", name = "Grubbis", nameEn = "Grubbis", sinModulo = true }, "GNOMER_ViscousFallout", "GNOMER_Electrocutioner6000" }, final = "GNOMER_Electrocutioner6000" },
    { key = "tramo2", name = "Tramo final", jefes = { "GNOMER_CrowdPummeler", "GNOMER_MekgineerThermaplugg" }, final = "GNOMER_MekgineerThermaplugg" },
  } }

S["RFK"] = { name = "Horado Rajacieno", nameEn = "Razorfen Kraul", tipo = "party", exp = "Classic",
  mapNames = { "Horado Rajacieno", "Razorfen Kraul" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "RFK_DeathSpeakerJargba", "RFK_Roogug", "RFK_AggemThorncurse" }, final = "RFK_AggemThorncurse" },
    { key = "tramo2", name = "Tramo final", jefes = { "RFK_OverlordRamtusk", "RFK_AgathelostheRaging", "RFK_CharlgaRazorflank", { id = "RFK_BlindHunter", name = "Blind Hunter", nameEn = "Blind Hunter", sinModulo = true }, "RFK_EarthcallerHalmgar" }, final = "RFK_CharlgaRazorflank", opcionales = { "RFK_BlindHunter", "RFK_EarthcallerHalmgar" } },
  } }

S["RFD"] = { name = "Zahúrda Rajacieno", nameEn = "Razorfen Downs", tipo = "party", exp = "Classic",
  mapNames = { "Zahúrda Rajacieno", "Razorfen Downs" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "RFD_Tutenkash", "RFD_MordreshFireEye" }, final = "RFD_MordreshFireEye" },
    { key = "tramo2", name = "Tramo final", jefes = { "RFD_Glutton", "RFD_AmnennartheColdbringer", "RFD_PlaguemawtheRotting", "RFD_Ragglesnout" }, final = "RFD_AmnennartheColdbringer", opcionales = { "RFD_PlaguemawtheRotting", "RFD_Ragglesnout" } },
  } }

S["ULDA"] = { name = "Uldaman", nameEn = "Uldaman", tipo = "party", exp = "Classic",
  mapNames = { "Uldaman" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "ULDA_Revelosh", { id = "ULDA_TheLostDwarves", name = "Los enanos desaparecidos", nameEn = "The Lost Dwarves", sinModulo = true }, "ULDA_Ironaya", "ULDA_AncientStoneKeeper" }, final = "ULDA_AncientStoneKeeper" },
    { key = "tramo2", name = "Tramo final", jefes = { "ULDA_GalgannFirehammer", "ULDA_Grimlok", "ULDA_Archaedas", "ULDA_ObsidianSentinel" }, final = "ULDA_Archaedas", opcionales = { "ULDA_ObsidianSentinel" } },
  } }

S["ZF"] = { name = "Zul'Farrak", nameEn = "Zul'Farrak", tipo = "party", exp = "Classic",
  mapNames = { "Zul'Farrak" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "ZF_HydromancerVelrath", "ZF_Gahzrilla", "ZF_Antusul", "ZF_ThekatheMartyr" }, final = "ZF_ThekatheMartyr" },
    { key = "tramo2", name = "Tramo final", jefes = { "ZF_WitchDoctorZumrah", "ZF_NekrumSezzziz", "ZF_ChiefUkorzSandscalp" }, final = "ZF_ChiefUkorzSandscalp" },
  } }

S["MARA"] = { name = "Maraudon", nameEn = "Maraudon", tipo = "party", exp = "Classic",
  mapNames = { "Maraudon" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "MARA_Noxxion", { id = "MARA_Razorlash", name = "Latisable", nameEn = "Razorlash", sinModulo = true }, "MARA_LordVyletongue", "MARA_CelebrastheCursed" }, final = "MARA_CelebrastheCursed" },
    { key = "tramo2", name = "Tramo final", jefes = { "MARA_Landslide", "MARA_TinkererGizlock", "MARA_Rotgrip", "MARA_PrincessTheradras" }, final = "MARA_PrincessTheradras" },
  } }

S["ST"] = { name = "Templo Sumergido", nameEn = "Sunken Temple", tipo = "party", exp = "Classic",
  mapNames = { "Templo Sumergido", "Sunken Temple" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { "ST_JammalantheProphet", "ST_Dreamscythe", "ST_Weaver", "ST_Morphaz" }, final = "ST_Morphaz" },
    { key = "tramo2", name = "Tramo final", jefes = { "ST_Hazzas", "ST_AvatarofHakkar", "ST_ShadeofEranikus" }, final = "ST_ShadeofEranikus" },
  } }

S["BRD"] = { name = "Profundidades de Roca Negra", nameEn = "Blackrock Depths", tipo = "party", exp = "Classic",
  mapNames = { "Profundidades de Roca Negra", "Blackrock Depths" },
  secciones = {
    { key = "prision", name = "Prisión, Arena y Forja", jefes = { "BRD_Gerstahn", "BRD_LordRoccor", "BRD_HoundmasterGrebmar", { id = "BRD_RingofLaw", name = "Círculo de la Ley", nameEn = "Ring of Law", sinModulo = true }, "BRD_PyromancerLoregrain", "BRD_LordIncendius", "BRD_WardenStilgiss", "BRD_FineousDarkvire", "BRD_BaelGar", "BRD_GeneralAngerforge", "BRD_GolemLordArgelmach" }, final = "BRD_GolemLordArgelmach", opcionales = { "BRD_LordRoccor", "BRD_HoundmasterGrebmar", "BRD_PyromancerLoregrain", "BRD_WardenStilgiss", "BRD_FineousDarkvire" } },
    { key = "forjaz", name = "Ciudad de Forjaz Sombría", jefes = { "BRD_HurleyBlackbreath", "BRD_Phalanx", "BRD_PluggerSpazzring", "BRD_AmbassadorFlamelash", "BRD_TheSeven", "BRD_Magmus", "BRD_EmperorDagranThaurissan" }, final = "BRD_EmperorDagranThaurissan", opcionales = { "BRD_HurleyBlackbreath", "BRD_PluggerSpazzring" } },
  } }

S["STRAT"] = { name = "Stratholme", nameEn = "Stratholme", tipo = "party", exp = "Classic",
  mapNames = { "Stratholme" },
  secciones = {
    { key = "viva", name = "Stratholme viva", jefes = { "STRAT_HearthsingerForresten", "STRAT_TimmytheCruel", "STRAT_WilleyHopebreaker", "STRAT_CommanderMalor", "STRAT_InstructorGalford", "STRAT_Balnazzar" }, final = "STRAT_Balnazzar", opcionales = { "STRAT_HearthsingerForresten", "STRAT_TimmytheCruel" } },
    { key = "muerta", name = "Stratholme muerta", jefes = { "STRAT_MagistrateBarthilas", "STRAT_BaronessAnastari", "STRAT_Narubenkan", "STRAT_MalekithePallid", "STRAT_RamsteintheGorger", { id = "STRAT_TheUnforgiven", name = "El Imperdonable", nameEn = "The Unforgiven", sinModulo = true }, { id = "STRAT_PostmasterMalown", name = "Postmaster Malown", nameEn = "Postmaster Malown", sinModulo = true }, "STRAT_LordAuriusRivendare" }, final = "STRAT_LordAuriusRivendare", opcionales = { "STRAT_TheUnforgiven", "STRAT_PostmasterMalown" } },
  } }

S["SCHOLO"] = { name = "Scholomance", nameEn = "Scholomance", tipo = "party", exp = "Classic",
  mapNames = { "Scholomance" },
  secciones = {
    { key = "tramo1", name = "Primer tramo", jefes = { { id = "SCHOLO_KirtonostheHerald", name = "Kirtonos el Heraldo", nameEn = "Kirtonosthe Herald", sinModulo = true }, { id = "SCHOLO_JandiceBarov", name = "Jandice Barov", nameEn = "Jandice Barov", sinModulo = true }, { id = "SCHOLO_Rattlegore", name = "Traquesangre", nameEn = "Rattlegore", sinModulo = true }, { id = "SCHOLO_MardukBlackpool", name = "Marduk Pozonegro", nameEn = "Marduk Blackpool", sinModulo = true }, { id = "SCHOLO_Vectus", name = "Vectus", nameEn = "Vectus", sinModulo = true }, { id = "SCHOLO_RasFrostwhisper", name = "Ras Murmuhielo", nameEn = "Ras Frostwhisper", sinModulo = true }, { id = "SCHOLO_InstructorMalicia", name = "Instructora Malicia", nameEn = "Instructor Malicia", sinModulo = true } }, final = "SCHOLO_InstructorMalicia" },
    { key = "tramo2", name = "Tramo final", jefes = { { id = "SCHOLO_DoctorTheolenKrastinov", name = "Doctor Theolen Krastinov", nameEn = "Doctor Theolen Krastinov", sinModulo = true }, { id = "SCHOLO_LorekeeperPolkelt", name = "Tradicionalista Polkelt", nameEn = "Lorekeeper Polkelt", sinModulo = true }, { id = "SCHOLO_TheRavenian", name = "El Devorador", nameEn = "The Ravenian", sinModulo = true }, "SCHOLO_LordAlexeiBarov", { id = "SCHOLO_LadyIlluciaBarov", name = "Lady Illucia Barov", nameEn = "Lady Illucia Barov", sinModulo = true }, "SCHOLO_DarkmasterGandling" }, final = "SCHOLO_DarkmasterGandling" },
  } }
