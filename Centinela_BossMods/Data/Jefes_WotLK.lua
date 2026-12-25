--[[
    Centinela - Bandas, mazmorras y escenas previas de Wrath of the Lich King. Formato de cada jefe: Data\Instances.lua.
    En los clientes de otra expansion el empaquetador (tools/build.js) pone en su lugar el archivo que toca.
]]
-- luacheck: ignore 631
local C = Centinela
C.BOSS_PACK = "WotLK"

-------------------------------------------------------------------------------
-- BANDAS
-------------------------------------------------------------------------------
C:AddInstance("ICC", "raid", { "Icecrown Citadel", "Ciudadela de la Corona de Hielo" }, { 10, 25 }, {
    { id = "ICC_Marrowgar",    name = { "Lord Marrowgar", "Lord Tuétano" },                 mobs = { 36612 } },
    { id = "ICC_Deathwhisper", name = { "Lady Deathwhisper", "Lady Susurramuerte" },        mobs = { 36855 } },
    { id = "ICC_Gunship",      name = { "Gunship Battle", "Batalla de naves" },             mobs = { 36939, 36948 }, kill = "event" },
    { id = "ICC_Saurfang",     name = { "Deathbringer Saurfang", "Libramorte Colmillosauro" }, mobs = { 37813 } },
    { id = "ICC_Festergut",    name = { "Festergut", "Panzachancro" },                       mobs = { 36626 } },
    { id = "ICC_Rotface",      name = { "Rotface", "Carapútrea" },                           mobs = { 36627 } },
    { id = "ICC_Putricide",    name = { "Professor Putricide", "Profesor Putricidio" },      mobs = { 36678 } },
    { id = "ICC_BloodPrinces", name = { "Blood Prince Council", "Consejo de Príncipes de Sangre" }, mobs = { 37970, 37972, 37973 } },
    { id = "ICC_BloodQueen",   name = { "Blood-Queen Lana'thel", "Reina de Sangre Lana'thel" }, mobs = { 37955 } },
    { id = "ICC_Valithria",    name = { "Valithria Dreamwalker", "Valithria Caminasueños" }, mobs = { 36789 }, kill = "event", friendly = true },
    { id = "ICC_Sindragosa",   name = { "Sindragosa", "Sindragosa" },                        mobs = { 36853 } },
    { id = "ICC_LichKing",     name = { "The Lich King", "El Rey Exánime" },                 mobs = { 36597 } },
    -- (2.3) morralla: no tiene criaturas de deteccion; Modules\ICC\Trash.lua escucha el registro por su cuenta
    { id = "ICC_Trash",        name = { "Trash", "Morralla" },                               mobs = {}, trash = true },
})

C:AddInstance("RS", "raid", { "The Ruby Sanctum", "El Sagrario Rubí" }, { 10, 25 }, {
    { id = "RS_Baltharus",  name = { "Baltharus the Warborn", "Baltharus the Warborn" }, mobs = { 39751 } },
    { id = "RS_Saviana",    name = { "Saviana Ragefire", "Saviana Ragefire" },        mobs = { 39747 } },
    { id = "RS_Zarithrian", name = { "General Zarithrian", "General Zarithrian" },          mobs = { 39746 } },
    { id = "RS_Halion",     name = { "Halion", "Halion" },                                   mobs = { 39863, 40142 }, kill = "any" },
})

C:AddInstance("TOC", "raid", { "Trial of the Crusader", "Prueba del Cruzado" }, { 10, 25 }, {
    { id = "TOC_Beasts",    name = { "Northrend Beasts", "Bestias de Rasganorte" }, mobs = { 34796, 35144, 34799, 34797 }, killMobs = { 34797 } },
    { id = "TOC_Jaraxxus",  name = { "Lord Jaraxxus", "Lord Jaraxxus" },           mobs = { 34780 } },
    { id = "TOC_Champions", name = { "Faction Champions", "Campeones de facción" }, kill = "event", mobs = {
        34461, 34460, 34469, 34467, 34468, 34465, 34471, 34466, 34473, 34472, 34463, 34470, 34474, 34475,
        34458, 34451, 34459, 34448, 34449, 34445, 34456, 34447, 34441, 34454, 34455, 34444, 34450, 34453 } },
    { id = "TOC_Twins",     name = { "Twin Val'kyr", "Gemelas Val'kyr" },          mobs = { 34497, 34496 }, kill = "any" },
    { id = "TOC_Anubarak",  name = { "Anub'arak", "Anub'arak" },                    mobs = { 34564 } },
})

