-- Generado por tools/gen_jefes.js (nombres y orden: tablas del juego; criaturas: datos de encuentro). No editar a mano.
-- luacheck: ignore 631
local C = Centinela
C.BOSS_PACK = "Classic"

C:AddInstance("NAXX40", "raid", { "Naxxramas", "Naxxramas" }, { 40 }, {
    { id = "NAXX40_AnubRekhan", name = { "Anub'Rekhan", "Anub'Rekhan" }, mobs = { 15956 }, encounter = { 1107 } },
    { id = "NAXX40_Faerlina", name = { "Grand Widow Faerlina", "Gran Viuda Faerlina" }, mobs = { 15953 }, encounter = { 1110 } },
    { id = "NAXX40_Maexxna", name = { "Maexxna", "Maexxna" }, mobs = { 15952 }, encounter = { 1116 } },
    { id = "NAXX40_Noth", name = { "Noth the Plaguebringer", "Noth el Pesteador" }, mobs = { 15954 }, encounter = { 1117 } },
    { id = "NAXX40_Heigan", name = { "Heigan the Unclean", "Heigan el Impuro" }, mobs = { 15936 }, encounter = { 1112 } },
    { id = "NAXX40_Loatheb", name = { "Loatheb", "Loatheb" }, mobs = { 16011 }, encounter = { 1115 } },
    { id = "NAXX40_Razuvious", name = { "Instructor Razuvious", "Instructor Razuvious" }, mobs = { 16061 }, encounter = { 1113 } },
    { id = "NAXX40_Gothik", name = { "Gothik the Harvester", "Gothik el Cosechador" }, mobs = { 16060 }, encounter = { 1109 } },
    { id = "NAXX40_Horsemen", name = { "The Four Horsemen", "Los Cuatro Jinetes" }, mobs = { 16062, 16063, 16064, 16065 }, encounter = { 1121 } },
    { id = "NAXX40_Patchwerk", name = { "Patchwerk", "Remendejo" }, mobs = { 16028 }, encounter = { 1118 } },
    { id = "NAXX40_Grobbulus", name = { "Grobbulus", "Grobbulus" }, mobs = { 15931 }, encounter = { 1111 } },
    { id = "NAXX40_Gluth", name = { "Gluth", "Gluth" }, mobs = { 15932 }, encounter = { 1108 } },
    { id = "NAXX40_Thaddius", name = { "Thaddius", "Thaddius" }, mobs = { 15928 }, encounter = { 1120 } },
    { id = "NAXX40_Sapphiron", name = { "Sapphiron", "Safirón" }, mobs = { 15989 }, encounter = { 1119 } },
    { id = "NAXX40_KelThuzad", name = { "Kel'Thuzad", "Kel'Thuzad" }, mobs = { 15990 }, encounter = { 1114 } },
}, { map = 533 })

C:AddInstance("AQ40", "raid", { "Ahn'Qiraj Temple", "Templo de Ahn'Qiraj" }, { 40 }, {
    { id = "AQ40_Skeram", name = { "The Prophet Skeram", "El profeta Skeram" }, mobs = { 15263 }, encounter = { 709 } },
    { id = "AQ40_ThreeBugs", name = { "Silithid Royalty", "Realeza silítida" }, mobs = { 15544, 15511, 15543 }, encounter = { 710 } },
    { id = "AQ40_Sartura", name = { "Battleguard Sartura", "Guardia de batalla Sartura" }, mobs = { 15516 }, encounter = { 711 } },
    { id = "AQ40_Fankriss", name = { "Fankriss the Unyielding", "Fankriss el Implacable" }, mobs = { 15510 }, encounter = { 712 } },
    { id = "AQ40_Viscidus", name = { "Viscidus", "Viscidus" }, mobs = { 15299 }, encounter = { 713 } },
    { id = "AQ40_Huhuran", name = { "Princess Huhuran", "Princesa Huhuran" }, mobs = { 15509 }, encounter = { 714 } },
    { id = "AQ40_TwinEmps", name = { "Twin Emperors", "Emperadores Gemelos" }, mobs = { 15276, 15275 }, encounter = { 715 } },
    { id = "AQ40_Ouro", name = { "Ouro", "Ouro" }, mobs = { 15517 }, encounter = { 716 } },
    { id = "AQ40_CThun", name = { "C'thun", "C'Thun" }, mobs = { 15589, 15727 }, encounter = { 717 } },
}, { map = 531 })

C:AddInstance("BWL", "raid", { "Blackwing Lair", "Guarida Alanegra" }, { 40 }, {
    { id = "BWL_Razorgore", name = { "Razorgore the Untamed", "Sangrevaja el Indomable" }, mobs = { 12435 }, kill = "event", encounter = { 610 } },
    { id = "BWL_Vaelastrasz", name = { "Vaelastrasz the Corrupt", "Vaelastrasz el Corrupto" }, mobs = { 13020 }, encounter = { 611 } },
    { id = "BWL_Broodlord", name = { "Broodlord Lashlayer", "Señor de prole Capazote" }, mobs = { 12017 }, encounter = { 612 } },
    { id = "BWL_Firemaw", name = { "Firemaw", "Faucefogo" }, mobs = { 11983 }, encounter = { 613 } },
    { id = "BWL_Ebonroc", name = { "Ebonroc", "Ebanorroca" }, mobs = { 14601 }, encounter = { 614 } },
    { id = "BWL_Flamegor", name = { "Flamegor", "Flamagor" }, mobs = { 11981 }, encounter = { 615 } },
    { id = "BWL_Chromaggus", name = { "Chromaggus", "Chromaggus" }, mobs = { 14020 }, encounter = { 616 } },
    { id = "BWL_Nefarian", name = { "Nefarian", "Nefarian" }, mobs = { 11583 }, encounter = { 617 } },
}, { map = 469 })

