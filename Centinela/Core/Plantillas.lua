--[[
    Centinela Suite 6 - Perfiles de la casa (6.9)
    «Perfil Básico» es el de serie; los demás son variaciones pensadas para una forma de jugar. Cada uno se crea como un
    perfil aparte, con su nombre: probar otro no toca el que tenías.
      C.Plantillas.LISTA     { id, nombre, icono, lema, desc, puntos = {...}, diseno, si = {módulos}, no = {módulos}, ajustes = { [clave] = valor }, addons = { [carpeta] = bool } }
      C.Plantillas:Sugerida()   la que mejor va con tu clase y tus talentos
    Claves: las de Core/Modulos.lua
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local C = Centinela
local T = C.Tr
local PL = { LISTA = {}, POR_ID = {} }
C.Plantillas = PL
local function Perfil(t) PL.LISTA[#PL.LISTA + 1] = t; PL.POR_ID[t.id] = t end
local function m(k) return "ui:modules." .. k .. ".enabled" end
local function banda(g, d10, d25, d40)      -- { ancho, alto } de los marcos por tamaño de grupo
    local r = {}
    for k, v in pairs({ grupo = g, b10 = d10, b25 = d25, b40 = d40 }) do r["banda:tamanos." .. k .. ".ancho"], r["banda:tamanos." .. k .. ".alto"] = v[1], v[2] end
    return r
end
local function une(...) local r = {}; for i = 1, select("#", ...) do for k, v in pairs((select(i, ...))) do r[k] = v end end return r end
local COLOR_CLASE = {}
for _, u in ipairs({ "player", "target", "focus", "party", "tot", "fot" }) do COLOR_CLASE["ui:unitframe." .. u .. ".classcolor"] = true end
local function oscuro(r, g, b) return { ["ui:modules.darkmode.use_custom_color"] = true, ["ui:modules.darkmode.custom_color"] = { r = r, g = g, b = b } } end

Perfil{ id = "basico", nombre = C.DEFAULT_PROFILE, icono = "INV_Misc_Head_Dragon_Bronze", diseno = "dragonflight",
    lema = T("El de toda la vida, bien puesto", "The classic, done right"),
    desc = T("El equilibrio de la casa: todo lo útil encendido y nada que estorbe. Lo comparten todos tus personajes.", "The house balance: everything useful on, nothing in the way. Shared by all your characters."),
    puntos = { T("Interfaz completa", "Full interface"), T("Avisos y voces de jefe", "Boss alerts and voices"), T("Gestor de reutilizaciones", "Cooldown manager") } }

Perfil{ id = "muro", nombre = T("Muro de Escudos", "Shield Wall"), icono = "Ability_Warrior_ShieldWall", diseno = "retail", rol = "tank",
    lema = T("Para quien va delante", "For whoever goes first"),
    desc = T("Placas que se leen al revés: verde es que lo tienes tú. Alerta de vida alta, golpes de arma y avisos filtrados para tanque.", "Nameplates read from your side: green means you hold it. High health alert, weapon swings and warnings filtered for tanks."),
    puntos = { T("Placas en modo tanque", "Tank mode nameplates"), T("Vida y poder al centro", "Health and power in the middle"), T("Alerta al 40 % de vida", "Alert at 40% health"), T("Avisos especiales grandes", "Large special warnings") },
    si = { m"personalresource", "pz:swing.enabled", m"unitframe_layers", m"auracooldowns" },
    ajustes = une(COLOR_CLASE, banda({ 78, 38 }, { 70, 34 }, { 62, 30 }, { 54, 26 }), { ["bm:role.mine"] = "tank", ["bm:warn.specialSize"] = 38, ["ui:modules.nameplates.tankMode"] = true, ["ui:modules.hp_low_alert.threshold"] = 40 }) }

Perfil{ id = "alba", nombre = T("Luz del Alba", "Light of Dawn"), icono = "Spell_Holy_PrayerOfHealing02", diseno = "retail", rol = "healer",
    lema = T("Que no se muera nadie", "Nobody dies today"),
    desc = T("La banda manda: marcos grandes, sanación que llega, escudos y perjuicios al centro. Lo demás se aparta.", "The raid comes first: large frames, incoming heals, shields and debuffs in the middle. Everything else steps aside."),
    puntos = { T("Marcos de banda grandes", "Large raid frames"), T("Curas y escudos a la vista", "Heals and shields in sight"), T("Fuera de alcance, más apagado", "Out of range fades more"), T("Avisos de sanador", "Healer warnings") },
    si = { m"unitframe_layers", "banda:aspecto.sanacion", "banda:aspecto.absorcion", "banda:debuffsBanda.activo" },
    no = { "bm:panel.enabled" },
    ajustes = une(banda({ 104, 52 }, { 96, 48 }, { 84, 42 }, { 68, 34 }), { ["bm:role.mine"] = "healer", ["banda:aspecto.fuente"] = 11, ["banda:aspecto.alfaRango"] = 0.3, ["banda:aspecto.cuadro"] = 8, ["banda:aspecto.poder"] = "todos" }) }

Perfil{ id = "filo", nombre = T("Filo Carmesí", "Crimson Edge"), icono = "Ability_Warrior_BloodFrenzy", diseno = "dragonflight", rol = "melee",
    lema = T("Pegado al jefe, sin perder un golpe", "Glued to the boss, no swing wasted"),
    desc = T("Para cuerpo a cuerpo: golpes de arma, puntos de combo, recurso junto al personaje y un tono rojo oscuro en todo.", "For melee: weapon swings, combo points, your resource by the character and a dark red tone throughout."),
    puntos = { T("Golpes de arma", "Weapon swings"), T("Barra de recursos con el gestor", "Resource bar with the manager"), T("Placas con color de amenaza", "Threat coloured nameplates"), T("Tono carmesí", "Crimson tone") },
    si = { "pz:swing.enabled", "pz:resource.enabled", "pz:cdm.enabled", m"darkmode", m"auracooldowns" },
    ajustes = une(oscuro(0.42, 0.12, 0.10), { ["bm:role.mine"] = "dps", ["ui:modules.nameplates.dpsMode"] = true }) }

Perfil{ id = "tormenta", nombre = T("Tormenta Arcana", "Arcane Storm"), icono = "Spell_Arcane_Blast", diseno = "dragonflight", rol = "ranged",
    lema = T("Lanzar, moverse, lanzar", "Cast, move, cast"),
    desc = T("Para lanzadores y tiradores: tu lanzamiento y el del enemigo bien visibles, tiempo global, foco y un tono violeta.", "For casters and shooters: your cast and the enemy's in plain sight, global cooldown, focus and a violet tone."),
    puntos = { T("Tiempo global a la vista", "Global cooldown in sight"), T("Tiempos en objetivo y foco", "Timers on target and focus"), T("Gestor de reutilizaciones", "Cooldown manager"), T("Tono violeta", "Violet tone") },
    si = { "ui:castbar.gcd.enabled", m"auracooldowns", "pz:cdm.enabled", "ui:castbar.focus.enabled", m"darkmode" },
    ajustes = une(oscuro(0.28, 0.18, 0.42), { ["bm:role.mine"] = "dps", ["ui:modules.nameplates.dpsMode"] = true }) }

Perfil{ id = "corona", nombre = T("Corona de Hielo", "Icecrown"), icono = "Achievement_Boss_LichKing", diseno = "retail",
    lema = T("Noche de progreso", "Progress night"),
    desc = T("Todo gira alrededor del jefe: cápsulas de tiempo, avisos enormes, cuenta atrás, fallos y un azul helado de fondo.", "Everything revolves around the boss: timer capsules, huge warnings, countdown, fails and an icy blue backdrop."),
    puntos = { T("Temporizadores en cápsula", "Capsule timers"), T("Avisos un 25 % más grandes", "Warnings 25% larger"), T("Todos los paneles de jefe", "Every boss panel"), T("Tono helado", "Icy tone") },
    si = { "bm:warn.enabled", "bm:warn.specials", "bm:warn.countdown", "bm:voz.enabled", "bm:headmarks.enabled", "bm:panel.enabled", "bm:central.enabled", "bm:adds.enabled", "bm:ventana.enabled", "bm:fails.enabled", "pz:contador.enabled", m"darkmode" },
    ajustes = une(oscuro(0.16, 0.26, 0.38), { ["bm:bars.style"] = "bun", ["bm:warn.size"] = 25, ["bm:warn.specialSize"] = 42, ["bm:warn.countSize"] = 80, ["bm:headmarks.size"] = 50 }) }

Perfil{ id = "arena", nombre = T("Arena de Sangre", "Blood Arena"), icono = "Achievement_PVP_A_16", diseno = "dragonflight",
    lema = T("Contra personas, no contra jefes", "Against people, not bosses"),
    desc = T("Colores de clase en todos los marcos, foco y su lanzamiento, tiempos sobre el enemigo y la parte de jefes en silencio.", "Class colours on every frame, focus and its cast bar, timers on the enemy, and the boss side kept quiet."),
    puntos = { T("Color de clase en los marcos", "Class coloured frames"), T("Foco completo", "Full focus frame"), T("Lanzar al pulsar la tecla", "Cast on key down"), T("Sin ventanas de banda", "No raid windows") },
    si = { m"auracooldowns", m"keypress", "ui:unitframe.focus.enabled", "ui:castbar.focus.enabled", "ui:castbar.gcd.enabled" },
    no = { "bm:ventana.enabled", "bm:fails.enabled", "bm:headmarks.enabled", "bm:panel.enabled", m"questtracker" },
    ajustes = une(COLOR_CLASE, { ["ui:modules.hp_low_alert.threshold"] = 45, ["ui:modules.auracooldowns.timers_enabled"] = true, ["ui:modules.auracooldowns.target.enabled"] = true, ["ui:modules.auracooldowns.focus.enabled"] = true }) }

Perfil{ id = "senda", nombre = T("El Explorador", "The Explorer"), icono = "INV_Misc_Map_01", diseno = "retail",
    lema = T("Subir de nivel y ver mundo", "Levelling and sightseeing"),
    desc = T("Misiones, mapa y profesiones en primer plano. Bolsa única, venta de chatarra y comparación de equipo sin pulsar nada.", "Quests, map and professions up front. One bag, junk selling and gear comparison without pressing anything."),
    puntos = { T("Bolsa única con buscador", "One bag with search"), T("Comparar equipo siempre", "Always compare gear"), T("Mapa y misiones completos", "Full map and quests"), T("Vende la chatarra sola", "Sells junk by itself") },
    si = { m"bagster", m"equipmentcompare", m"itemownership", m"questtracker", m"worldmap", m"professions", m"levelupenhance", "ui:cenQuestLog", "pz:qol.enabled" },
    no = { "bm:fails.enabled", "bm:panel.enabled", "pz:contador.enabled" },
    ajustes = { ["pz:qol.sellJunk"] = true, ["pz:qol.repair"] = true, ["pz:qol.quickLoot"] = true } }

Perfil{ id = "guardia", nombre = T("Vieja Guardia", "Old Guard"), icono = "INV_Misc_Head_Dragon_Black", diseno = "classic",
    lema = T("Como en 2008, pero mejor", "Like 2008, only better"),
    desc = T("Grifos clásicos, bordes cuadrados y las ventanas de siempre. Se quedan las ayudas que no se ven.", "Classic gryphons, square borders and the windows you remember. The helpers you do not see stay."),
    puntos = { T("Diseño clásico de Blizzard", "Blizzard classic design"), T("Ventanas originales", "Original windows"), T("Chat de siempre", "The usual chat"), T("Avisos de jefe discretos", "Discreet boss alerts") },
    no = { m"characterpanel", m"spellbook", m"talents", m"professions", m"collections", m"worldmap", m"mail", m"merchant", m"questdialog", m"loot_skin", m"taxiframe", m"bags_skin", m"MinimapDecorations", m"levelupenhance",
        "ui:cenAchievements", "ui:cenSocial", "ui:cenQuestLog", "ui:cenSkins", "pz:chat.enabled", "pz:cdm.enabled" },
    ajustes = { ["bm:warn.size"] = 18, ["bm:warn.specialSize"] = 28 } }

Perfil{ id = "cuervo", nombre = T("Ojo del Cuervo", "Raven's Eye"), icono = "INV_Misc_MonsterTail_04", diseno = "retail",
    lema = T("Ver el juego, no la interfaz", "See the game, not the interface"),
    desc = T("Minimalista: las barras laterales aparecen al pasar el ratón, el chat se desvanece y todo va en negro.", "Minimalist: side bars show on hover, the chat fades out and everything goes black."),
    puntos = { T("Barras que se esconden", "Bars that hide"), T("Chat que se desvanece", "Fading chat"), T("Sin adornos", "No ornaments"), T("Negro total", "Full black") },
    si = { m"darkmode", "pz:chat.enabled", "pz:buttonbag.enabled" },
    no = { "ui:actionbars.left_enabled", m"MinimapDecorations", m"levelupenhance", m"auraborders", "bm:panel.enabled", "pz:contador.enabled" },
    ajustes = une(oscuro(0.08, 0.08, 0.09), { ["ui:actionbars.right_show_on_hover"] = true, ["ui:actionbars.bottom_right_show_on_hover"] = true, ["pz:chat.fadeTime"] = 12, ["pz:chat.bgAlpha"] = 0.25 }) }

Perfil{ id = "vuelo", nombre = T("Vuelo Ligero", "Light Flight"), icono = "Ability_Druid_FlightForm", diseno = "dragonflight",
    lema = T("Para equipos justos y bandas de 25", "For modest PCs and 25-man raids"),
    desc = T("Quita lo que anima o repinta sin parar y deja lo que hace falta para jugar. Ideal si vas justo de fotogramas.", "Removes what animates or repaints constantly and keeps what you need to play. Ideal when frames are scarce."),
    puntos = { T("Sin animaciones de adorno", "No decorative animations"), T("Círculos sin brillo", "Circles without glow"), T("Menos ventanas cargadas", "Fewer windows loaded"), T("Lo esencial intacto", "Essentials untouched") },
    no = { m"MinimapDecorations", m"levelupenhance", m"collections", m"itemownership", m"unitframe_layers", m"darkmode", m"versioncheck", "pz:contador.enabled", "ui:cenSkins", "ui:cenAchievements", "ui:cenSocial", "bm:panel.enabled", "banda:aspecto.absorcion" },
    ajustes = { ["bm:headmarks.glow"] = false, ["bm:headmarks.swirl"] = false, ["bm:headmarks.pulse"] = false, ["bm:warn.bounce"] = false, ["bm:warn.flash"] = false, ["bm:bars.spark"] = false, ["banda:aspecto.espiral"] = false, ["pz:chat.gradient"] = false } }

Perfil{ id = "vigia", nombre = T("Vigía de Bandas", "Raid Watcher"), icono = "INV_Misc_Spyglass_03",
    lema = T("Con ElvUI, EllesmereUI o la del juego", "With ElvUI, EllesmereUI or the default UI"),
    desc = T("Solo lo que hace falta en una banda: Boss Mods y los marcos. La interfaz de Centinela queda apagada para usar la tuya.", "Only what a raid needs: Boss Mods and the frames. The Centinela interface stays off so you can use your own."),
    puntos = { T("Boss Mods completo", "Full Boss Mods"), T("Marcos de banda", "Raid frames"), T("Tu interfaz de siempre", "Your usual interface") },
    addons = { Centinela_BossMods = true, Centinela_Banda = true, Centinela_UI = false } }

--- Rama con más talentos (1, 2 o 3)
local function Rama()
    local mejor, n = 1, -1
    for i = 1, 3 do
        local ok, _, _, p = pcall(GetTalentTabInfo, i)
        p = ok and tonumber(p) or 0
        if p > n then mejor, n = i, p end
    end
    return mejor
end
local ROL = {
    WARRIOR = { "filo", "filo", "muro" }, PALADIN = { "alba", "muro", "filo" }, DEATHKNIGHT = { "muro", "filo", "filo" }, DRUID = { "tormenta", "filo", "alba" },
    PRIEST = { "alba", "alba", "tormenta" }, SHAMAN = { "tormenta", "filo", "alba" }, ROGUE = { "filo", "filo", "filo" },
    HUNTER = { "tormenta", "tormenta", "tormenta" }, MAGE = { "tormenta", "tormenta", "tormenta" }, WARLOCK = { "tormenta", "tormenta", "tormenta" },
}
function PL:Sugerida()
    if IsAddOnLoaded("ElvUI") or IsAddOnLoaded("EllesmereUI") then return "vigia" end
    if (UnitLevel("player") or 80) < 70 then return "senda" end
    local _, clase = UnitClass("player")
    return ROL[clase] and ROL[clase][Rama()] or "basico"
end