C:AddInstance("ONY", "raid", { "Onyxia's Lair", "Guarida de Onyxia" }, { 10, 25 }, {
    { id = "ONY_Onyxia", name = { "Onyxia", "Onyxia" }, mobs = { 10184 } },
})

C:AddInstance("ULD", "raid", { "Ulduar", "Ulduar" }, { 10, 25 }, {
    { id = "ULD_Leviathan", name = { "Flame Leviathan", "Leviatán de llamas" }, mobs = { 33113 } },
    { id = "ULD_Ignis",     name = { "Ignis the Furnace Master", "Ignis el Maestro de la Caldera" }, mobs = { 33118 } },
    { id = "ULD_Razorscale", name = { "Razorscale", "Tajoescama" },              mobs = { 33186 } },
    { id = "ULD_XT002",     name = { "XT-002 Deconstructor", "Desarmador XT-002" }, mobs = { 33293 } },
    { id = "ULD_Assembly",  name = { "Assembly of Iron", "Asamblea de Hierro" },  mobs = { 32867, 32927, 32857 } },
    { id = "ULD_Kologarn",  name = { "Kologarn", "Kologarn" },                    mobs = { 32930 } },
    { id = "ULD_Auriaya",   name = { "Auriaya", "Auriaya" },                      mobs = { 33515 } },
    { id = "ULD_Hodir",     name = { "Hodir", "Hodir" },                          mobs = { 32845 }, kill = "event" },
    { id = "ULD_Thorim",    name = { "Thorim", "Thorim" },                        mobs = { 32865 }, kill = "event" },
    { id = "ULD_Freya",     name = { "Freya", "Freya" },                          mobs = { 32906 }, kill = "event" },
    { id = "ULD_Mimiron",   name = { "Mimiron", "Mimiron" },                      mobs = { 33350, 33432, 33651, 33670 }, kill = "event" },
    { id = "ULD_Vezax",     name = { "General Vezax", "General Vezax" },          mobs = { 33271 } },
    { id = "ULD_YoggSaron", name = { "Yogg-Saron", "Yogg-Saron" },                mobs = { 33288, 33134 }, killMobs = { 33288 } },
    { id = "ULD_Algalon",   name = { "Algalon the Observer", "Algalon el Observador" }, mobs = { 32871 }, kill = "event" },
})

C:AddInstance("NAXX", "raid", { "Naxxramas", "Naxxramas" }, { 10, 25 }, {
    { id = "NAXX_Anubrekhan", name = { "Anub'Rekhan", "Anub'Rekhan" },               mobs = { 15956 } },
    { id = "NAXX_Faerlina",   name = { "Grand Widow Faerlina", "Gran viuda Faerlina" }, mobs = { 15953 } },
    { id = "NAXX_Maexxna",    name = { "Maexxna", "Maexxna" },                       mobs = { 15952 } },
    { id = "NAXX_Noth",       name = { "Noth the Plaguebringer", "Noth the Plaguebringer" }, mobs = { 15954 } },
    { id = "NAXX_Heigan",     name = { "Heigan the Unclean", "Heigan el Impuro" },  mobs = { 15936 } },
    { id = "NAXX_Loatheb",    name = { "Loatheb", "Loatheb" },                       mobs = { 16011 } },
    { id = "NAXX_Razuvious",  name = { "Instructor Razuvious", "Instructor Razuvious" }, mobs = { 16061 } },
    { id = "NAXX_Gothik",     name = { "Gothik the Harvester", "Gothik el Cosechador" }, mobs = { 16060 } },
    { id = "NAXX_Horsemen",   name = { "The Four Horsemen", "Los Cuatro Jinetes" }, mobs = { 16064, 16065, 30549, 16063 } },
    { id = "NAXX_Patchwerk",  name = { "Patchwerk", "Remendejo" },                   mobs = { 16028 } },
    { id = "NAXX_Grobbulus",  name = { "Grobbulus", "Grobbulus" },                   mobs = { 15931 } },
    { id = "NAXX_Gluth",      name = { "Gluth", "Gluth" },                           mobs = { 15932 } },
    { id = "NAXX_Thaddius",   name = { "Thaddius", "Thaddius" },                     mobs = { 15928, 15929, 15930 }, killMobs = { 15928 } },
    { id = "NAXX_Sapphiron",  name = { "Sapphiron", "Sapphiron" },                   mobs = { 15989 } },
    { id = "NAXX_KelThuzad",  name = { "Kel'Thuzad", "Kel'Thuzad" },                 mobs = { 15990 } },
})