C:AddInstance("MC", "raid", { "Molten Core", "Núcleo de Magma" }, { 40 }, {
    { id = "MC_Lucifron", name = { "Lucifron", "Lucifron" }, mobs = { 12118 }, encounter = { 663 } },
    { id = "MC_Magmadar", name = { "Magmadar", "Magmadar" }, mobs = { 11982 }, encounter = { 664 } },
    { id = "MC_Gehennas", name = { "Gehennas", "Gehennas" }, mobs = { 12259 }, encounter = { 665 } },
    { id = "MC_Garr", name = { "Garr", "Garr" }, mobs = { 12057 }, encounter = { 666 } },
    { id = "MC_Shazzrah", name = { "Shazzrah", "Shazzrah" }, mobs = { 12264 }, encounter = { 667 } },
    { id = "MC_Geddon", name = { "Baron Geddon", "Barón Geddon" }, mobs = { 12056 }, encounter = { 668 } },
    { id = "MC_Sulfuron", name = { "Sulfuron Harbinger", "Sulfuron Presagista" }, mobs = { 12098 }, encounter = { 669 } },
    { id = "MC_Golemagg", name = { "Golemagg the Incinerator", "Golemagg el Incinerador" }, mobs = { 11988 }, encounter = { 670 } },
    { id = "MC_Majordomo", name = { "Majordomo Executus", "Mayordomo Executus" }, mobs = { 12018, 11663, 11664 }, kill = "event", encounter = { 671 } },
    { id = "MC_Ragnaros", name = { "Ragnaros", "Ragnaros" }, mobs = { 11502 }, encounter = { 672 } },
}, { map = 409 })

C:AddInstance("ONY40", "raid", { "Onyxia's Lair", "Guarida de Onyxia" }, { 40 }, {
    { id = "ONY40_Onyxia", name = { "Onyxia", "Onyxia" }, mobs = { 10184 }, encounter = { 1084 } },
}, { map = 249 })

C:AddInstance("ZG20", "raid", { "Zul'Gurub", "Zul'Gurub" }, { 20 }, {
    { id = "ZG20_Jeklik", name = { "High Priestess Jeklik", "Suma Sacerdotisa Jeklik" }, mobs = { 14517 }, encounter = { 785 } },
    { id = "ZG20_Venoxis", name = { "High Priest Venoxis", "Sumo Sacerdote Venoxis" }, mobs = { 14507 }, encounter = { 784 } },
    { id = "ZG20_Marli", name = { "High Priestess Mar'li", "Suma Sacerdotisa Mar'li" }, mobs = { 14510 }, encounter = { 786 } },
    { id = "ZG20_Bloodlord", name = { "Bloodlord Mandokir", "Señor sangriento Mandokir" }, mobs = { 11382, 14988 }, encounter = { 787 } },
    { id = "ZG20_EdgeOfMadness", name = { "Edge of Madness", "Extremo de la Locura" }, mobs = { 15083 }, encounter = { 788 } },
    { id = "ZG20_Thekal", name = { "High Priest Thekal", "Sumo Sacerdote Thekal" }, mobs = { 14509, 11348, 11347 }, kill = "event", encounter = { 789 } },
    { id = "ZG20_Gahzranka", name = { "Gahz'ranka", "Gahz'ranka" }, mobs = { 15114 }, encounter = { 790 } },
    { id = "ZG20_Arlokk", name = { "High Priestess Arlokk", "Suma Sacerdotisa Arlokk" }, mobs = { 14515 }, encounter = { 791 } },
    { id = "ZG20_Jindo", name = { "Jin'do the Hexxer", "Jin'do el Malhechor" }, mobs = { 11380 }, encounter = { 792 } },
    { id = "ZG20_Hakkar", name = { "Hakkar", "Hakkar" }, mobs = { 14834 }, encounter = { 793 } },
}, { map = 309 })

C:AddInstance("AQ20", "raid", { "Ruins of Ahn'Qiraj", "Ruinas de Ahn'Qiraj" }, { 20 }, {
    { id = "AQ20_Kurinnaxx", name = { "Kurinnaxx", "Kurinnaxx" }, mobs = { 15348 }, encounter = { 718 } },
    { id = "AQ20_Rajaxx", name = { "General Rajaxx", "General Rajaxx" }, mobs = { 15341 }, encounter = { 719 } },
    { id = "AQ20_Moam", name = { "Moam", "Moam" }, mobs = { 15340 }, encounter = { 720 } },
    { id = "AQ20_Buru", name = { "Buru the Gorger", "Buru el Manducador" }, mobs = { 15370 }, encounter = { 721 } },
    { id = "AQ20_Ayamiss", name = { "Ayamiss the Hunter", "Ayamiss el Cazador" }, mobs = { 15369 }, encounter = { 722 } },
    { id = "AQ20_Ossirian", name = { "Ossirian the Unscarred", "Osirio el Sinmarcas" }, mobs = { 15339 }, encounter = { 723 } },
}, { map = 509 })

