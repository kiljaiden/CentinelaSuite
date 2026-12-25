-- Generado por tools/gen_jefes.js (nombres y orden: tablas del juego; criaturas: datos de encuentro). No editar a mano.
-- luacheck: ignore 631
local C = Centinela
C.BOSS_PACK = "TBC"

C:AddInstance("SWP", "raid", { "The Sunwell", "La Fuente del Sol" }, { 25 }, {
    { id = "SWP_Kalecgos", name = { "Kalecgos", "Kalecgos" }, mobs = { 24850 }, encounter = { 724, 2488 } },
    { id = "SWP_Brutallus", name = { "Brutallus", "Brutallus" }, mobs = { 24882 }, encounter = { 725, 2489 } },
    { id = "SWP_Felmyst", name = { "Felmyst", "Brumavil" }, mobs = { 25038 }, encounter = { 726, 2490 } },
    { id = "SWP_EredarTwins", name = { "Eredar Twins", "Gemelas eredar" }, mobs = { 25165, 25166 }, encounter = { 727, 2491 } },
    { id = "SWP_Muru", name = { "M'uru", "M'uru" }, mobs = { 25741 }, encounter = { 728, 2492 } },
    { id = "SWP_Kiljaeden", name = { "Kil'jaeden", "Kil'jaeden" }, mobs = { 25315 }, encounter = { 729, 2493 } },
}, { map = 580 })

C:AddInstance("BT", "raid", { "Black Temple", "El Templo Oscuro" }, { 25 }, {
    { id = "BT_Najentus", name = { "High Warlord Naj'entus", "Gran Señor de la Guerra Naj'entus" }, mobs = { 22887 }, encounter = { 601, 2473 } },
    { id = "BT_Supremus", name = { "Supremus", "Supremus" }, mobs = { 22898 }, encounter = { 602, 2474 } },
    { id = "BT_ShadeOfAkama", name = { "Shade of Akama", "Sombra de Akama" }, mobs = { 22841 }, encounter = { 603, 2475 } },
    { id = "BT_TeronGorefiend", name = { "Teron Gorefiend", "Teron Sanguino" }, mobs = { 22871 }, encounter = { 604, 2476 } },
    { id = "BT_Bloodboil", name = { "Gurtogg Bloodboil", "Gurtogg Sangre Hirviente" }, mobs = { 22948 }, encounter = { 605, 2477 } },
    { id = "BT_EssenceOfSouls", name = { "Reliquary of Souls", "Relicario de Almas" }, mobs = { 23420 }, encounter = { 606, 2478 } },
    { id = "BT_Shahraz", name = { "Mother Shahraz", "Madre Shahraz" }, mobs = { 22947 }, encounter = { 607, 2479 } },
    { id = "BT_IllidariCouncil", name = { "The Illidari Council", "El Consejo Illidari" }, mobs = { 22949, 22950, 22951, 22952 }, encounter = { 608, 2480 } },
    { id = "BT_Illidan", name = { "Illidan Stormrage", "Illidan Tempestira" }, mobs = { 22917 }, encounter = { 609, 2481 } },
}, { map = 564 })

C:AddInstance("HYJAL", "raid", { "The Battle for Mount Hyjal", "Batalla de El Monte Hyjal" }, { 25 }, {
    { id = "HYJAL_RageWinterchill", name = { "Rage Winterchill", "Ira Fríoinvierno" }, mobs = { 17767 }, encounter = { 618, 2468 } },
    { id = "HYJAL_Anetheron", name = { "Anetheron", "Anetheron" }, mobs = { 17808 }, encounter = { 619, 2469 } },
    { id = "HYJAL_Kazrogal", name = { "Kaz'rogal", "Kaz'rogal" }, mobs = { 17888 }, encounter = { 620, 2470 } },
    { id = "HYJAL_Azgalor", name = { "Azgalor", "Azgalor" }, mobs = { 17842 }, encounter = { 621, 2471 } },
    { id = "HYJAL_Archimonde", name = { "Archimonde", "Archimonde" }, mobs = { 17968 }, encounter = { 622, 2472 } },
}, { map = 534 })