C:AddInstance("OS", "raid", { "The Obsidian Sanctum", "El Sagrario Obsidiana" }, { 10, 25 }, {
    { id = "OS_Sartharion", name = { "Sartharion", "Sartharion" }, mobs = { 28860, 30452, 30451, 30449 }, killMobs = { 28860 } },
})

C:AddInstance("EOE", "raid", { "The Eye of Eternity", "El Ojo de la Eternidad" }, { 10, 25 }, {
    { id = "EOE_Malygos", name = { "Malygos", "Malygos" }, mobs = { 28859 } },
})

C:AddInstance("VOA", "raid", { "Vault of Archavon", "La Cámara de Archavon" }, { 10, 25 }, {
    { id = "VOA_Archavon", name = { "Archavon the Stone Watcher", "Archavon el Vigía de Piedra" }, mobs = { 31125 } },
    { id = "VOA_Emalon",   name = { "Emalon the Storm Watcher", "Emalon el Vigía de la Tormenta" }, mobs = { 33993 } },
    { id = "VOA_Koralon",  name = { "Koralon the Flame Watcher", "Koralon el Vigía de las Llamas" }, mobs = { 35013 } },
    { id = "VOA_Toravon",  name = { "Toravon the Ice Watcher", "Toravon el Vigía de Hielo" }, mobs = { 38433 } },
})

-------------------------------------------------------------------------------
-- MAZMORRAS
-------------------------------------------------------------------------------
C:AddInstance("FOS", "party", { "The Forge of Souls", "La Forja de Almas" }, { 5 }, {
    { id = "FOS_Bronjahm", name = { "Bronjahm", "Bronjahm" },                   mobs = { 36497 } },
    { id = "FOS_Devourer", name = { "Devourer of Souls", "Devoradora de Almas" }, mobs = { 36502 } },
})

C:AddInstance("POS", "party", { "Pit of Saron", "Foso de Saron" }, { 5 }, {
    { id = "POS_Garfrost",  name = { "Forgemaster Garfrost", "Forgemaster Garfrost" }, mobs = { 36494 } },
    { id = "POS_IckKrick",  name = { "Ick & Krick", "Ick y Krick" },             mobs = { 36476, 36477 }, killMobs = { 36476 } },
    { id = "POS_Tyrannus",  name = { "Scourgelord Tyrannus", "Señor de la Plaga Tyrannus" }, mobs = { 36658, 36661 }, killMobs = { 36658 } },
})

C:AddInstance("HOR", "party", { "Halls of Reflection", "Cámaras de Reflexión" }, { 5 }, {
    { id = "HOR_Falric", name = { "Falric", "Falric" }, mobs = { 38112 } },
    { id = "HOR_Marwyn", name = { "Marwyn", "Marwyn" }, mobs = { 38113 } },
})

C:AddInstance("TOC5", "party", { "Trial of the Champion", "Prueba del Campeón" }, { 5 }, {
    { id = "TOC5_Champions", name = { "Grand Champions", "Grandes campeones" }, kill = "event",
      mobs = { 35572, 35569, 35571, 35570, 35617, 34705, 34702, 34701, 34657, 34703 } },
    { id = "TOC5_Eadric",    name = { "Eadric the Pure", "Eadric el Puro" },        mobs = { 35119 }, kill = "event" },
    { id = "TOC5_Paletress", name = { "Argent Confessor Paletress", "Argent Confessor Paletress" }, mobs = { 34928 }, kill = "event" },
    { id = "TOC5_BlackKnight", name = { "The Black Knight", "El Caballero Negro" }, mobs = { 35451 }, kill = "event" },
})

C:AddInstance("UK", "party", { "Utgarde Keep", "Fortaleza de Utgarde" }, { 5 }, {
    { id = "UK_Keleseth", name = { "Prince Keleseth", "Príncipe Keleseth" },          mobs = { 23953 } },
    { id = "UK_Skarvald", name = { "Skarvald & Dalronn", "Skarvald y Dalronn" },     mobs = { 24200, 24201 } },
    { id = "UK_Ingvar",   name = { "Ingvar the Plunderer", "Ingvar el Desvalijador" }, mobs = { 23954 } },
})