C:AddInstance("AZE", "raid", { "World bosses", "Jefes del mundo" }, { 40 }, {
    { id = "AZE_Azuregos", name = { "Azuregos", "Azuregos" }, mobs = { 6109 }, encounter = { 3027 } },
    { id = "AZE_Emeriss", name = { "Emeriss", "Emeriss" }, mobs = { 14889 }, encounter = { 3111 } },
    { id = "AZE_KazzakClassic", name = { "Lord Kazzak", "Lord Kazzak" }, mobs = { 12397 }, encounter = { 3026 } },
    { id = "AZE_Lethon", name = { "Lethon", "Lethon" }, mobs = { 14888 }, encounter = { 3112 } },
    { id = "AZE_Taerar", name = { "Taerar", "Taerar" }, mobs = { 14890 }, encounter = { 3113 } },
    { id = "AZE_Ysondre", name = { "Ysondre", "Ysondre" }, mobs = { 14887 }, encounter = { 3114 } },
}, { world = true })

C:AddInstance("STRAT", "party", { "Stratholme", "Stratholme" }, { 5 }, {
    { id = "STRAT_HearthsingerForresten", name = { "Hearthsinger Forresten", "Escupezones Foreste" }, mobs = { 10558 }, encounter = { 473 } },
    { id = "STRAT_TimmytheCruel", name = { "Timmy the Cruel", "Timmy el Cruel" }, mobs = { 10808 }, encounter = { 474 } },
    { id = "STRAT_CommanderMalor", name = { "Malor the Zealous", "Malor el Entusiasta" }, mobs = { 11032 }, encounter = { 476 } },
    { id = "STRAT_WilleyHopebreaker", name = { "Cannon Master Willey", "Cañonero Jefe Willey" }, mobs = { 10997 }, encounter = { 475 } },
    { id = "STRAT_InstructorGalford", name = { "Archivist Galford", "Archivista Galford" }, mobs = { 10811 }, encounter = { 477 } },
    { id = "STRAT_Balnazzar", name = { "Balnazzar", "Balnazzar" }, mobs = { 10812, 10813 }, encounter = { 478 } },
    { id = "STRAT_TheUnforgiven", name = { "The Unforgiven", "El imperdonable" }, mobs = { 10516 }, encounter = { 472 } },
    { id = "STRAT_BaronessAnastari", name = { "Baroness Anastari", "Baronesa Anastari" }, mobs = { 10436 }, encounter = { 479 } },
    { id = "STRAT_Narubenkan", name = { "Nerub'enkan", "Nerub'enkan" }, mobs = { 10437 }, encounter = { 480 } },
    { id = "STRAT_MalekithePallid", name = { "Maleki the Pallid", "Maleki el Pálido" }, mobs = { 10438 }, encounter = { 481 } },
    { id = "STRAT_MagistrateBarthilas", name = { "Magistrate Barthilas", "Magistrado Barthilas" }, mobs = { 10435 }, encounter = { 482 } },
    { id = "STRAT_RamsteintheGorger", name = { "Ramstein the Gorger", "Ramstein el Empachador" }, mobs = { 10439 }, encounter = { 483 } },
    { id = "STRAT_LordAuriusRivendare", name = { "Baron Rivendare", "Barón Osahendido" }, mobs = { 10440 }, encounter = { 484 } },
    { id = "STRAT_PostmasterMalown", name = { "Postmaster Malown", "Postmaster Malown" }, mobs = { 11143 }, encounter = { 1885, 2798 } },
}, { map = 329 })

C:AddInstance("SCHOLO", "party", { "Scholomance", "Scholomance" }, { 5 }, {
    { id = "SCHOLO_DarkmasterGandling", name = { "Darkmaster Gandling", "Darkmaster Gandling" }, mobs = { 1853 }, encounter = { 2801 } },
    { id = "SCHOLO_DoctorTheolenKrastinov", name = { "Doctor Theolen Krastinov", "Doctor Theolen Krastinov" }, mobs = { 11261 }, encounter = { 2802 } },
    { id = "SCHOLO_InstructorMalicia", name = { "Instructor Malicia", "Instructor Malicia" }, mobs = { 10505 }, encounter = { 2803 } },
    { id = "SCHOLO_JandiceBarov", name = { "Jandice Barov", "Jandice Barov" }, mobs = { 10503 }, encounter = { 2804 } },
    { id = "SCHOLO_KirtonostheHerald", name = { "Kirtonosthe Herald", "Kirtonosthe Herald" }, mobs = { 10506 } },
    { id = "SCHOLO_LadyIlluciaBarov", name = { "Lady Illucia Barov", "Lady Illucia Barov" }, mobs = { 10502 }, encounter = { 2806 } },
    { id = "SCHOLO_LordAlexeiBarov", name = { "Lord Alexei Barov", "Lord Alexei Barov" }, mobs = { 10504 }, encounter = { 2807 } },
    { id = "SCHOLO_LorekeeperPolkelt", name = { "Lorekeeper Polkelt", "Lorekeeper Polkelt" }, mobs = { 10901 }, encounter = { 2808 } },
    { id = "SCHOLO_MardukBlackpool", name = { "Marduk Blackpool", "Marduk Blackpool" }, mobs = { 10433 }, encounter = { 2809 } },
    { id = "SCHOLO_RasFrostwhisper", name = { "Ras Frostwhisper", "Ras Frostwhisper" }, mobs = { 10508 } },
    { id = "SCHOLO_Rattlegore", name = { "Rattlegore", "Rattlegore" }, mobs = { 11622 }, encounter = { 2811 } },
    { id = "SCHOLO_TheRavenian", name = { "The Ravenian", "The Ravenian" }, mobs = { 10507 }, encounter = { 2812 } },
    { id = "SCHOLO_Vectus", name = { "Vectus", "Vectus" }, mobs = { 10432 }, encounter = { 2813 } },
}, { map = 289 })