C:AddInstance("TK", "raid", { "Tempest Keep", "El Castillo de la Tempestad" }, { 25 }, {
    { id = "TK_Alar", name = { "Al'ar", "Al'ar" }, mobs = { 19514 }, encounter = { 730, 2464 } },
    { id = "TK_VoidReaver", name = { "Void Reaver", "Atracador del vacío" }, mobs = { 19516 }, encounter = { 731, 2465 } },
    { id = "TK_Solarian", name = { "High Astromancer Solarian", "Gran astromántica Solarian" }, mobs = { 18805 }, encounter = { 732, 2466 } },
    { id = "TK_KaelThas", name = { "Kael'thas Sunstrider", "Kael'thas Caminante del Sol" }, mobs = { 19622 }, encounter = { 733, 2467 } },
}, { map = 550 })

C:AddInstance("SSC", "raid", { "Coilfang: Serpentshrine Cavern", "Reserva Colmillo Torcido: Caverna Santuario Serpiente" }, { 25 }, {
    { id = "SSC_Hydross", name = { "Hydross the Unstable", "Hydross el Inestable" }, mobs = { 21216 }, encounter = { 623, 2458 } },
    { id = "SSC_TheLurkerBelow", name = { "The Lurker Below", "El Rondador de abajo" }, mobs = { 21217 }, encounter = { 624, 2459 } },
    { id = "SSC_Leotheras", name = { "Leotheras the Blind", "Leotheras el Ciego" }, mobs = { 21215 }, encounter = { 625, 2460 } },
    { id = "SSC_Fathomlord", name = { "Fathom-Lord Karathress", "Señor de las profundidades Karathress" }, mobs = { 21214 }, encounter = { 626, 2461 } },
    { id = "SSC_Tidewalker", name = { "Morogrim Tidewalker", "Morogrim Levantamareas" }, mobs = { 21213 }, encounter = { 627, 2462 } },
    { id = "SSC_Vashj", name = { "Lady Vashj", "Lady Vashj" }, mobs = { 21212 }, encounter = { 628, 2463 } },
}, { map = 548 })

C:AddInstance("MAG", "raid", { "Magtheridon's Lair", "Guarida de Magtheridon" }, { 25 }, {
    { id = "MAG_Magtheridon", name = { "Magtheridon", "Magtheridon" }, mobs = { 17257 }, encounter = { 651, 2457 } },
}, { map = 544 })

C:AddInstance("GRUUL", "raid", { "Gruul's Lair", "Guarida de Gruul" }, { 25 }, {
    { id = "GRUUL_Maulgar", name = { "High King Maulgar", "Su majestad Maulgar" }, mobs = { 18831, 18832, 18834, 18835, 18836 }, encounter = { 649, 2455 } },
    { id = "GRUUL_Gruul", name = { "Gruul the Dragonkiller", "Gruul el Asesino de Dragones" }, mobs = { 19044 }, encounter = { 650, 2456 } },
}, { map = 565 })

C:AddInstance("ZA", "raid", { "Zul'Aman", "Zul'Aman" }, { 10 }, {
    { id = "ZA_Akilzon", name = { "Akil'zon", "Akil'zon" }, mobs = { 23574 }, encounter = { 1189, 2482 } },
    { id = "ZA_Nalorakk", name = { "Nalorakk", "Nalorakk" }, mobs = { 23576 }, encounter = { 1190, 2483 } },
    { id = "ZA_Janalai", name = { "Jan'alai", "Jan'alai" }, mobs = { 23578 }, encounter = { 1191, 2484 } },
    { id = "ZA_Halazzi", name = { "Halazzi", "Halazzi" }, mobs = { 23577 }, encounter = { 1192, 2485 } },
    { id = "ZA_Malacrass", name = { "Hex Lord Malacrass", "Señor aojador Malacrass" }, mobs = { 24239 }, encounter = { 1193, 2486 } },
    { id = "ZA_Zuljin", name = { "Zul'jin", "Zul'jin" }, mobs = { 23863 }, encounter = { 1194, 2487 } },
}, { map = 568 })