C:AddInstance("NEX", "party", { "The Nexus", "El Nexo" }, { 5 }, {
    { id = "NEX_Commander", name = { "Commander Stoutbeard / Kolurg", "Commander Stoutbeard / Kolurg" }, mobs = { 26796, 26798 }, kill = "any" },
    { id = "NEX_Telestra",  name = { "Grand Magus Telestra", "Grand Magus Telestra" }, mobs = { 26731 } },
    { id = "NEX_Anomalus",  name = { "Anomalus", "Anomalus" },                       mobs = { 26763 } },
    { id = "NEX_Ormorok",   name = { "Ormorok the Tree-Shaper", "Ormorok el Modelador de Árboles" }, mobs = { 26794 } },
    { id = "NEX_Keristrasza", name = { "Keristrasza", "Keristrasza" },               mobs = { 26723 } },
})

C:AddInstance("AN", "party", { "Azjol-Nerub", "Azjol-Nerub" }, { 5 }, {
    { id = "AN_Krikthir",  name = { "Krik'thir the Gatewatcher", "Krik'thir el Vigía de la Puerta" }, mobs = { 28684 } },
    { id = "AN_Hadronox",  name = { "Hadronox", "Hadronox" },   mobs = { 28921 } },
    { id = "AN_Anubarak",  name = { "Anub'arak", "Anub'arak" }, mobs = { 29120 } },
})

C:AddInstance("AK", "party", { "Ahn'kahet: The Old Kingdom", "Ahn'kahet: El Antiguo Reino" }, { 5 }, {
    { id = "AK_Nadox",     name = { "Elder Nadox", "Anciano Nadox" },              mobs = { 29309 } },
    { id = "AK_Taldaram",  name = { "Prince Taldaram", "Príncipe Taldaram" },      mobs = { 29308 } },
    { id = "AK_Amanitar",  name = { "Amanitar", "Amanitar" },                      mobs = { 30258 } },
    { id = "AK_Jedoga",    name = { "Jedoga Shadowseeker", "Jedoga Buscasombras" }, mobs = { 29310 } },
    { id = "AK_Volazj",    name = { "Herald Volazj", "Heraldo Volazj" },           mobs = { 29311 } },
})

C:AddInstance("DTK", "party", { "Drak'Tharon Keep", "Fortaleza de Drak'Tharon" }, { 5 }, {
    { id = "DTK_Trollgore", name = { "Trollgore", "Trollgore" },                   mobs = { 26630 } },
    { id = "DTK_Novos",     name = { "Novos the Summoner", "Novos el Invocador" },  mobs = { 26631 } },
    { id = "DTK_Dred",      name = { "King Dred", "Rey Dred" },                     mobs = { 27483 } },
    { id = "DTK_Tharonja",  name = { "The Prophet Tharon'ja", "El profeta Tharon'ja" }, mobs = { 26632 } },
})

C:AddInstance("VH", "party", { "The Violet Hold", "El Bastión Violeta" }, { 5 }, {
    { id = "VH_Erekem",    name = { "Erekem", "Erekem" },       mobs = { 29315 } },
    { id = "VH_Moragg",    name = { "Moragg", "Moragg" },       mobs = { 29316 } },
    { id = "VH_Ichoron",   name = { "Ichoron", "Ichoron" },     mobs = { 29313 } },
    { id = "VH_Xevozz",    name = { "Xevozz", "Xevozz" },       mobs = { 29266 } },
    { id = "VH_Lavanthor", name = { "Lavanthor", "Lavanthor" }, mobs = { 29312 } },
    { id = "VH_Zuramat",   name = { "Zuramat the Obliterator", "Zuramat el Obliterador" }, mobs = { 29314 } },
    { id = "VH_Cyanigosa", name = { "Cyanigosa", "Cyanigosa" }, mobs = { 31134 } },
})