C:AddInstance("DIRE", "party", { "Dire Maul", "La Masacre" }, { 5 }, {
    { id = "DIRE_Alzzin", name = { "Alzzin the Wildshaper", "Alzzin el Formaferal" }, mobs = { 11492 }, encounter = { 346 } },
    { id = "DIRE_TendrisWarpwood", name = { "Tendris Warpwood", "Tendris Madeguerra" }, mobs = { 11489 }, encounter = { 350 } },
    { id = "DIRE_IllyannaRavensoak", name = { "Illyanna Ravenoak", "Illyanna Roblecuervo" }, mobs = { 11488 }, encounter = { 347 } },
    { id = "DIRE_MagisterKelendris", name = { "Magister Kalendris", "Magíster Kalendris" }, mobs = { 11487 }, encounter = { 348 } },
    { id = "DIRE_Immolthar", name = { "Immol'thar", "Immol'thar" }, mobs = { 11496 }, encounter = { 349 } },
    { id = "DIRE_PrinceTortheldrin", name = { "Prince Tortheldrin", "Príncipe Tortheldrin" }, mobs = { 11486 }, encounter = { 361 } },
    { id = "DIRE_GuardMoldar", name = { "Guard Mol'dar", "Guardia Mol'dar" }, mobs = { 14326 }, encounter = { 362 } },
    { id = "DIRE_StomperKreeg", name = { "Stomper Kreeg", "Vapuleador Kreeg" }, mobs = { 14322 }, encounter = { 363 } },
    { id = "DIRE_GuardFengus", name = { "Guard Fengus", "Guardia Fengus" }, mobs = { 14321 }, encounter = { 364 } },
    { id = "DIRE_GuardSlipkik", name = { "Guard Slip'kik", "Guardia Slip'kik" }, mobs = { 14323 }, encounter = { 365 } },
    { id = "DIRE_CaptainKromcrush", name = { "Captain Kromcrush", "Capitán Kromcrush" }, mobs = { 14325 }, encounter = { 366 } },
    { id = "DIRE_ChoRush", name = { "Cho'Rush the Observer", "Cho'Rush el Observador" }, mobs = { 14324 }, kill = "event", encounter = { 367 } },
    { id = "DIRE_KingGordok", name = { "King Gordok", "Rey Gordok" }, mobs = { 11501 }, encounter = { 368 } },
    { id = "DIRE_Hydrospawn", name = { "Hydrospawn", "Hydrospawn" }, mobs = { 13280 }, encounter = { 344 } },
    { id = "DIRE_Lethtendris", name = { "Lethtendris", "Lethtendris" }, mobs = { 14327 }, encounter = { 345 } },
    { id = "DIRE_ZevrimThornhoof", name = { "Zevrim Thornhoof", "Zevrim Thornhoof" }, mobs = { 11490 }, encounter = { 343 } },
}, { map = 429 })

C:AddInstance("BRS", "party", { "Blackrock Spire", "Cumbre de Roca Negra" }, { 5 }, {
    { id = "BRS_HighlordOmokk", name = { "Highlord Omokk", "Alto Señor Omokk" }, mobs = { 9196 }, encounter = { 267 } },
    { id = "BRS_ShadowHunterVoshgajin", name = { "Shadow Hunter Vosh'gajin", "Cazador de las Sombras Vosh'gajin" }, mobs = { 9236 }, encounter = { 268 } },
    { id = "BRS_WarMasterVoone", name = { "War Master Voone", "Maestro de guerra Voone" }, mobs = { 9237 }, encounter = { 269 } },
    { id = "BRS_MotherSmolderweb", name = { "Mother Smolderweb", "Madre Telabrasada" }, mobs = { 10596 }, encounter = { 270 } },
    { id = "BRS_UrokDoomhowl", name = { "Urok Doomhowl", "Urok Aullapocalipsis" }, mobs = { 10584 }, encounter = { 271 } },
    { id = "BRS_QuartermasterZigris", name = { "Quartermaster Zigris", "Intendente Zigris" }, mobs = { 9736 }, encounter = { 272 } },
    { id = "BRS_Halycon", name = { "Halycon", "Halycon" }, mobs = { 10220 }, encounter = { 274 } },
    { id = "BRS_Gizrul", name = { "Gizrul the Slavener", "Gizrul el esclavista" }, mobs = { 10268 }, encounter = { 273 } },
    { id = "BRS_OverlordWyrmthalak", name = { "Overlord Wyrmthalak", "Señor supremo Vermiothalak" }, mobs = { 9568 }, encounter = { 275 } },
    { id = "BRS_GeneralDrakkisath", name = { "General Drakkisath", "General Drakkisath" }, mobs = { 10363 }, encounter = { 3069 } },
    { id = "BRS_GoralukAnvilcrack", name = { "Goraluk Anvilcrack", "Goraluk Anvilcrack" }, mobs = { 10899 } },
    { id = "BRS_JedRunewatcher", name = { "Jed Runewatcher", "Jed Runewatcher" }, mobs = { 10509 } },
    { id = "BRS_LordValthalak", name = { "Lord Valthalak", "Lord Valthalak" }, mobs = { 16042 }, encounter = { 3070 } },
    { id = "BRS_PyroguardEmberseer", name = { "Pyroguard Emberseer", "Pyroguard Emberseer" }, mobs = { 9816 }, encounter = { 3062 } },
    { id = "BRS_SolakarFlamewreath", name = { "Solakar Flamewreath", "Solakar Flamewreath" }, mobs = { 10264 } },
    { id = "BRS_TheBeast", name = { "The Beast", "The Beast" }, mobs = { 10430 }, encounter = { 3068 } },
    { id = "BRS_WarchiefRendBlackhand", name = { "Warchief Rend Blackhand", "Warchief Rend Blackhand" }, mobs = { 10339, 10429 }, encounter = { 3063 } },
}, { map = 229 })