C:AddInstance("KARA", "raid", { "Karazhan", "Karazhan" }, { 10 }, {
    { id = "KARA_Attumen", name = { "Attumen the Huntsman", "Attumen el Montero" }, mobs = { 16151, 16152 }, encounter = { 652, 2444 } },
    { id = "KARA_Moroes", name = { "Moroes", "Moroes" }, mobs = { 15687 }, encounter = { 653, 2445 } },
    { id = "KARA_MaidenOfVirtue", name = { "Maiden of Virtue", "Doncella de Virtud" }, mobs = { 16457 }, encounter = { 654, 2446 } },
    { id = "KARA_Curator", name = { "The Curator", "Curator" }, mobs = { 15691 }, encounter = { 656, 2448 } },
    { id = "KARA_TerestianIllhoof", name = { "Terestian Illhoof", "Terestian Pezuña Enferma" }, mobs = { 15688 }, encounter = { 657, 2449 } },
    { id = "KARA_ShadeOfAran", name = { "Shade of Aran", "Sombra de Aran" }, mobs = { 16524 }, encounter = { 658, 2450 } },
    { id = "KARA_Netherspite", name = { "Netherspite", "Rencor Abisal" }, mobs = { 15689 }, encounter = { 659, 2451 } },
    { id = "KARA_Chess", name = { "Chess Event", "Evento de ajedrez" }, mobs = { 21684 }, encounter = { 660, 2452 } },
    { id = "KARA_PrinceMalchezaar", name = { "Prince Malchezaar", "Príncipe Malchezaar" }, mobs = { 15690 }, encounter = { 661, 2453 } },
    { id = "KARA_Nightbane", name = { "Nightbane", "Nocturno" }, mobs = { 17225 }, encounter = { 662, 2454 } },
    { id = "KARA_BigBadWolf", name = { "The Big Bad Wolf", "El Lobo Feroz" }, mobs = { 17521 } },
    { id = "KARA_RomuloAndJulianne", name = { "Romulo and Julianne", "Romulo y Julianne" }, mobs = { 17534, 17533 }, kill = "event" },
    { id = "KARA_WizardOfOz", name = { "Wizard of Oz", "Mago de Oz" }, mobs = { 18168 } },
}, { map = 532 })

C:AddInstance("OUT", "raid", { "Outland bosses", "Jefes de Terrallende" }, { 40 }, {
    { id = "OUT_Doomwalker", name = { "Doomwalker", "Caminante del Destino" }, mobs = { 17711 } },
    { id = "OUT_Kazzak", name = { "Doom Lord Kazzak", "Señor de fatalidad Kazzak" }, mobs = { 18728 } },
}, { world = true })

C:AddInstance("MGT", "party", { "Magister's Terrace", "Bancal del Magister" }, { 5 }, {
    { id = "MGT_Kaelthas", name = { "Kael'thas Sunstrider", "Kael'thas Caminante del Sol" }, mobs = { 24664 }, encounter = { 1894 } },
    { id = "MGT_Delrissa", name = { "Priestess Delrissa", "Sacerdotisa Delrissa" }, mobs = { 24560 }, encounter = { 1895 } },
    { id = "MGT_Selin", name = { "Selin Fireheart", "Selin Corazón de Fuego" }, mobs = { 24723 }, encounter = { 1897 } },
    { id = "MGT_Vexallus", name = { "Vexallus", "Vexallus" }, mobs = { 24744 }, encounter = { 1898 } },
}, { map = 585 })

C:AddInstance("SHH", "party", { "Hellfire Citadel: The Shattered Halls", "Ciudadela del Fuego Infernal: Salas Arrasadas" }, { 5 }, {
    { id = "SHH_Porung", name = { "Blood Guard Porung", "Guardia de sangre Porung" }, mobs = { 20923 }, encounter = { 1935 } },
    { id = "SHH_Nethekurse", name = { "Grand Warlock Nethekurse", "Brujo supremo Malbisal" }, mobs = { 16807 }, encounter = { 1936 } },
    { id = "SHH_Omrogg", name = { "Warbringer O'mrogg", "Belisario O'mrogg" }, mobs = { 16809 }, encounter = { 1937 } },
    { id = "SHH_Kargath", name = { "Warchief Kargath Bladefist", "Jefe de Guerra Kargath Garrafilada" }, mobs = { 16808 }, encounter = { 1938 } },
}, { map = 540 })

