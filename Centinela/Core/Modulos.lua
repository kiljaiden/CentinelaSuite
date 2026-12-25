--[[
    Centinela Suite 6 - Catálogo de módulos (6.9)
    Todo lo que se puede encender o apagar, repartido en páginas según lo que controla. Lo usa el instalador.
      C.Modulos.PAGINAS            { { id, titulo, icono, desc, mods = { modulo... } } }
      M:Valor(mod, perfil)         ¿encendido en ese perfil? (nil = el activo; false = de serie)
      M:Poner(mod, si)             lo escribe en el perfil activo (se nota al recargar)
      M:Bloqueo(mod)               motivo por el que no se puede tocar y, si lo lleva un especialista, su carpeta
    Clave de un módulo: "base:ruta". Bases: addon, suite, bm (Boss Mods), banda, ui (interfaz), pz (piezas propias)
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local C = Centinela
local P = C.Profiles
local M = { PAGINAS = {}, POR_ID = {} }
C.Modulos = M

local T = C.Tr

local BASES = {
    bm    = { sv = "CentinelaBossModsDB",  addon = "Centinela_BossMods" },
    banda = { sv = "CentinelaBandaDB",     addon = "Centinela_Banda" },
    pz    = { sv = "CentinelaUIPiezasDB",  addon = "Centinela_UI" },
    ui    = { sv = "CentinelaUIDB",        addon = "Centinela_UI" },
}

local actual
local function Pagina(id, titulo, icono, desc)
    actual = { id = id, titulo = titulo, icono = icono, desc = desc, mods = {} }
    M.PAGINAS[#M.PAGINAS + 1] = actual
end
local function Mod(id, nombre, desc, extra)
    local base, ruta = id:match("^(%a+):(.+)$")
    local m = extra or {}
    m.id, m.base, m.ruta, m.nombre, m.desc = id, base, ruta, nombre, desc
    actual.mods[#actual.mods + 1] = m
    M.POR_ID[id] = m
    return m
end
-- módulo de la interfaz: ui:modules.<clave>.enabled
local function UI(clave, nombre, desc, extra)
    extra = extra or {}; extra.modulo = clave
    return Mod("ui:modules." .. clave .. ".enabled", nombre, desc, extra)
end

-------------------------------------------------------------------------------
-- Páginas
-------------------------------------------------------------------------------
Pagina("jefes", T("Jefes", "Bosses"), "Achievement_Boss_LichKing", T("Avisos, voces y temporizadores de los encuentros.", "Encounter alerts, voices and timers."))
Mod("addon:Centinela_BossMods", T("Boss Mods", "Boss Mods"), T("La pieza entera: sin ella no hay nada de esta página.", "The whole piece: nothing on this page works without it."), { pieza = true })
Mod("bm:warn.enabled", T("Avisos en pantalla", "On-screen warnings"), T("El texto que dice qué está haciendo el jefe.", "The text that says what the boss is doing."))
Mod("bm:warn.specials", T("Avisos especiales", "Special warnings"), T("Los grandes, cuando te toca a ti.", "The big ones, when it is about you."))
Mod("bm:warn.countdown", T("Cuenta atrás grande", "Big countdown"), T("Los últimos segundos en el centro.", "The last seconds in the middle."))
Mod("bm:voz.enabled", T("Voces", "Voices"), T("Los avisos hablados en español.", "Spoken alerts."))
Mod("bm:sound", T("Sonidos", "Sounds"), T("Alarmas de aviso, muerte y derrota.", "Alert, kill and wipe sounds."))
Mod("bm:headmarks.enabled", T("Círculos sobre la cabeza", "Circles over heads"), T("Marca a los jugadores con una mecánica encima.", "Marks players affected by a mechanic."))
Mod("bm:panel.enabled", T("Panel del jefe", "Boss panel"), T("Información del encuentro junto a las barras.", "Encounter information next to the bars."))
Mod("bm:central.enabled", T("Barra central", "Central bar"), T("Los recursos del jefe, siempre en el mismo sitio.", "Boss resources, always in the same spot."))
Mod("bm:adds.enabled", T("Esbirros del jefe", "Boss adds"), T("Los enemigos importantes bajo el marco del jefe.", "Important enemies below the boss frame."))
Mod("bm:ventana.enabled", T("Ventana de banda y mazmorra", "Raid and dungeon window"), T("Reloj, jefes por secciones, derrotas y muertes.", "Clock, bosses by section, wipes and deaths."))
Mod("bm:fails.enabled", T("Registro de fallos", "Fail log"), T("Quién se comió cada mecánica.", "Who got hit by each mechanic."))
Mod("bm:sayYells", T("Avisar en /decir", "Announce in /say"), T("Dices en voz alta la mecánica que llevas.", "You say aloud the mechanic you carry."))

Pagina("banda", T("Banda", "Raid"), "Spell_Holy_PrayerOfHealing02", T("Marcos de grupo y banda, y el medidor.", "Party and raid frames, and the meter."))
Mod("addon:Centinela_Banda", T("Marcos de Banda", "Raid Frames"), T("La pieza entera: grupo y banda con clics.", "The whole piece: party and raid with click casting."), { pieza = true })
Mod("banda:activo", T("Mostrar los marcos", "Show the frames"), T("Apagado, la pieza carga pero no dibuja nada.", "When off, the piece loads but draws nothing."))
Mod("banda:ocultarBlizzard", T("Quitar los marcos del juego", "Hide the default frames"), T("Para no ver el grupo dos veces.", "So you do not see the party twice."))
Mod("banda:debuffsBanda.activo", T("Perjuicios importantes", "Important debuffs"), T("Destaca en el centro lo que hay que curar o quitar.", "Highlights what must be healed or removed."))
Mod("banda:aspecto.sanacion", T("Sanación que llega", "Incoming heals"), T("Cuánta curación viene de camino.", "How much healing is on its way."))
Mod("banda:aspecto.absorcion", T("Escudos", "Absorbs"), T("La parte de vida cubierta por un escudo.", "Health covered by a shield."))
Mod("addon:Centinela_DamageMeter", T("Medidor de daño", "Damage meter"), T("Daño, sanación, muertes y más, por combates.", "Damage, healing, deaths and more, by fight."), { pieza = true, especialista = { "WargamesMedidor", "Wargames Medidor" } })

Pagina("barras", T("Barras", "Bars"), "INV_Misc_Book_09", T("Botones de habilidades y menú del juego.", "Ability buttons and game menu."))
Mod("addon:Centinela_UI", T("Interfaz de Centinela", "Centinela interface"), T("La pieza entera: de aquí en adelante todo depende de ella.", "The whole piece: everything from here on needs it."), { pieza = true })
UI("mainbars", T("Barras de acción", "Action bars"), T("La barra principal, experiencia y reputación.", "Main bar, experience and reputation."), { arrastra = "ui:modules.noop.enabled" })
Mod("ui:actionbars.bottom_left_enabled", T("Barra inferior izquierda", "Bottom left bar"), T("Segunda fila de botones.", "Second row of buttons."))
Mod("ui:actionbars.bottom_right_enabled", T("Barra inferior derecha", "Bottom right bar"), T("Tercera fila de botones.", "Third row of buttons."))
Mod("ui:actionbars.right_enabled", T("Barra derecha", "Right bar"), T("La vertical pegada al borde.", "The vertical one at the edge."))
Mod("ui:actionbars.left_enabled", T("Barra derecha 2", "Right bar 2"), T("La segunda vertical.", "The second vertical one."))
UI("extrabar1", T("Barra extra", "Extra bar"), T("Doce botones más, donde quieras.", "Twelve more buttons, wherever you want."))
UI("buttons", T("Estilo de los botones", "Button style"), T("Bordes, teclas y nombres.", "Borders, keys and names."))
UI("stance", T("Posturas y formas", "Stances and forms"), T("Guerrero, druida, paladín, caballero de la Muerte…", "Warrior, druid, paladin, death knight…"))
UI("petbar", T("Barra de mascota", "Pet bar"), T("Las órdenes de tu mascota.", "Your pet's orders."))
UI("multicast", T("Barra de tótems", "Totem bar"), T("Tótems y control mental.", "Totems and possession."))
UI("vehicle", T("Vehículos", "Vehicles"), T("La barra al subir a un vehículo.", "The bar while in a vehicle."))
UI("cooldowns", T("Segundos en los botones", "Seconds on buttons"), T("El tiempo que le falta a cada habilidad.", "Time left on each ability."))
UI("rage_indicator", T("Alcance y recursos", "Range and power"), T("Rojo si estás lejos, azul si falta maná.", "Red when out of range, blue when out of mana."))
UI("keybinding", T("Asignar teclas al pasar", "Hover keybinding"), T("Ratón encima, pulsas la tecla y listo.", "Hover, press the key and done."))
UI("keypress", T("Lanzar al pulsar", "Cast on key down"), T("Reacciona al bajar la tecla, no al soltarla.", "Fires on key down instead of release."))
UI("micromenu", T("Menú y bolsas", "Menu and bags"), T("Los iconos de personaje, talentos, mapa…", "The character, talents, map… icons."))
UI("noop", T("Ocultar lo del juego", "Hide the default bars"), T("Quita las barras de Blizzard. Va con las barras de acción.", "Removes Blizzard's bars. Goes with the action bars."))

Pagina("marcos", T("Marcos", "Frames"), "Achievement_Character_Human_Male", T("Tú, tu objetivo y las barras de lanzamiento.", "You, your target and the cast bars."))
for _, u in ipairs({ { "player", T("Jugador", "Player") }, { "target", T("Objetivo", "Target") }, { "tot", T("Objetivo del objetivo", "Target of target") },
    { "focus", T("Foco", "Focus") }, { "fot", T("Objetivo del foco", "Focus target") }, { "pet", T("Mascota", "Pet") },
    { "party", T("Grupo", "Party") }, { "boss", T("Jefes", "Bosses") } }) do
    Mod("ui:unitframe." .. u[1] .. ".enabled", u[2], T("Marco con el diseño elegido.", "Frame with the chosen design."), { nulo = true, cede = "uf", off = "uf_" .. u[1] })
end
Mod("ui:castbar.enabled", T("Tu barra de lanzamiento", "Your cast bar"), T("Con icono, nombre y tiempo.", "With icon, name and time."), { cede = "cb", off = "cb_player" })
Mod("ui:castbar.target.enabled", T("Lanzamiento del objetivo", "Target cast bar"), T("Para cortar a tiempo.", "To interrupt in time."), { cede = "cb", off = "cb_target" })
Mod("ui:castbar.focus.enabled", T("Lanzamiento del foco", "Focus cast bar"), T("Vigila al segundo enemigo.", "Watch the second enemy."), { cede = "cb", off = "cb_focus" })
Mod("ui:castbar.gcd.enabled", T("Tiempo global", "Global cooldown"), T("Una marca fina sobre tu lanzamiento.", "A thin mark above your cast bar."))
UI("unitframe_layers", T("Curas y escudos en los marcos", "Heals and shields on frames"), T("Sanación que llega, absorciones y vida perdida.", "Incoming heals, absorbs and lost health."))
UI("personalresource", T("Vida y poder al centro", "Health and power in the middle"), T("Una barra pequeña bajo tu personaje.", "A small bar under your character."))
UI("combopoints", T("Puntos de combo", "Combo points"), T("Orbes bajo tu marco.", "Orbs under your frame."), { clases = { ROGUE = true, DRUID = true } })
UI("totemframe", T("Tiempo de los tótems", "Totem timers"), T("Redondos, bajo tu marco.", "Round, under your frame."), { clases = { SHAMAN = true } })
UI("darkmode", T("Modo oscuro", "Dark mode"), T("Oscurece los adornos de toda la interfaz.", "Darkens the art of the whole interface."))

Pagina("combate", T("Combate", "Combat"), "INV_Misc_PocketWatch_01", T("Placas, efectos y reutilizaciones.", "Nameplates, auras and cooldowns."))
Mod("pz:cdm.enabled", T("Gestor de CD", "Cooldown manager"), T("Tus habilidades, procs y abalorios bajo el personaje.", "Your abilities, procs and trinkets under the character."), { pieza_ui = "cdm" })
Mod("pz:resource.enabled", T("Barra de recursos", "Resource bar"), T("Vida, poder y recurso de clase, para el gestor.", "Health, power and class resource, for the manager."), { pieza_ui = "resource" })
UI("nameplates", T("Placas de enemigos", "Nameplates"), T("Vida, lanzamiento y perjuicios sobre cada enemigo.", "Health, casts and debuffs over each enemy."))
UI("buffs", T("Beneficios", "Buffs"), T("Tus efectos arriba, junto al minimapa.", "Your auras at the top, next to the minimap."), { tambien = "ui:buffs.enabled" })
UI("auraborders", T("Bordes de los efectos", "Aura borders"), T("Color según el tipo: magia, veneno…", "Coloured by type: magic, poison…"))
UI("auracooldowns", T("Tiempos en objetivo y foco", "Timers on target and focus"), T("Segundos sobre sus efectos.", "Seconds over their auras."))
Mod("pz:swing.enabled", T("Golpes de arma", "Weapon swings"), T("Cuándo cae el próximo golpe. Versión de Centinela.", "When the next swing lands. Centinela's version."), { pieza_ui = "swing", contra = "ui:modules.swingtimer.enabled" })
UI("swingtimer", T("Golpes de arma (Forever)", "Weapon swings (Forever)"), T("La otra versión: solo puede ir una.", "The other version: only one can be on."), { contra = "pz:swing.enabled" })
Mod("pz:contador.enabled", T("Contador de objetivo", "Target counter"), T("Cuántos compañeros apuntan a lo mismo que tú.", "How many allies target the same as you."), { pieza_ui = "contador" })
UI("hp_low_alert", T("Alerta de vida baja", "Low health alert"), T("Los bordes de la pantalla se ponen rojos.", "Screen edges turn red."))

Pagina("ventanas", T("Ventanas", "Windows"), "INV_Misc_Note_05", T("Las ventanas del juego, rediseñadas.", "The game windows, redesigned."))
UI("characterpanel", T("Personaje", "Character"), T("Equipo, estadísticas y títulos.", "Gear, stats and titles."))
UI("spellbook", T("Libro de hechizos", "Spellbook"), T("Con categorías y buscador.", "With categories and search."))
UI("talents", T("Talentos y glifos", "Talents and glyphs"), T("Las tres ramas a la vez.", "All three trees at once."))
UI("professions", T("Profesiones", "Professions"), T("Recetas y resumen.", "Recipes and overview."))
UI("collections", T("Monturas y mascotas", "Mounts and pets"), T("Tu colección en una ventana.", "Your collection in a window."))
Mod("ui:cenAchievements", T("Logros", "Achievements"), T("Ventana de logros nueva.", "New achievements window."), { nulo = true })
Mod("ui:cenSocial", T("Social y hermandad", "Social and guild"), T("Amigos, hermandad y banda.", "Friends, guild and raid."), { nulo = true })
Mod("ui:cenInspect", T("Inspección", "Inspect"), T("No se cierra sola y enseña un resumen.", "Stays open and shows a summary."), { nulo = true })
Mod("ui:cenTrade", T("Comercio", "Trade"), T("Con avisos y registro.", "With alerts and log."), { nulo = true })
Mod("ui:cenUnitMenu", T("Menú de jugador", "Player menu"), T("Iconos, marcas y más opciones.", "Icons, marks and more options."), { nulo = true })
UI("mail", T("Buzón", "Mail"), T("Con «Abrir todo».", "With Open All."))
Mod("ui:cenMail", T("Agenda del correo", "Mail address book"), T("Destinatarios recientes y ayudas.", "Recent recipients and helpers."), { nulo = true })
UI("merchant", T("Vendedor", "Merchant"), T("Vender chatarra y recuperar.", "Sell junk and buy back."))
UI("questdialog", T("Diálogo de misiones", "Quest dialog"), T("Aceptar y entregar.", "Accept and turn in."))
UI("loot_skin", T("Botín", "Loot"), T("La ventana al saquear.", "The looting window."))
UI("taxiframe", T("Maestro de vuelo", "Flight master"), T("El mapa de rutas.", "The flight map."))
Mod("ui:cenSkins", T("Pieles del resto", "Skins for the rest"), T("El mismo aspecto en las demás ventanas.", "The same look on the other windows."), { nulo = true })

Pagina("mapa", T("Mapa y misiones", "Map and quests"), "INV_Misc_Map_01", T("Dónde estás y qué te queda por hacer.", "Where you are and what is left to do."))
UI("minimap", T("Minimapa", "Minimap"), T("Con reloj, calendario y rastreo.", "With clock, calendar and tracking."))
UI("MinimapDecorations", T("Adornos del minimapa", "Minimap art"), T("El marco animado.", "The animated border."))
Mod("pz:buttonbag.enabled", T("Bolsa de botones", "Button bag"), T("Junta los botones de los accesorios en uno.", "Gathers addon buttons into one."), { pieza_ui = "buttonbag" })
UI("worldmap", T("Mapa del mundo", "World map"), T("Con vuelos, posadas, mazmorras y coordenadas.", "With flights, inns, dungeons and coordinates."))
UI("questtracker", T("Seguimiento de misiones", "Quest tracker"), T("Los objetivos a la derecha.", "Objectives on the right."))
Mod("ui:cenQuestLog", T("Registro de misiones", "Quest log"), T("La ventana de la L.", "The L window."), { nulo = true })
Mod("ui:cenFinder.enabled", T("Buscador de grupos", "Group finder"), T("Mazmorras, bandas y campos de batalla.", "Dungeons, raids and battlegrounds."), { nulo = true })
Mod("ui:cenQueueTimer", T("Contador de cola", "Queue timer"), T("Cuánto llevas esperando.", "How long you have waited."), { nulo = true })

Pagina("bolsas", T("Bolsas y objetos", "Bags and items"), "INV_Misc_Bag_08", T("Inventario, calidad y nivel de objeto.", "Inventory, quality and item level."))
UI("bags_skin", T("Estilo de las bolsas", "Bag style"), T("Las del juego, rediseñadas.", "The default ones, redesigned."))
UI("bagster", T("Bolsa única", "One bag"), T("Todo en una ventana, con filtros y buscador.", "Everything in one window, with filters and search."))
UI("bagsort", T("Ordenar", "Sort"), T("Botón para ordenar bolsas y banco.", "Button to sort bags and bank."))
UI("itemquality", T("Borde por calidad", "Quality border"), T("Verde, azul, épico…", "Green, blue, epic…"))
UI("itemlevel", T("Nivel de objeto", "Item level"), T("El número sobre cada pieza.", "The number on each piece."))
UI("itemownership", T("Quién lo tiene", "Who has it"), T("Cuántos llevan tus otros personajes.", "How many your other characters have."))
UI("altmoney", T("Oro de tus personajes", "Gold of your characters"), T("Al pasar por el dinero.", "When hovering your money."))
UI("equipmentcompare", T("Comparar siempre", "Always compare"), T("Sin tener que pulsar Mayús.", "Without holding Shift."))

Pagina("ayudas", T("Chat y ayudas", "Chat and helpers"), "INV_Letter_15", T("Chat, información y comodidades.", "Chat, tooltips and conveniences."))
Mod("pz:chat.enabled", T("Chat Glass", "Glass chat"), T("Transparente, se desvanece solo.", "Transparent, fades by itself."), { pieza_ui = "chat", contra = "ui:modules.chatmods.enabled" })
UI("chatmods", T("Chat del juego mejorado", "Improved default chat"), T("Más sencillo: solo puede ir uno de los dos.", "Simpler: only one of the two can be on."), { contra = "pz:chat.enabled" })
UI("tooltip", T("Información al pasar", "Tooltips"), T("Color de clase y más datos.", "Class colour and more data."), { contra = "pz:tooltip.enabled" })
Mod("pz:tooltip.enabled", T("Información de Centinela", "Centinela tooltips"), T("La versión completa: solo puede ir una.", "The full version: only one can be on."), { pieza_ui = "tooltip", contra = "ui:modules.tooltip.enabled" })
Mod("pz:qol.enabled", T("Calidad de vida", "Quality of life"), T("Reparar, vender chatarra y pequeñas ayudas.", "Repair, sell junk and small helpers."), { pieza_ui = "qol" })
UI("levelupenhance", T("Subida de nivel", "Level up"), T("Un aviso como se merece.", "A proper announcement."))
UI("addonmanager", T("Gestor de accesorios", "Addon manager"), T("La lista dentro del juego, en Esc.", "The in-game list, under Esc."))
UI("versioncheck", T("Aviso de versión", "Version notice"), T("Te dice si hay una más nueva.", "Tells you when there is a newer one."))
Mod("suite:minimap.show", T("Botón de Centinela", "Centinela button"), T("El icono junto al minimapa.", "The icon next to the minimap."))
Mod("suite:errors.enabled", T("Registro de errores", "Error log"), T("Guarda los fallos de Centinela para informar.", "Keeps Centinela's errors so you can report them."))

-------------------------------------------------------------------------------
-- Leer y escribir
-------------------------------------------------------------------------------
local function Leer(t, ruta)
    for p in ruta:gmatch("[^%.]+") do if type(t) ~= "table" then return nil end; t = t[p] end
    return t
end
local function Escribir(t, ruta, v)
    local ant, ult
    for p in ruta:gmatch("[^%.]+") do
        if ult then if type(t[ult]) ~= "table" then t[ult] = {} end; t = t[ult] end
        ult = p
    end
    t[ult] = v
    return ant
end
local function CUI() local U = _G.Centinela_UI; return type(U) == "table" and U.CUI, U end
--- Tabla viva del perfil activo de una base
local function Vivo(base)
    if base == "suite" then return C.db and C.db.global end
    if base == "ui" then local _, U = CUI(); return U and U.db and U.db.profile end
    local b = BASES[base]; local db = b and C:GetDB(b.sv)
    return db and db.profile
end
function M:Encendido(addon) local s = C:AddonState(addon); return s == "loaded" or s == "enabled" end

function M:Valor(m, perfil)
    if m.base == "addon" then return M:Encendido(m.ruta) end
    if m.base == "suite" then return Leer(Vivo("suite"), m.ruta) and true or false end
    local crudo, serie = P:Raw(BASES[m.base].sv, perfil or nil)
    if not serie then return nil end
    if perfil == false then crudo = {} end
    local off = m.base == "ui" and type(crudo.cenOff) == "table" and crudo.cenOff
    if off and off[m.off or m.modulo or ""] then return true end          -- en pausa por otro addon, no apagado por ti
    local v = Leer(crudo, m.ruta)
    if v == nil then v = Leer(serie, m.ruta) end
    if v == nil then return m.nulo and true or false end
    return v and true or false
end

function M:Poner(m, si)
    si = si and true or false
    if m.base == "addon" then
        if C:AddonState(m.ruta) == "missing" or M:Encendido(m.ruta) == si then return end
        if si then EnableAddOn(m.ruta) else DisableAddOn(m.ruta) end
        return
    end
    local t = Vivo(m.base); if not t then return end
    if m.base == "ui" and type(t.cenOff) == "table" then t.cenOff[m.off or m.modulo or ""] = nil end
    Escribir(t, m.ruta, si)
    if m.tambien then Escribir(t, m.tambien:match(":(.+)$"), si) end
end

--- Ajuste suelto por su clave ("bm:bars.style", valor), para las plantillas de perfil
function M:Ajuste(id, v)
    local base, ruta = id:match("^(%a+):(.+)$")
    local t = Vivo(base); if t then Escribir(t, ruta, C.CopyTable(v)) end
end
function M:Serie(id)
    local base, ruta = id:match("^(%a+):(.+)$"); local b = BASES[base]; if not b then return end
    local _, serie = P:Raw(b.sv); return serie and Leer(serie, ruta)
end

function M:Bloqueo(m)
    local function falta(a)
        local st = C:AddonState(a)
        if st == "missing" then return T("No instalado", "Not installed") end
        if st == "disabled" then return T("Enciende la pieza y recarga", "Enable the piece and reload") end
        if st == "enabled" then return T("Se elige tras recargar", "Available after reloading") end
    end
    if m.base == "addon" then
        if C:AddonState(m.ruta) == "missing" then return T("No instalado", "Not installed") end
        local e = m.especialista
        if e and M:Encendido(e[1]) then return T("Lo lleva ", "Handled by ") .. e[2] end
        return
    end
    if m.base == "suite" then return end
    local f = falta(BASES[m.base].addon); if f then return f end
    local cui = CUI(); local dueno = cui and cui.owner
    if not dueno then return end
    local quien = dueno[m.cede or ""] or dueno["m:" .. (m.modulo or "")] or dueno["p:" .. (m.pieza_ui or "")]
    if quien then return T("Lo lleva ", "Handled by ") .. quien[1], quien[2] end
end

--- Módulos de la interfaz que no estén en ninguna página: que ninguno se quede sin interruptor
function M:Completar()
    local _, U = CUI(); local R = U and U.ModuleRegistry
    if self.completo or not (R and R.loadOrder and U.db) then return end
    self.completo = true
    local fuera = { castbar = true, gcd = true, player = true, boss = true }
    local libres = {}
    for _, k in ipairs(R.loadOrder) do
        local d = U.defaults and U.defaults.profile.modules[k]
        if not fuera[k] and not M.POR_ID["ui:modules." .. k .. ".enabled"] and type(d) == "table" and d.enabled ~= nil then libres[#libres + 1] = k end
    end
    if #libres == 0 then return end
    Pagina("otros", T("Otros", "Other"), "INV_Misc_Gear_01", T("Módulos añadidos después.", "Modules added later."))
    for _, k in ipairs(libres) do local i = R.modules[k] or {}; UI(k, i.displayName or k, i.description or "") end
end
function M:Total() local n = 0; for _, p in ipairs(self.PAGINAS) do n = n + #p.mods end return n end