C:AddInstance("BRD", "party", { "Blackrock Depths", "Profundidades de Roca Negra" }, { 5 }, {
    { id = "BRD_Gerstahn", name = { "High Interrogator Gerstahn", "Alta interrogadora Gerstahn" }, mobs = { 9018 }, encounter = { 227 } },
    { id = "BRD_LordRoccor", name = { "Lord Roccor", "Lord Roccor" }, mobs = { 9025 }, encounter = { 228 } },
    { id = "BRD_HoundmasterGrebmar", name = { "Houndmaster Grebmar", "Domador de jaurías Grebmar" }, mobs = { 9319 }, encounter = { 229 } },
    { id = "BRD_RingofLaw", name = { "Ring of Law", "Círculo de la Ley" }, mobs = { 9028, 9031, 9029, 9030, 9032, 9027 }, encounter = { 230 } },
    { id = "BRD_PyromancerLoregrain", name = { "Pyromancer Loregrain", "Piromántico Cultugrano" }, mobs = { 9024 }, encounter = { 231 } },
    { id = "BRD_LordIncendius", name = { "Lord Incendius", "Lord Incendius" }, mobs = { 9017 }, encounter = { 232 } },
    { id = "BRD_WardenStilgiss", name = { "Warder Stilgiss", "Guarda Stilgiss" }, mobs = { 9041 }, encounter = { 233 } },
    { id = "BRD_FineousDarkvire", name = { "Fineous Darkvire", "Finoso Virunegro" }, mobs = { 9056 }, encounter = { 234 } },
    { id = "BRD_BaelGar", name = { "Bael'Gar", "Bael'Gar" }, mobs = { 9016 }, encounter = { 235 } },
    { id = "BRD_GeneralAngerforge", name = { "General Angerforge", "General Forjira" }, mobs = { 9033 }, encounter = { 236 } },
    { id = "BRD_GolemLordArgelmach", name = { "Golem Lord Argelmach", "Señor gólem Argelmach" }, mobs = { 8983 }, encounter = { 237 } },
    { id = "BRD_HurleyBlackbreath", name = { "Hurley Blackbreath", "Hurley Negrálito" }, mobs = { 9537 }, encounter = { 238 } },
    { id = "BRD_Phalanx", name = { "Phalanx", "Falange" }, mobs = { 9502 }, encounter = { 239 } },
    { id = "BRD_PluggerSpazzring", name = { "Plugger Spazzring", "Plugger Aropatoso" }, mobs = { 9499 }, encounter = { 241 } },
    { id = "BRD_AmbassadorFlamelash", name = { "Ambassador Flamelash", "Embajador Latifuego" }, mobs = { 9156 }, encounter = { 242 } },
    { id = "BRD_TheSeven", name = { "The Seven", "Los Siete" }, mobs = { 9035, 9039, 9040, 9037, 9034, 9038, 9036 }, encounter = { 243 } },
    { id = "BRD_Magmus", name = { "Magmus", "Magmus" }, mobs = { 9938 }, encounter = { 244 } },
    { id = "BRD_EmperorDagranThaurissan", name = { "Emperor Dagran Thaurissan", "Emperor Dagran Thaurissan" }, mobs = { 9019 }, encounter = { 245, 2790 } },
}, { map = 230 })

C:AddInstance("ST", "party", { "Sunken Temple", "Templo Sumergido" }, { 5 }, {
    { id = "ST_AvatarofHakkar", name = { "Avatar of Hakkar", "Avatar de Hakkar" }, mobs = { 8443 }, encounter = { 492, 2956 } },
    { id = "ST_JammalantheProphet", name = { "Jammal'an the Prophet", "Jammal'an el Profeta" }, mobs = { 5710 }, encounter = { 488 } },
    { id = "ST_Dreamscythe", name = { "Dreamscythe", "Guadañasueños" }, mobs = { 5721 }, encounter = { 486 } },
    { id = "ST_Weaver", name = { "Weaver", "Sastrón" }, mobs = { 5720 }, encounter = { 487 } },
    { id = "ST_Morphaz", name = { "Morphaz", "Morphaz" }, mobs = { 5719 }, encounter = { 490 } },
    { id = "ST_Hazzas", name = { "Hazzas", "Hazzas" }, mobs = { 5722 }, encounter = { 491 } },
    { id = "ST_ShadeofEranikus", name = { "Shade of Eranikus", "Sombra de Eranikus" }, mobs = { 5709 }, encounter = { 493, 2959 } },
}, { map = 109 })

C:AddInstance("MARA", "party", { "Maraudon", "Maraudon" }, { 5 }, {
    { id = "MARA_Noxxion", name = { "Noxxion", "Noxxion" }, mobs = { 13282 }, encounter = { 422 } },
    { id = "MARA_Razorlash", name = { "Razorlash", "Latisable" }, mobs = { 12258 }, encounter = { 423 } },
    { id = "MARA_TinkererGizlock", name = { "Tinkerer Gizlock", "Manitas Gizlock" }, mobs = { 13601 }, encounter = { 427 } },
    { id = "MARA_LordVyletongue", name = { "Lord Vyletongue", "Lord Lenguavil" }, mobs = { 12236 }, encounter = { 424 } },
    { id = "MARA_CelebrastheCursed", name = { "Celebras the Cursed", "Celebras el Maldito" }, mobs = { 12225 }, encounter = { 425 } },
    { id = "MARA_Landslide", name = { "Landslide", "Derrumblo" }, mobs = { 12203 }, encounter = { 426 } },
    { id = "MARA_Rotgrip", name = { "Rotgrip", "Escamapodrida" }, mobs = { 13596 }, encounter = { 428 } },
    { id = "MARA_PrincessTheradras", name = { "Princess Theradras", "Princesa Theradras" }, mobs = { 12201 }, encounter = { 429 } },
}, { map = 349 })