C:AddInstance("ARC", "party", { "Tempest Keep: The Arcatraz", "El Castillo de la Tempestad: El Arcatraz" }, { 5 }, {
    { id = "ARC_Dalliah", name = { "Dalliah the Doomsayer", "Dalliah la Decidora del Destino" }, mobs = { 20885 }, encounter = { 1913 } },
    { id = "ARC_Skyriss", name = { "Harbinger Skyriss", "Presagista Cieloriss" }, mobs = { 20912 }, encounter = { 1914 } },
    { id = "ARC_Soccothrates", name = { "Wrath-Scryer Soccothrates", "Arúspice de cólera Soccothrates" }, mobs = { 20886 }, encounter = { 1915 } },
    { id = "ARC_Zereketh", name = { "Zereketh the Unbound", "Zereketh el Desatado" }, mobs = { 20870 }, encounter = { 1916 } },
}, { map = 552 })

C:AddInstance("BOT", "party", { "Tempest Keep: The Botanica", "El Castillo de la Tempestad: El Invernáculo" }, { 5 }, {
    { id = "BOT_Sarannis", name = { "Commander Sarannis", "Comandante Sarannis" }, mobs = { 17976 }, encounter = { 1925 } },
    { id = "BOT_Freywinn", name = { "High Botanist Freywinn", "Gran botánico Freywinn" }, mobs = { 17975 }, encounter = { 1926 } },
    { id = "BOT_Laj", name = { "Laj", "Laj" }, mobs = { 17980 }, encounter = { 1927 } },
    { id = "BOT_Thorngrin", name = { "Thorngrin the Tender", "Thorngrin el Tierno" }, mobs = { 17978 }, encounter = { 1928 } },
    { id = "BOT_WarpSplinter", name = { "Warp Splinter", "Disidente de distorsión" }, mobs = { 17977 }, encounter = { 1929 } },
}, { map = 553 })

C:AddInstance("MECH", "party", { "Tempest Keep: The Mechanar", "El Castillo de la Tempestad: El Mechanar" }, { 5 }, {
    { id = "MECH_Sepethrea", name = { "Nethermancer Sepethrea", "Abisálica Sepethrea" }, mobs = { 19221 }, encounter = { 1930 } },
    { id = "MECH_Pathaleon", name = { "Pathaleon the Calculator", "Pathaleon el Calculador" }, mobs = { 19220 }, encounter = { 1931 } },
    { id = "MECH_Capacitus", name = { "Mechano-Lord Capacitus", "Lord-mecano Capacitus" }, mobs = { 19219 }, encounter = { 1932 } },
    { id = "MECH_Gyrokill", name = { "Gatewatcher Gyro-Kill", "Vigía de las puertas Giromata" }, mobs = { 19218 }, encounter = { 1933 } },
    { id = "MECH_Ironhand", name = { "Gatewatcher Iron-Hand", "Vigía de las puertas Manoyerro" }, mobs = { 19710 }, encounter = { 1934 } },
}, { map = 554 })

C:AddInstance("BM", "party", { "Opening of the Dark Portal", "Apertura de El Portal Oscuro" }, { 5 }, {
    { id = "BM_Aeonus", name = { "Aeonus", "Aeonus" }, mobs = { 17881 }, encounter = { 1919 } },
    { id = "BM_Deja", name = { "Chrono Lord Deja", "Cronolord Deja" }, mobs = { 17879 }, encounter = { 1920 } },
    { id = "BM_Temporus", name = { "Temporus", "Temporus" }, mobs = { 17880 }, encounter = { 1921 } },
}, { map = 269 })