C:AddInstance("GD", "party", { "Gundrak", "Gundrak" }, { 5 }, {
    { id = "GD_Sladran",  name = { "Slad'ran", "Slad'ran" },                 mobs = { 29304 } },
    { id = "GD_Colossus", name = { "Drakkari Colossus", "Coloso Drakkari" }, mobs = { 29307 } },
    { id = "GD_Moorabi",  name = { "Moorabi", "Moorabi" },                   mobs = { 29305 } },
    { id = "GD_Eck",      name = { "Eck the Ferocious", "Eck el Feroz" },    mobs = { 29932 } },
    { id = "GD_Galdarah", name = { "Gal'darah", "Gal'darah" },               mobs = { 29306 } },
})

C:AddInstance("HOS", "party", { "Halls of Stone", "Cámaras de Piedra" }, { 5 }, {
    { id = "HOS_Krystallus", name = { "Krystallus", "Krystallus" },                   mobs = { 27977 } },
    { id = "HOS_Maiden",     name = { "Maiden of Grief", "Doncella de Pena" },        mobs = { 27975 } },
    { id = "HOS_Sjonnir",    name = { "Sjonnir the Ironshaper", "Sjonnir el Formador de Hierro" }, mobs = { 27978 } },
})

C:AddInstance("HOL", "party", { "Halls of Lightning", "Cámaras de Relámpagos" }, { 5 }, {
    { id = "HOL_Bjarngrim", name = { "General Bjarngrim", "General Bjarngrim" }, mobs = { 28586 } },
    { id = "HOL_Volkhan",   name = { "Volkhan", "Volkhan" },                     mobs = { 28587 } },
    { id = "HOL_Ionar",     name = { "Ionar", "Ionar" },                         mobs = { 28546 } },
    { id = "HOL_Loken",     name = { "Loken", "Loken" },                         mobs = { 28923 } },
})

C:AddInstance("OCC", "party", { "The Oculus", "El Oculus" }, { 5 }, {
    { id = "OCC_Drakos", name = { "Drakos the Interrogator", "Drakos el Interrogador" }, mobs = { 27654 } },
    { id = "OCC_Varos",  name = { "Varos Cloudstrider", "Varos Zancanubes" },            mobs = { 27447 } },
    { id = "OCC_Urom",   name = { "Mage-Lord Urom", "Señor mago Urom" },                 mobs = { 27655 } },
    { id = "OCC_Eregos", name = { "Ley-Guardian Eregos", "Ley-Guardian Eregos" },        mobs = { 27656 } },
})

C:AddInstance("COS", "party", { "The Culling of Stratholme", "La Matanza de Stratholme" }, { 5 }, {
    { id = "COS_Meathook",  name = { "Meathook", "Meathook" },         mobs = { 26529 } },
    { id = "COS_Salramm",   name = { "Salramm the Fleshcrafter", "Salramm el Modelador de Carne" }, mobs = { 26530 } },
    { id = "COS_Epoch",     name = { "Chrono-Lord Epoch", "Cronoseñor Epoch" }, mobs = { 26532 } },
    { id = "COS_Corruptor", name = { "Infinite Corruptor", "Corruptor Infinito" }, mobs = { 32273 } },
    { id = "COS_MalGanis",  name = { "Mal'Ganis", "Mal'Ganis" },               mobs = { 26533 }, kill = "event" },
})

C:AddInstance("UP", "party", { "Utgarde Pinnacle", "Pináculo de Utgarde" }, { 5 }, {
    { id = "UP_Svala",  name = { "Svala Sorrowgrave", "Svala Sorrowgrave" },    mobs = { 29281, 26668 }, killMobs = { 29281 } },
    { id = "UP_Gortok", name = { "Gortok Palehoof", "Gortok Pezuñapálida" },   mobs = { 26687 } },
    { id = "UP_Skadi",  name = { "Skadi the Ruthless", "Skadi el Despiadado" }, mobs = { 26693 } },
    { id = "UP_Ymiron", name = { "King Ymiron", "Rey Ymiron" },                mobs = { 26861 } },
})

-- Portada de cada instancia: pantallas de carga del cliente
for k, v in pairs({ ICC = "IcecrownCitadel", RS = "RubySanctum", ULD = "UlduarRaid", TOC = "ArgentRaid", NAXX = "Naxxramas",
               EOE = "Malygos", OS = "ChamberBlack", HOR = "HallsofReflection", POS = "PitofSaron", FOS = "Icecrown5man",
               TOC5 = "ArgentDungeon", UK = "Utgarde", UP = "UtgardePinnecle", GD = "GunDrak", DTK = "DrakTharon" }) do C.BOSS_ART[k] = C.BOSS_ART[k] or v end