C:AddInstance("ZF", "party", { "Zul'Farrak", "Zul'Farrak" }, { 5 }, {
    { id = "ZF_HydromancerVelrath", name = { "Hydromancer Velratha", "Hidromántica Velratha" }, mobs = { 7795 }, encounter = { 593 } },
    { id = "ZF_Gahzrilla", name = { "Gahz'rilla", "Gahz'rilla" }, mobs = { 7273 }, encounter = { 594 } },
    { id = "ZF_Antusul", name = { "Antu'sul", "Antu'sul" }, mobs = { 8127 }, encounter = { 595 } },
    { id = "ZF_ThekatheMartyr", name = { "Theka the Martyr", "Theka el Mártir" }, mobs = { 7272 }, encounter = { 596 } },
    { id = "ZF_WitchDoctorZumrah", name = { "Witch Doctor Zum'rah", "Médico brujo Zum'rah" }, mobs = { 7271 }, encounter = { 597 } },
    { id = "ZF_NekrumSezzziz", name = { "Nekrum Gutchewer", "Nekrum Cometripas" }, mobs = { 7796, 7275 }, encounter = { 598, 599 } },
    { id = "ZF_ChiefUkorzSandscalp", name = { "Chief Ukorz Sandscalp", "Jefe Ukorz Cabellarena" }, mobs = { 7267 }, encounter = { 600 } },
}, { map = 209 })

C:AddInstance("ULDA", "party", { "Uldaman", "Uldaman" }, { 5 }, {
    { id = "ULDA_Revelosh", name = { "Revelosh", "Revelosh" }, mobs = { 6910 }, encounter = { 547 } },
    { id = "ULDA_TheLostDwarves", name = { "The Lost Dwarves", "Los enanos desaparecidos" }, mobs = { 6906, 6907, 6908 }, encounter = { 548 } },
    { id = "ULDA_Ironaya", name = { "Ironaya", "Hierraya" }, mobs = { 7228 }, encounter = { 549 } },
    { id = "ULDA_ObsidianSentinel", name = { "Obsidian Sentinel", "Centinela Obsidiano" }, mobs = { 7023 }, encounter = { 1887 } },
    { id = "ULDA_AncientStoneKeeper", name = { "Ancient Stone Keeper", "Vigilante pétreo anciano" }, mobs = { 7206 }, encounter = { 551 } },
    { id = "ULDA_GalgannFirehammer", name = { "Galgann Firehammer", "Galgann Flamartillo" }, mobs = { 7291 }, encounter = { 552 } },
    { id = "ULDA_Grimlok", name = { "Grimlok", "Grimlok" }, mobs = { 4854 }, encounter = { 553 } },
    { id = "ULDA_Archaedas", name = { "Archaedas", "Archaedas" }, mobs = { 2748 }, encounter = { 554 } },
}, { map = 70 })

C:AddInstance("RFD", "party", { "Razorfen Downs", "Zahúrda Rajacieno" }, { 5 }, {
    { id = "RFD_AmnennartheColdbringer", name = { "Amnennarthe Coldbringer", "Amnennarthe Coldbringer" }, mobs = { 7358 }, encounter = { 2785 } },
    { id = "RFD_Glutton", name = { "Glutton", "Glutton" }, mobs = { 8567 }, encounter = { 2784 } },
    { id = "RFD_MordreshFireEye", name = { "Mordresh Fire Eye", "Mordresh Fire Eye" }, mobs = { 7357 }, encounter = { 2782 } },
    { id = "RFD_PlaguemawtheRotting", name = { "Plaguemawthe Rotting", "Plaguemawthe Rotting" }, mobs = { 7356 }, encounter = { 2781 } },
    { id = "RFD_Ragglesnout", name = { "Ragglesnout", "Ragglesnout" }, mobs = { 7354 }, encounter = { 2783 } },
    { id = "RFD_Tutenkash", name = { "Tutenkash", "Tutenkash" }, mobs = { 7355 }, encounter = { 2780 } },
}, { map = 129 })

C:AddInstance("SM", "party", { "Scarlet Monastery", "Monasterio Escarlata" }, { 5 }, {
    { id = "SM_InterrogatorVishas", name = { "Interrogator Vishas", "Interrogador Vishas" }, mobs = { 3983 }, encounter = { 444 } },
    { id = "SM_HoundmasterLoksey", name = { "Houndmaster Loksey", "Domador de jaurías Loksey" }, mobs = { 3974 }, encounter = { 446 } },
    { id = "SM_ArcanistDoan", name = { "Arcanist Doan", "Arcanista Doan" }, mobs = { 6487 }, encounter = { 447 } },
    { id = "SM_Herod", name = { "Herod", "Herod" }, mobs = { 3975 }, encounter = { 448 } },
    { id = "SM_HighInquisitorFairbanks", name = { "High Inquisitor Fairbanks", "Alto inquisidor Ribalimpia" }, mobs = { 4542 }, encounter = { 449 } },
    { id = "SM_MograineandWhitemane", name = { "High Inquisitor Whitemane", "Alta inquisidora Melenablanca" }, mobs = { 3977, 3976 }, kill = "event", encounter = { 450 } },
    { id = "SM_BloodmageThalnos", name = { "Bloodmage Thalnos", "Bloodmage Thalnos" }, mobs = { 4543 }, encounter = { 2779 } },
}, { map = 189 })

