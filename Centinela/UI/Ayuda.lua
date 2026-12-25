--[[
    Centinela Suite 6 - Ayuda (6.9)
    Temas cortos con un botón que lleva a hacerlo. Los usan el instalador y la página «Ayuda» del centro de control.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local C = Centinela
local K = C.Kit
local COL = K.COLORS
local T = C.Tr
local H = {}
C.Ayuda = H

local function Orden(txt) return function() if SlashCmdList.CENTINELA then SlashCmdList.CENTINELA(txt) end end end
H.Orden = Orden
local function cui(sub) return function() if SlashCmdList.CENTINELAUICMD then SlashCmdList.CENTINELAUICMD(sub) end end end

--- icono, título, texto, botón, acción, addon que hace falta
H.TEMAS = {
    { "INV_Misc_Gear_01", T("El primer minuto", "The first minute"), T("Escribe |cffffd100/cen|r o pulsa el icono del minimapa: ahí está todo, con buscador. Clic derecho en el icono abre el modo edición.", "Type |cffffd100/cen|r or click the minimap icon: everything is there, with search. Right-click the icon for edit mode."), T("Abrir el centro", "Open the center"), function() C:Open("suite", "inicio") end },
    { "Ability_Rogue_Sprint", T("Mover los marcos", "Moving frames"), T("Con |cffffd100/cen editar|r todo se puede arrastrar. No funciona en combate. Si algo se pierde, «Restablecer todo» lo devuelve a su sitio.", "With |cffffd100/cen edit|r you can drag everything. Not in combat. If something gets lost, Reset all brings it back."), T("Modo edición", "Edit mode"), function() C.EditMode:Toggle(true) end },
    { "INV_Misc_Key_03", T("Poner teclas", "Binding keys"), T("En el modo de teclas pasas el ratón por un botón y pulsas la tecla. Escape la quita.", "In keybind mode, hover a button and press the key. Escape clears it."), T("Modo de teclas", "Keybind mode"), function() if _G.Centinela_UI and _G.Centinela_UI.ForeverSlash then _G.Centinela_UI.ForeverSlash("kb") end end, "Centinela_UI" },
    { "Achievement_Boss_LichKing", T("Probar los avisos de jefe", "Testing boss alerts"), T("|cffffd100/cen prueba|r enseña temporizadores, avisos y voz como en un combate. |cffffd100/cen parar|r lo corta.", "|cffffd100/cen test|r shows timers, warnings and voice as in a fight. |cffffd100/cen stop|r ends it."), T("Probar", "Test"), Orden("prueba"), "Centinela_BossMods" },
    { "Spell_Holy_PrayerOfHealing02", T("Ver los marcos de banda sin banda", "Seeing raid frames without a raid"), T("|cffffd100/cen banda prueba 25|r llena los marcos con gente de mentira para colocarlos a gusto. Repite la orden para quitarla.", "|cffffd100/cen raid test 25|r fills the frames with fake people so you can place them. Repeat it to remove them."), T("Banda de prueba", "Test raid"), Orden("banda prueba 25"), "Centinela_Banda" },
    { "INV_Misc_Note_05", T("Perfiles", "Profiles"), T("Cada perfil guarda toda la suite. Puedes tener uno por personaje, copiarlos y pasarlos a un amigo como texto.", "Each profile stores the whole suite. You can have one per character, copy them and send them to a friend as text."), T("Mis perfiles", "My profiles"), function() C:Open("suite", "perfiles") end },
    { "INV_Misc_GroupLooking", T("Si tienes otro addon que hace lo mismo", "If another addon does the same"), T("El que se dedica a una sola cosa manda. Con Wargames Cooldown Manager, por ejemplo, el gestor de Centinela se queda en pausa. En Convivencia puedes cambiarlo.", "The one that does a single job wins. With Wargames Cooldown Manager, for example, Centinela's manager is paused. You can change it under Coexistence."), T("Convivencia", "Coexistence"), function() C:Open("ui", "convivencia") end, "Centinela_UI" },
    { "INV_Misc_PocketWatch_01", T("Volver a como estaba", "Going back"), T("Antes de instalar se guarda una copia de tu perfil y de los addons activos. |cffffd100/cen deshacer|r la recupera.", "Before installing, your profile and active addons are saved. |cffffd100/cen undo|r restores them."), T("Deshacer", "Undo"), function() C.Installer:PedirDeshacer() end },
    { "INV_Misc_Bomb_05", T("Si algo falla", "If something breaks"), T("|cffffd100/cen errores|r enseña lo que ha pasado, listo para copiar y mandarlo a la Comunidad Wargames.", "|cffffd100/cen errors|r shows what happened, ready to copy and send to the Wargames Community."), T("Ver errores", "View errors"), function() C.Errors:Toggle() end },
}

--- Pinta los temas en dos columnas. antes: función que se llama al pulsar (el instalador se cierra). Devuelve el alto.
function H:Pintar(parent, ancho, antes, sinBotones)
    local w, alto = math.floor((ancho - 10) / 2), 96
    for i, t in ipairs(self.TEMAS) do
        local f = CreateFrame("Frame", nil, parent)
        f:SetWidth(w); f:SetHeight(alto - 8)
        f:SetPoint("TOPLEFT", ((i - 1) % 2) * (w + 10), -math.floor((i - 1) / 2) * alto)
        K:Backdrop(f, { 0.08, 0.07, 0.06, 0.88 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.3 })
        local ic = f:CreateTexture(nil, "ARTWORK"); ic:SetTexture(C.IconPath(t[1])); ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        ic:SetWidth(28); ic:SetHeight(28); ic:SetPoint("TOPLEFT", 8, -8)
        local n = K:Text(f, 12, COL.gold); n:SetPoint("TOPLEFT", 44, -8); n:SetPoint("RIGHT", -8, 0); n:SetHeight(13); n:SetText(t[2])
        local d = K:Text(f, 10, COL.text); d:SetPoint("TOPLEFT", 44, -23); d:SetWidth(w - 52); d:SetHeight(sinBotones and 60 or 38); d:SetJustifyV("TOP"); d:SetText(t[3])
        if not sinBotones then
            local b = K:Button(f, t[4], 130, 20, "dark"); b:SetPoint("BOTTOMRIGHT", -6, 5)
            if t[6] and not IsAddOnLoaded(t[6]) then b:Disable() end
            b:SetScript("OnClick", function() if antes then antes() end; t[5]() end)
        end
    end
    return math.ceil(#self.TEMAS / 2) * alto
end