C:AddInstance("OHB", "party", { "The Escape From Durnholde", "La Fuga de Durnholde" }, { 5 }, {
    { id = "OHB_Drake", name = { "Lieutenant Drake", "Teniente Draco" }, mobs = { 17848 }, encounter = { 1905 } },
    { id = "OHB_EpochHunter", name = { "Epoch Hunter", "Cazador de eras" }, mobs = { 18096 }, encounter = { 1906 } },
    { id = "OHB_Skarloc", name = { "Captain Skarloc", "Capitán Skarloc" }, mobs = { 17862 }, encounter = { 1907 } },
}, { map = 560 })

C:AddInstance("SLAB", "party", { "Auchindoun: Shadow Labyrinth", "Auchindoun: Laberinto de las Sombras" }, { 5 }, {
    { id = "SLAB_Hellmaw", name = { "Ambassador Hellmaw", "Embajador Faucinferno" }, mobs = { 18731 }, encounter = { 1908 } },
    { id = "SLAB_Inciter", name = { "Blackheart the Inciter", "Negrozón el Incitador" }, mobs = { 18667 }, encounter = { 1909 } },
    { id = "SLAB_Murmur", name = { "Murmur", "Murmullo" }, mobs = { 18708 }, encounter = { 1910 } },
    { id = "SLAB_Vorpil", name = { "Grandmaster Vorpil", "Maestro mayor Vorpil" }, mobs = { 18732 }, encounter = { 1911 } },
}, { map = 555 })

C:AddInstance("SETH", "party", { "Auchindoun: Sethekk Halls", "Auchindoun: Salas Sethekk" }, { 5 }, {
    { id = "SETH_Ikiss", name = { "Talon King Ikiss", "Rey Garra Ikiss" }, mobs = { 18473 }, encounter = { 1902 } },
    { id = "SETH_Syth", name = { "Darkweaver Syth", "Tejeoscuro Syth" }, mobs = { 18472 }, encounter = { 1903 } },
    { id = "SETH_Anzu", name = { "Anzu", "Anzu" }, mobs = { 23035 }, encounter = { 1904 } },
}, { map = 556 })

C:AddInstance("AC", "party", { "Auchindoun: Auchenai Crypts", "Auchindoun: Criptas Auchenai" }, { 5 }, {
    { id = "AC_Maladaar", name = { "Exarch Maladaar", "Exarca Maladaar" }, mobs = { 18373 }, encounter = { 1889 } },
    { id = "AC_Shirrak", name = { "Shirrak the Dead Watcher", "Shirrak el Vigía de los Muertos" }, mobs = { 18371 }, encounter = { 1890 } },
}, { map = 558 })

C:AddInstance("MT", "party", { "Auchindoun: Mana-Tombs", "Auchindoun: Tumbas de Maná" }, { 5 }, {
    { id = "MT_Shaffar", name = { "Nexus-Prince Shaffar", "Príncipe-nexo Shaffar" }, mobs = { 18344 }, encounter = { 1899 } },
    { id = "MT_Pandemonius", name = { "Pandemonius", "Pandemonius" }, mobs = { 18341 }, encounter = { 1900 } },
    { id = "MT_Yor", name = { "Yor", "Yor" }, mobs = { 22930 }, encounter = { 250 } },
    { id = "MT_Tavarok", name = { "Tavarok", "Tavarok" }, mobs = { 18343 }, encounter = { 1901 } },
}, { map = 557 })

C:AddInstance("SV", "party", { "Coilfang: The Steamvault", "Colmillo Torcido: Cámara de Vapor" }, { 5 }, {
    { id = "SV_Thespia", name = { "Hydromancer Thespia", "Hidromántica Thespia" }, mobs = { 17797 }, encounter = { 1942 } },
    { id = "SV_Steamrigger", name = { "Mekgineer Steamrigger", "Mekigeniero Vaporino" }, mobs = { 17796 }, encounter = { 1943 } },
    { id = "SV_Kalithresh", name = { "Warlord Kalithresh", "Señor de la Guerra Kalithresh" }, mobs = { 17798 }, encounter = { 1944 } },
}, { map = 545 })