C:AddInstance("RFK", "party", { "Razorfen Kraul", "Horado Rajacieno" }, { 5 }, {
    { id = "RFK_AgathelostheRaging", name = { "Agathelosthe Raging", "Agathelosthe Raging" }, mobs = { 4422 }, encounter = { 2777 } },
    { id = "RFK_AggemThorncurse", name = { "Aggem Thorncurse", "Aggem Thorncurse" }, mobs = { 4424 }, encounter = { 2774 } },
    { id = "RFK_BlindHunter", name = { "Blind Hunter", "Blind Hunter" }, mobs = { 4425 } },
    { id = "RFK_CharlgaRazorflank", name = { "Charlga Razorflank", "Charlga Razorflank" }, mobs = { 4421 }, encounter = { 2778 } },
    { id = "RFK_DeathSpeakerJargba", name = { "Death Speaker Jargba", "Death Speaker Jargba" }, mobs = { 4428 }, encounter = { 2775 } },
    { id = "RFK_EarthcallerHalmgar", name = { "Earthcaller Halmgar", "Earthcaller Halmgar" }, mobs = { 4842 } },
    { id = "RFK_OverlordRamtusk", name = { "Overlord Ramtusk", "Overlord Ramtusk" }, mobs = { 4420 }, encounter = { 2776 } },
    { id = "RFK_Roogug", name = { "Roogug", "Roogug" }, mobs = { 6168 }, encounter = { 2773 } },
}, { map = 47 })

C:AddInstance("GNOMER", "party", { "Gnomeregan", "Gnomeregan" }, { 5 }, {
    { id = "GNOMER_CrowdPummeler", name = { "Crowd Pummeler", "Crowd Pummeler" }, mobs = { 6229 }, encounter = { 2771, 2899 } },
    { id = "GNOMER_Electrocutioner6000", name = { "Electrocutioner6000", "Electrocutioner6000" }, mobs = { 6235 }, encounter = { 2770, 2927 } },
    { id = "GNOMER_Grubbis", name = { "Grubbis", "Grubbis" }, mobs = { 7361 }, encounter = { 2768, 2925 } },
    { id = "GNOMER_MekgineerThermaplugg", name = { "Mekgineer Thermaplugg", "Mekgineer Thermaplugg" }, mobs = { 7800 }, encounter = { 2772, 2940 } },
    { id = "GNOMER_ViscousFallout", name = { "Viscous Fallout", "Viscous Fallout" }, mobs = { 7079 }, encounter = { 2769, 2928 } },
}, { map = 90 })

C:AddInstance("STOCK", "party", { "Stormwind Stockade", "Mazmorras de Ventormenta" }, { 5 }, {
    { id = "STOCK_BazilThredd", name = { "Bazil Thredd", "Bazil Thredd" }, mobs = { 1716 }, encounter = { 2760 } },
    { id = "STOCK_BruegalIronknuckle", name = { "Bruegal Ironknuckle", "Bruegal Ironknuckle" }, mobs = { 1720 } },
    { id = "STOCK_DextrenWard", name = { "Dextren Ward", "Dextren Ward" }, mobs = { 1663 }, encounter = { 2759 } },
    { id = "STOCK_Hamhock", name = { "Hamhock", "Hamhock" }, mobs = { 1717 }, encounter = { 2758 } },
    { id = "STOCK_KamDeepfury", name = { "Kam Deepfury", "Kam Deepfury" }, mobs = { 1666 }, encounter = { 2757 } },
    { id = "STOCK_Targorr", name = { "Targorr", "Targorr" }, mobs = { 1696 } },
}, { map = 34 })

C:AddInstance("BFD", "party", { "Blackfathom Deeps", "Cavernas de Brazanegra" }, { 5 }, {
    { id = "BFD_GhamooRa", name = { "Ghamoo-ra", "Ghamoo-Ra" }, mobs = { 4887 }, encounter = { 2761, 2697, 2916 } },
    { id = "BFD_LadySerevess", name = { "Lady Sarevess", "Lady Sarevess" }, mobs = { 4831 }, encounter = { 2762, 2699, 2915 } },
    { id = "BFD_Gelihast", name = { "Geilhast", "Geilhast" }, mobs = { 6243 }, encounter = { 2763, 2914 } },
    { id = "BFD_OldSerrakis", name = { "Old Serra'kis", "Viejo Serra'kis" }, mobs = { 4830 }, encounter = { 2765, 2912 } },
    { id = "BFD_TwilightLordKelris", name = { "Twilight Lord Kelris", "Señor Crepuscular Kelris" }, mobs = { 4832 }, encounter = { 2766, 2825, 2911 } },
    { id = "BFD_Akumai", name = { "Aku'mai", "Aku'mai" }, mobs = { 4829 }, encounter = { 2767, 2891, 2910 } },
}, { map = 48 })

C:AddInstance("SFK", "party", { "Shadowfang Keep", "Castillo de Colmillo Oscuro" }, { 5 }, {
    { id = "SFK_ArchmageArugal", name = { "Archmage Arugal", "Archmage Arugal" }, mobs = { 4275 }, encounter = { 2755 } },
    { id = "SFK_BaronSilverlaine", name = { "Baron Silverlaine", "Baron Silverlaine" }, mobs = { 3887 }, encounter = { 2750 } },
    { id = "SFK_CommanderSpringvale", name = { "Commander Springvale", "Commander Springvale" }, mobs = { 4278 }, encounter = { 2751 } },
    { id = "SFK_DeathswornCaptain", name = { "Deathsworn Captain", "Deathsworn Captain" }, mobs = { 3872 } },
    { id = "SFK_FenrustheDevourer", name = { "Fenrusthe Devourer", "Fenrusthe Devourer" }, mobs = { 4274 }, encounter = { 2753 } },
    { id = "SFK_OdotheBlindwatcher", name = { "Odothe Blindwatcher", "Odothe Blindwatcher" }, mobs = { 4279 }, encounter = { 2752 } },
    { id = "SFK_RazorclawtheButcher", name = { "Razorclawthe Butcher", "Razorclawthe Butcher" }, mobs = { 3886 }, encounter = { 2749 } },
    { id = "SFK_Rethilgore", name = { "Rethilgore", "Rethilgore" }, mobs = { 3914 }, encounter = { 2748 } },
    { id = "SFK_WolfMasterNandos", name = { "Wolf Master Nandos", "Wolf Master Nandos" }, mobs = { 3927 }, encounter = { 2754 } },
}, { map = 33 })

