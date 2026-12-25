-- Centinela 6: AQ20_Rajaxx (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Rajaxx.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Rajaxx", "AQ20", function()
local mod = C:NewMod("AQ20_Rajaxx")
mod:SetInstance("AQ20", "ruinas")
mod:SetYells({
    enUS = { Wave12 = "They come now. Try not to get yourself killed, young blood.", Wave12Alt = "Remember, Rajaxx, when I said I'd kill you last?", Wave3 = "The time of our retribution is at hand! Let darkness reign in the hearts of our enemies!", Wave4 = "No longer will we wait behind barred doors and walls of stone! No longer will our vengeance be denied! The dragons themselves will tremble before our wrath!", Wave5 = "Fear is for the enemy! Fear and death!", Wave6 = "Staghelm will whimper and beg for his life, just as his whelp of a son did! One thousand years of injustice will end this day!", Wave7 = "Fandral! Your time has come! Go and hide in the Emerald Dream and pray we never find you!", Wave8 = "Impudent fool! I will kill you myself!" },
    esES = { Wave12 = "Ahí vienen. Intenta que no te maten,", Wave12Alt = "Rajaxx, ¿recuerdas que te dije que serías el último en morir?", Wave3 = "¡Se acerca la hora de imponer nuestro castigo!	¡Que la oscuridad reine en los corazones de nuestros enemigos!", Wave4 = "¡No nos quedaremos esperando por más tiempo tras puertas con barrotes ni muros de piedra! ¡Ya no nos negarán nuestra venganza! ¡Hasta los propios dragones temblarán antes nuestra ira!", Wave5 = "¡El miedo es para el enemigo! ¡El miedo y la muerte!", Wave6 = "¡Corzocelada lloriqueará y suplicará por su vida, al igual que hizo el mocoso de su cría! ¡Hoy se pondrá fin a mil años de injusticia!", Wave7 = "¡Fandral! ¡Tu hora ha llegado! ¡Ve y escóndete en el Sueño Esmeralda y reza para que nunca te encontremos!", Wave8 = "¡Idiota insolente! ¡Te mataré yo mismo!" },
})

local warn1 = mod:NewAnnounce("target", 25471)
local warn2 = mod:NewAnnounce("spell", 26550)
local warn3 = mod:NewAnnounce("spell", 25599)
local spec4 = mod:NewSpecial("you", 25471)
local say5 = mod:NewSay(25471)
local timer6 = mod:NewTimer("target", 10, 25471)
local timer7 = mod:NewTimer("active", 15, 26550)

mod:On("SPELL_AURA_APPLIED", { 25471 }, function(self, args)
    timer6:Start(nil, args and args.destName)
    if args:IsPlayer() then spec4:Show() end
    if args:IsPlayer() then say5:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_CAST_SUCCESS", { 26550 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 25599 }, function(self, args)
    warn3:Show()
end)
end)