C:AddInstance("UB", "party", { "Coilfang: The Underbog", "Colmillo Torcido: La Sotiénaga" }, { 5 }, {
    { id = "UB_Ghazan", name = { "Ghaz'an", "Ghaz'an" }, mobs = { 18105 }, encounter = { 1945 } },
    { id = "UB_Hungarfen", name = { "Hungarfen", "Panthambre" }, mobs = { 17770 }, encounter = { 1946 } },
    { id = "UB_Muselek", name = { "Swamplord Musel'ek", "Señor del pantano Musel'ek" }, mobs = { 17826 }, encounter = { 1947 } },
    { id = "UB_Stalker", name = { "The Black Stalker", "La acechadora negra" }, mobs = { 17882 }, encounter = { 1948 } },
}, { map = 546 })

C:AddInstance("SP", "party", { "Coilfang: The Slave Pens", "Colmillo Torcido: Recinto de los Esclavos" }, { 5 }, {
    { id = "SP_Mennu", name = { "Mennu the Betrayer", "Mennu el Traidor" }, mobs = { 17941 }, encounter = { 1939 } },
    { id = "SP_Quagmirran", name = { "Quagmirran", "Quagmirran" }, mobs = { 17942 }, encounter = { 1940 } },
    { id = "SP_Rokmar", name = { "Rokmar the Crackler", "Rokmar el Crujidor" }, mobs = { 17991 }, encounter = { 1941 } },
}, { map = 547 })

C:AddInstance("BF", "party", { "Hellfire Citadel: The Blood Furnace", "Ciudadela del Fuego Infernal: Horno de Sangre" }, { 5 }, {
    { id = "BF_Maker", name = { "The Maker", "El Hacedor" }, mobs = { 17381 }, encounter = { 1922 } },
    { id = "BF_Kelidan", name = { "Keli'dan the Breaker", "Keli'dan el Ultrajador" }, mobs = { 17377 }, encounter = { 1923 } },
    { id = "BF_Broggok", name = { "Broggok", "Broggok" }, mobs = { 17380 }, encounter = { 1924 } },
}, { map = 542 })

C:AddInstance("RAMP", "party", { "Hellfire Citadel: Ramparts", "Ciudadela del Fuego Infernal: Murallas" }, { 5 }, {
    { id = "RAMP_Omor", name = { "Omor the Unscarred", "Omor el Sinmarcas" }, mobs = { 17308 }, encounter = { 1891 } },
    { id = "RAMP_Vazruden", name = { "Vazruden the Herald", "Vazruden el Heraldo" }, mobs = { 17537, 17307 }, encounter = { 1892 } },
    { id = "RAMP_Gargolmar", name = { "Watchkeeper Gargolmar", "Guardián vigía Gargolmar" }, mobs = { 17306 }, encounter = { 1893 } },
}, { map = 543 })

-- imagen de cada instancia: su pantalla de carga
for k, v in pairs({ SWP = "Sunwell", BT = "BlackTemple", HYJAL = "CAVERNSTIME", TK = "TEMPESTKEEP", SSC = "COILFANG", MAG = "HELLFIRECITADELRAID", GRUUL = "GRUULSLAIR", ZA = "ZULAMAN", KARA = "Karazhan", MGT = "Sunwell5Man", SHH = "HELLFIRECITADEL", ARC = "TEMPESTKEEP", BOT = "TEMPESTKEEP", MECH = "TEMPESTKEEP", BM = "CAVERNSTIME", OHB = "CAVERNSTIME", SLAB = "AUCHINDOUN", SETH = "AUCHINDOUN", AC = "AUCHINDOUN", MT = "AUCHINDOUN", SV = "COILFANG", UB = "COILFANG", SP = "COILFANG", BF = "HELLFIRECITADEL", RAMP = "HELLFIRECITADEL" }) do C.BOSS_ART[k] = C.BOSS_ART[k] or v end
C.BOSS_HOME = C.BOSS_HOME or { page = "inst:BT", art = C.BOSS_ART.BT, icon = "Achievement_Boss_Illidan" }