C:AddInstance("WC", "party", { "Wailing Caverns", "Cuevas de los Lamentos" }, { 5 }, {
    { id = "WC_LadyAnacondra", name = { "Lady Anacondra", "Lady Anacondra" }, mobs = { 3671 }, encounter = { 585 } },
    { id = "WC_LordCobrahn", name = { "Lord Cobrahn", "Lord Cobrahn" }, mobs = { 3669 }, encounter = { 586 } },
    { id = "WC_Kresh", name = { "Kresh", "Kresh" }, mobs = { 3653 }, encounter = { 587 } },
    { id = "WC_LordPythas", name = { "Lord Pythas", "Lord Pythas" }, mobs = { 3670 }, encounter = { 588 } },
    { id = "WC_Skum", name = { "Skum", "Skum" }, mobs = { 3674 }, encounter = { 589 } },
    { id = "WC_LordSerpentis", name = { "Lord Serpentis", "Lord Serpentis" }, mobs = { 3673 }, encounter = { 590 } },
    { id = "WC_VerantheEverliving", name = { "Verdan the Everliving", "Verdan el Eterno" }, mobs = { 5775 }, encounter = { 591 } },
    { id = "WC_MutanustheDevourer", name = { "Mutanus the Devourer", "Mutanus el Devorador" }, mobs = { 3654 }, encounter = { 592 } },
    { id = "WC_DeviateFaerieDragon", name = { "Deviate Faerie Dragon", "Deviate Faerie Dragon" }, mobs = { 5912 } },
}, { map = 43 })

C:AddInstance("DM", "party", { "Deadmines", "Minas de la Muerte" }, { 5 }, {
    { id = "DM_CaptainGreenskin", name = { "Captain Greenskin", "Captain Greenskin" }, mobs = { 647 }, encounter = { 2971, 2744 } },
    { id = "DM_Cookie", name = { "Cookie", "Cookie" }, mobs = { 645 }, encounter = { 2986, 2746 } },
    { id = "DM_EdwinVanCleef", name = { "Edwin Van Cleef", "Edwin Van Cleef" }, mobs = { 639 }, encounter = { 2972, 2747 } },
    { id = "DM_Gilnid", name = { "Gilnid", "Gilnid" }, mobs = { 1763 }, encounter = { 2969, 2743 } },
    { id = "DM_MinerJohnson", name = { "Miner Johnson", "Miner Johnson" }, mobs = { 3586 } },
    { id = "DM_MrSmite", name = { "Mr Smite", "Mr Smite" }, mobs = { 646 }, encounter = { 2970, 2745 } },
    { id = "DM_RhahkZor", name = { "Rhahk Zor", "Rhahk Zor" }, mobs = { 644 }, encounter = { 2967, 2741 } },
    { id = "DM_SneedsShredder", name = { "Sneeds Shredder", "Sneeds Shredder" }, mobs = { 642, 643 }, encounter = { 2968 } },
}, { map = 36 })

C:AddInstance("RFC", "party", { "Ragefire Chasm", "Sima Ígnea" }, { 5 }, {
    { id = "RFC_Bazzalan", name = { "Bazzalan", "Bazzalan" }, mobs = { 11519 }, encounter = { 2735 } },
    { id = "RFC_Jergosh", name = { "Jergosh", "Jergosh" }, mobs = { 11518 } },
    { id = "RFC_Oggleflint", name = { "Oggleflint", "Oggleflint" }, mobs = { 11517 }, encounter = { 2732 } },
    { id = "RFC_Taragaman", name = { "Taragaman", "Taragaman" }, mobs = { 11520 } },
}, { map = 389 })

-- imagen de cada instancia: su pantalla de carga
for k, v in pairs({ NAXX40 = "Naxxramas", AQ40 = "AhnQiraj40man", BWL = "BlackWingLair", MC = "MoltenCore", ONY40 = "Raid", ZG20 = "ZulGurub", AQ20 = "AhnQiraj20man", STRAT = "Strathome", SCHOLO = "Scholomance", DIRE = "DireMaul", BRS = "BlackrockSpire", BRD = "BlackrockDepths", ST = "SunkenTemple", MARA = "Maraudon", ZF = "ZulFarrak", ULDA = "Uldaman", RFD = "RazorfenDowns", SM = "Monastery", RFK = "RazorfenKraul", GNOMER = "Gnomeregan", STOCK = "StormwindStockade", BFD = "BlackFathomDeeps", SFK = "ShadowFangKeep", WC = "WailingCaverns", DM = "Deadmines", RFC = "RagefireChasm" }) do C.BOSS_ART[k] = C.BOSS_ART[k] or v end
C.BOSS_HOME = C.BOSS_HOME or { page = "inst:NAXX40", art = C.BOSS_ART.NAXX40, icon = "INV_Trinket_Naxxramas06" }