C.BOSS_HOME = C.BOSS_HOME or { page = "inst:ICC", art = "IcecrownCitadel", icon = "Achievement_Boss_LichKing" }
C.BOSS_NEW = C.BOSS_HOME.page == "inst:ICC" and "RS" or C.BOSS_NEW

-- Rol antes del combate (Core\Roleplay.lua)
C.ROLEPLAY = {
    -- Ciudadela de la Corona de Hielo
    { key = "gunship_a", boss = "ICC_Gunship", dur = 47.5, yell = { "Fire up the engines!", "¡Arrancad los motores!" } },
    { key = "gunship_h", boss = "ICC_Gunship", dur = 45, yell = { "Rise up, sons and daughters of the Horde!", "¡Alzaos, hijos e hijas de la Horda!" } },
    { key = "saurfang_a", boss = "ICC_Saurfang", dur = 47.1, yell = { "For every Horde soldier that you killed", "Por cada soldado de la Horda que matasteis" } },
    { key = "saurfang_h", boss = "ICC_Saurfang", dur = 98.7, yell = { "Kor'kron, move out!", "¡Kor'kron, vámonos!" } },
    { key = "princes", boss = "ICC_BloodPrinces", dur = 29, yell = { "Foolish mortals. You thought us defeated so easily?",
                                                                    "Estúpidos. ¿Pensasteis que nos derrotaríais tan fácilmente?" } },
    { key = "sindragosa", boss = "ICC_Sindragosa", dur = 15, deaths = { 37533, 37534 } },
    { key = "lichking", boss = "ICC_LichKing", dur = 55, yell = { "So the Light's vaunted justice has finally arrived?",
                                                                 "¿Así que por fin ha llegado la elogiada justicia de la Luz?" } },
    { key = "lichking_end", boss = "ICC_LichKing", dur = 162, spell = 72350, label = "RP_LABEL_END" },
    -- Prueba del Cruzado
    { key = "beasts", boss = "TOC_Beasts", dur = 23, yell = { "Hailing from the deepest, darkest caverns of the Storm Peaks",
                                                             "Desde las cavernas más oscuras y profundas de Las Cumbres Tormentosas" } },
    { key = "beasts_worms", boss = "TOC_Beasts", dur = 13.5, label = "RP_LABEL_NEXT",
      yell = { "Steel yourselves, heroes, for the twin terrors", "Preparaos, héroes, para los temibles gemelos" } },
    { key = "beasts_icehowl", boss = "TOC_Beasts", dur = 10, label = "RP_LABEL_NEXT",
      yell = { "The air itself freezes with the introduction of our next combatant", "El propio aire se congela al presentar a nuestro siguiente combatiente" } },
    { key = "jaraxxus", boss = "TOC_Jaraxxus", dur = 76, yell = { "Grand Warlock Wilfred Fizzlebang will summon forth your next challenge",
                                                                 "El gran brujo Wilfred Chispobang invocará al siguiente contrincante" } },
    { key = "twins", boss = "TOC_Twins", dur = 22, yell = { "Let the games begin!", "¡Que comiencen los juegos!" } },
    { key = "anubarak", boss = "TOC_Anubarak", dur = 52, yell = { "A mighty blow has been dealt to the Lich King!",
                                                                 "¡Se ha asestado un gran golpe al Rey Exánime!" } },
    -- Mazmorras
    { key = "blackknight", boss = "TOC5_BlackKnight", dur = 38.5, yell = { "Well done. You have proven yourself today", "Bien hecho. Hoy has demostrado algo" } },
    { key = "tyrannus", boss = "POS_Tyrannus", dur = 45, yell = { "Alas, brave, brave adventurers, your meddling has reached its end",
                                                                 "¡Ay! Valientes aventureros, vuestra intromisión ha llegado a su fin" } },
    { key = "svala", boss = "UP_Svala", dur = 67, yell = { "My liege! I have done as you asked", "¡Mi señor! He hecho lo que pedisteis" } },
    { key = "cyanigosa", boss = "VH_Cyanigosa", dur = 10.3, yell = { "A valiant defense, but this city must be razed",
                                                                    "Una defensa valiente, pero esta ciudad debe ser arrasada" } },
}
