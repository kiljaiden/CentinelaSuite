-- Centinela 6: OS_Sartharion (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ChamberOfAspects/Obsidian/Sartharion.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OS_Sartharion", "OS", function()
local mod = C:NewMod("OS_Sartharion")
mod:SetInstance("OS", "sagrario")
mod:SetYells({
    enUS = { Wall = "The lava surrounding", NameVesperon = "Vesperon", NameTenebron = "Tenebron", NameShadron = "Shadron", YellSarthPull = "It is my charge to watch over these eggs. I will see you burn before any harm comes to them!" },
    esES = { Wall = "¡La lava se arremolina alrededor de", YellSarthPull = "Mi tarea es cuidar de estos huevos. ¡Arderéis antes de hacerles el más mínimo daño!" },
})
mod:SetPullYell("YellSarthPull")
mod:SetLocale({
    enUS = { WarningFireWall = "Fire Wall", WarningVesperonPortal = "Vesperon's portal", WarningTenebronPortal = "Tenebron's portal", WarningShadronPortal = "Shadron's portal" },
    esES = { WarningFireWall = "¡Muro de Fuego!", WarningVesperonPortal = "¡Portal de Vesperon!", WarningTenebronPortal = "¡Portal de Tenebron!", WarningShadronPortal = "¡Portal de Shadron!" },
})

local warn1 = mod:NewAnnounce("spell", 59127)
local warn2 = mod:NewAnnounce("soon", 58956, { default = C.RoleFilter("tank", "healer") })
local spec3 = mod:NewSpecial("custom", nil, { key = "custom_WarningFireWall", text = function(m) return m.L.WarningFireWall end })
local spec4 = mod:NewSpecial("custom", nil, { key = "custom_WarningVesperonPortal", text = function(m) return m.L.WarningVesperonPortal end, default = false })
local spec5 = mod:NewSpecial("custom", nil, { key = "custom_WarningTenebronPortal", text = function(m) return m.L.WarningTenebronPortal end, default = false })
local spec6 = mod:NewSpecial("custom", nil, { key = "custom_WarningShadronPortal", text = function(m) return m.L.WarningShadronPortal end, default = false })
local timer7 = mod:NewTimer("cast", 5, 59128)
local timer8 = mod:NewTimer("cd", 10, 58956, { default = C.RoleFilter("tank", "healer") })
local timer9 = mod:NewTimer("next", 30, 43113)

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(30 - delay)
    warn2:Schedule(5 - delay)
    timer8:Start(10 - delay)
end

mod:On("SPELL_CAST_START", { 56908, 58956 }, function(self, args)
    warn2:Schedule(5)
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 57579, 59127 }, function(self, args)
    warn1:Show()
    timer7:Start()
end)

mod:OnEmote("Wall", function(self)
    local args = nil
    timer9:Start()
    spec3:Show()
end)

mod:OnEmote("NameVesperon", function(self)
    local args = nil
    spec4:Show()
end)

mod:OnEmote("NameTenebron", function(self)
    local args = nil
    spec5:Show()
end)

mod:OnEmote("NameShadron", function(self)
    local args = nil
    spec6:Show()
end)
end)
