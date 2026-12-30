-- Copyright (c) 2026 NeticSoul. Licensed under the MIT License; see LICENSE.

-- ============================================================================
-- Centinela_UI - Minimap Decorations
-- ============================================================================
-- Los marcos (Textures/Minimap/Bordes), sus preajustes y el giro son de Centinela.
-- Creado por Don Arequipa - Líder de la Comunidad Wargames.

local addon = select(2, ...)
if not addon then return end

local _G = _G
local CreateFrame = CreateFrame
local Minimap = Minimap
local GetPlayerFacing = GetPlayerFacing
local pairs, ipairs, type, tonumber = pairs, ipairs, type, tonumber
local mathmax, sin, cos, rad = math.max, math.sin, math.cos, math.rad

local MinimapDecorationsModule = {
    initialized = false,
    applied = false,
    originalStates = {},
    registeredEvents = {},
    hooks = {},
    stateDrivers = {},
    frames = {},
    textures = {},
    texturePool = {},
    rotatingTextures = {},
    currentPreset = nil,
    currentOpacity = nil,
}
addon.MinimapDecorations = MinimapDecorationsModule

if addon.RegisterModule then
    addon:RegisterModule("MinimapDecorations", MinimapDecorationsModule,
        addon.L["Minimap Decorations"],
        addon.L["Native animated minimap decoration effects for Centinela UI."])
end

-- Cada marco sustituye al borde normal. En la textura, el hueco ocupa HUECO de su medio ancho.
local CARPETA = "Interface\\AddOns\\Centinela_UI\\Textures\\Minimap\\Bordes\\"
local HUECO = 0.70
local AJUSTE = 0.92      -- el marco pisa un poco el mapa para que no quede rendija

local ES = (GetLocale() or ""):sub(1, 2) == "es"
-- archivo, nombre en español, en inglés y grados por segundo (solo giran los redondos)
local MARCOS = {
    { "norte",     "Runas del norte",     "Northern Runes",  3 },
    { "oro",       "Oro y rubíes",        "Gold and Rubies" },
    { "taberna",   "Roble y hierro",      "Oak and Iron" },
    { "dragon",    "Escamas de lava",     "Lava Scales" },
    { "astral",    "Astrolabio arcano",   "Arcane Astrolabe", -4 },
    { "engranaje", "Engranaje de latón",  "Brass Gear",      10 },
    { "luna",      "Plata de luna",       "Moon Silver" },
    { "hueso",     "Hueso y cuero",       "Bone and Leather" },
}

local PRESETS, PRESET_LABELS, PRESET_ORDER, SQUARE_PRESET_ORDER = {}, {}, {}, {}
for i, marco in ipairs(MARCOS) do
    local redondo, cuadrado = "cen_redondo_0" .. i, "cen_cuadrado_0" .. i
    PRESETS[redondo] = { textura = CARPETA .. marco[1], giro = marco[4] }
    PRESETS[cuadrado] = { textura = CARPETA .. "c_" .. marco[1], cuadrado = true }
    PRESET_LABELS[redondo] = ES and marco[2] or marco[3]
    PRESET_LABELS[cuadrado] = PRESET_LABELS[redondo]
    PRESET_ORDER[i], SQUARE_PRESET_ORDER[i] = redondo, cuadrado
end

local function GetMinimapConfig()
    return addon.db and addon.db.profile and addon.db.profile.minimap
end

local function GetModuleConfig()
    return addon:GetModuleConfig("MinimapDecorations")
end

local function IsModuleEnabled()
    local config = GetModuleConfig()
    if config and config.enabled == false then
        return false
    end
    return true
end

local function IsMinimapSystemEnabled()
    local cfg = addon.db and addon.db.profile and addon.db.profile.modules and addon.db.profile.modules.minimap
    if not cfg or cfg.enabled == nil then
        return true
    end
    return cfg.enabled == true
end

local function IsHybridModeActive()
    local moduleConfig = addon.db and addon.db.profile and addon.db.profile.modules and addon.db.profile.modules.minimap
    local mode = moduleConfig and moduleConfig.sexymap_mode
    return mode == "hybrid" or mode == "sexymap"
end

local function IsSquareStyle()
    local config = GetMinimapConfig()
    return config and (config.style == "dragonui_square" or config.style == "forever_square")
end

local function IsEffectEnabled()
    local config = GetMinimapConfig()
    return IsModuleEnabled()
        and IsMinimapSystemEnabled()
        and not IsHybridModeActive()
        and config
        and config.animated_border_enabled == true
end

local function ClampOpacity(value)
    value = tonumber(value) or 1
    if value < 0 then return 0 end
    if value > 1 then return 1 end
    return value
end

local function ClampDecorationScale(value)
    value = tonumber(value) or 1
    if value < 0.5 then return 0.5 end
    if value > 2 then return 2 end
    return value
end

local function GetPresetKey()
    return IsSquareStyle() and "animated_border_square_preset" or "animated_border_preset"
end

local function GetPresetName()
    local config = GetMinimapConfig()
    local key = GetPresetKey()
    local name = config and config[key] or nil
    local square = IsSquareStyle()
    local defaultPreset = (square and SQUARE_PRESET_ORDER or PRESET_ORDER)[1]

    if not name or not PRESETS[name] or (PRESETS[name].cuadrado == true) ~= (square == true) then
        if config then
            config[key] = defaultPreset
        end
        return defaultPreset
    end
    return name
end

local function ShouldHideCentinela_UIBorder()
    if not IsEffectEnabled() then return false end
    local config = GetMinimapConfig()
    return config and true
end

local function IsAnimationEnabled()
    local config = GetMinimapConfig()
    if not config or config.animated_border_animations == nil then
        return true
    end
    return config.animated_border_animations == true
end

local function GetDecorationScale()
    local config = GetMinimapConfig()
    if not config then return 1 end

    if config.animated_border_scale_auto ~= false then
        config.animated_border_scale = 1
        return 1
    end

    return ClampDecorationScale(config.animated_border_scale)
end

local function GetBaseSize()
    if not Minimap then return 200 end
    return mathmax(Minimap:GetWidth() or 140, Minimap:GetHeight() or 140) * AJUSTE / HUECO
end

-- Gira el dibujo alrededor de su centro: cada esquina del cuadro toma el punto de la textura que le toca.
local function Girar(textura, grados)
    local a = rad(grados)
    local c, s = cos(a) / 2, sin(a) / 2
    textura:SetTexCoord(
        0.5 - c + s, 0.5 - s - c,      -- arriba izquierda
        0.5 - c - s, 0.5 - s + c,      -- abajo izquierda
        0.5 + c + s, 0.5 + s - c,      -- arriba derecha
        0.5 + c - s, 0.5 + s + c)      -- abajo derecha
end

local function ClearTextures()
    for i = #MinimapDecorationsModule.textures, 1, -1 do
        local texture = MinimapDecorationsModule.textures[i]
        texture:Hide()
        texture:SetTexture(nil)
        texture.angulo = nil
        MinimapDecorationsModule.texturePool[#MinimapDecorationsModule.texturePool + 1] = texture
        MinimapDecorationsModule.textures[i] = nil
    end

    for texture in pairs(MinimapDecorationsModule.rotatingTextures) do
        MinimapDecorationsModule.rotatingTextures[texture] = nil
    end
end

local function EnsureCentinela_UICirclePriority()
    local circle = Minimap and Minimap.Circle
    if circle and circle.SetDrawLayer then
        -- Keep the Centinela_UI circular border visually above decoration layers.
        circle:SetDrawLayer("OVERLAY", 7)
    end
end

local function EnsureMinimapTopPriority()
    local borderTop = _G.MinimapBorderTop
    local zoneButton = _G.MinimapZoneTextButton
    local clockButton = _G.TimeManagerClockButton
    local calendarFrame = _G.GameTimeFrame
    local baseLevel = (Minimap and Minimap.GetFrameLevel and Minimap:GetFrameLevel()) or 0
    local topLevel = baseLevel + 20

    if borderTop then
        -- Keep the zone/clock top strip above decoration textures.
        if borderTop.SetDrawLayer then
            borderTop:SetDrawLayer("OVERLAY", 7)
        end
        if borderTop.SetFrameStrata then
            borderTop:SetFrameStrata("MEDIUM")
        end
        if borderTop.SetFrameLevel then
            borderTop:SetFrameLevel(topLevel)
        end
    end

    if zoneButton then
        if zoneButton.SetFrameStrata then
            zoneButton:SetFrameStrata("MEDIUM")
        end
        if zoneButton.SetFrameLevel then
            zoneButton:SetFrameLevel(topLevel + 1)
        end
    end

    if clockButton then
        if clockButton.SetFrameStrata then
            clockButton:SetFrameStrata("MEDIUM")
        end
        if clockButton.SetFrameLevel then
            clockButton:SetFrameLevel(topLevel + 1)
        end
    end

    if calendarFrame then
        if calendarFrame.SetFrameStrata then
            calendarFrame:SetFrameStrata("MEDIUM")
        end
        if calendarFrame.SetFrameLevel then
            calendarFrame:SetFrameLevel(topLevel + 1)
        end
    end
end

local function RefreshMinimapMaskState()
    local minimapModule = addon.MinimapModule
    if minimapModule and minimapModule.applied and minimapModule.UpdateRotation then
        minimapModule.UpdateRotation()
        if minimapModule.SyncThinSquareBorder then
            minimapModule.SyncThinSquareBorder()
        end
    end
end

local function UpdateCentinela_UIBorderVisibility()
    local minimapModule = addon.MinimapModule
    local borderFrame = minimapModule and minimapModule.borderFrame
    local borderTexture = borderFrame and borderFrame.border

    local circle = Minimap and Minimap.Circle
    local toggleButton = _G.MinimapToggleButton

    if not borderTexture and not circle and not toggleButton then
        MinimapDecorationsModule.originalStates.minimapBorderTextureHiddenByDecorations = nil
        MinimapDecorationsModule.originalStates.minimapBorderTextureAlpha = nil
        MinimapDecorationsModule.originalStates.minimapBorderTextureShown = nil
        MinimapDecorationsModule.originalStates.minimapCircleHiddenByDecorations = nil
        MinimapDecorationsModule.originalStates.minimapCircleAlpha = nil
        MinimapDecorationsModule.originalStates.minimapCircleShown = nil
        MinimapDecorationsModule.originalStates.minimapToggleButtonHiddenByDecorations = nil
        MinimapDecorationsModule.originalStates.minimapToggleButtonAlpha = nil
        MinimapDecorationsModule.originalStates.minimapToggleButtonShown = nil
        MinimapDecorationsModule.originalStates.minimapToggleButtonEnabled = nil
        return
    end

    if ShouldHideCentinela_UIBorder() then
        if not MinimapDecorationsModule.originalStates.minimapBorderTextureHiddenByDecorations then
            MinimapDecorationsModule.originalStates.minimapBorderTextureAlpha = borderTexture and borderTexture:GetAlpha() or nil
            MinimapDecorationsModule.originalStates.minimapBorderTextureShown = borderTexture and borderTexture:IsShown() or nil

            MinimapDecorationsModule.originalStates.minimapCircleAlpha = circle and circle:GetAlpha() or nil
            MinimapDecorationsModule.originalStates.minimapCircleShown = circle and circle:IsShown() or nil

            MinimapDecorationsModule.originalStates.minimapToggleButtonAlpha = toggleButton and toggleButton:GetAlpha() or nil
            MinimapDecorationsModule.originalStates.minimapToggleButtonShown = toggleButton and toggleButton:IsShown() or nil
            MinimapDecorationsModule.originalStates.minimapToggleButtonEnabled = toggleButton and toggleButton:IsEnabled() or nil
        end
        if borderTexture then
            borderTexture:SetAlpha(0)
            borderTexture:Hide()
        end
        if circle then
            circle:SetAlpha(0)
            circle:Hide()
            MinimapDecorationsModule.originalStates.minimapCircleHiddenByDecorations = true
        end
        if toggleButton then
            toggleButton:SetAlpha(0)
            toggleButton:Hide()
            if toggleButton.Disable then
                toggleButton:Disable()
            end
            MinimapDecorationsModule.originalStates.minimapToggleButtonHiddenByDecorations = true
        end
        MinimapDecorationsModule.originalStates.minimapBorderTextureHiddenByDecorations = true
        return
    end

    if MinimapDecorationsModule.originalStates.minimapBorderTextureHiddenByDecorations then
        if borderTexture then
            local alpha = MinimapDecorationsModule.originalStates.minimapBorderTextureAlpha
            if alpha == nil then
                alpha = 0
            end
            borderTexture:SetAlpha(alpha)
            if MinimapDecorationsModule.originalStates.minimapBorderTextureShown then
                borderTexture:Show()
            else
                borderTexture:Hide()
            end
        end

        if circle then
            local circleAlpha = MinimapDecorationsModule.originalStates.minimapCircleAlpha
            if circleAlpha == nil or circleAlpha == 0 then
                circleAlpha = 1
            end
            circle:SetAlpha(circleAlpha)
            if MinimapDecorationsModule.originalStates.minimapCircleShown ~= false then
                circle:Show()
            else
                circle:Hide()
            end
            EnsureCentinela_UICirclePriority()
        end

        if toggleButton then
            local toggleAlpha = MinimapDecorationsModule.originalStates.minimapToggleButtonAlpha
            if toggleAlpha == nil then
                toggleAlpha = 1
            end
            toggleButton:SetAlpha(toggleAlpha)
            if MinimapDecorationsModule.originalStates.minimapToggleButtonShown ~= false then
                toggleButton:Show()
            else
                toggleButton:Hide()
            end
            if MinimapDecorationsModule.originalStates.minimapToggleButtonEnabled == false then
                if toggleButton.Disable then
                    toggleButton:Disable()
                end
            elseif toggleButton.Enable then
                toggleButton:Enable()
            end
        end
    end

    MinimapDecorationsModule.originalStates.minimapBorderTextureHiddenByDecorations = nil
    MinimapDecorationsModule.originalStates.minimapBorderTextureAlpha = nil
    MinimapDecorationsModule.originalStates.minimapBorderTextureShown = nil
    MinimapDecorationsModule.originalStates.minimapCircleHiddenByDecorations = nil
    MinimapDecorationsModule.originalStates.minimapCircleAlpha = nil
    MinimapDecorationsModule.originalStates.minimapCircleShown = nil
    MinimapDecorationsModule.originalStates.minimapToggleButtonHiddenByDecorations = nil
    MinimapDecorationsModule.originalStates.minimapToggleButtonAlpha = nil
    MinimapDecorationsModule.originalStates.minimapToggleButtonShown = nil
    MinimapDecorationsModule.originalStates.minimapToggleButtonEnabled = nil

    if circle and circle:GetAlpha() == 0 then
        circle:SetAlpha(1)
        circle:Show()
        EnsureCentinela_UICirclePriority()
    end
end

local function AcquireTexture(parent)
    local texture = MinimapDecorationsModule.texturePool[#MinimapDecorationsModule.texturePool]
    if texture then
        MinimapDecorationsModule.texturePool[#MinimapDecorationsModule.texturePool] = nil
        if texture.SetParent then
            texture:SetParent(parent)
        end
    else
        texture = parent:CreateTexture(nil, "ARTWORK")
    end
    MinimapDecorationsModule.textures[#MinimapDecorationsModule.textures + 1] = texture
    return texture
end

local function ApplyPreset(preset, opacity, scale)
    local lado = GetBaseSize() * scale
    local texture = AcquireTexture(Minimap)
    texture:SetTexture(preset.textura)
    texture:SetBlendMode("BLEND")
    texture:SetVertexColor(1, 1, 1, opacity)
    texture:SetDrawLayer("OVERLAY")
    texture:SetSize(lado, lado)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", Minimap, "CENTER", 0, 0)
    texture:SetTexCoord(0, 1, 0, 1)
    texture.angulo = 0
    texture:Show()

    if preset.giro and IsAnimationEnabled() then
        MinimapDecorationsModule.rotatingTextures[texture] = preset.giro
        return true
    end
    return false
end

local updateInterval = 1 / 30
local elapsedSinceUpdate = 0
local function UpdateRotations(_, elapsed)
    elapsedSinceUpdate = elapsedSinceUpdate + elapsed
    if elapsedSinceUpdate < updateInterval then
        return
    end

    local delta = elapsedSinceUpdate
    elapsedSinceUpdate = 0

    for texture, speed in pairs(MinimapDecorationsModule.rotatingTextures) do
        texture.angulo = ((texture.angulo or 0) + speed * delta) % 360
        Girar(texture, texture.angulo)
    end
end

local function StopAnimation()
    if MinimapDecorationsModule.frames.animationFrame then
        MinimapDecorationsModule.frames.animationFrame:SetScript("OnUpdate", nil)
    end
    elapsedSinceUpdate = 0
end

local function StartAnimation()
    if not MinimapDecorationsModule.frames.animationFrame then
        MinimapDecorationsModule.frames.animationFrame = CreateFrame("Frame")
    end
    MinimapDecorationsModule.frames.animationFrame:SetScript("OnUpdate", UpdateRotations)
end

function MinimapDecorationsModule:GetPresetList()
    local values = {}
    for _, name in ipairs(IsSquareStyle() and SQUARE_PRESET_ORDER or PRESET_ORDER) do
        values[name] = PRESET_LABELS[name] or name
    end
    return values
end

function MinimapDecorationsModule:HidesCentinela_UIBorder()
    return ShouldHideCentinela_UIBorder()
end

function MinimapDecorationsModule:Restore()
    StopAnimation()
    ClearTextures()
    if self.frames.effectFrame then
        self.frames.effectFrame:Hide()
    end

    local minimapModule = addon.MinimapModule
    local minimapSystemActive = IsMinimapSystemEnabled()
        and minimapModule
        and minimapModule.applied
    if minimapSystemActive then
        EnsureMinimapTopPriority()
    end

    -- Skip circle/border restore when Minimap System is off (avoids Centinela_UI chrome over other addons).
    if self.originalStates.minimapBorderTextureHiddenByDecorations and minimapSystemActive then
        local borderTexture = minimapModule.borderFrame and minimapModule.borderFrame.border
        local circle = Minimap and Minimap.Circle
        local toggleButton = _G.MinimapToggleButton
        if borderTexture then
            local alpha = self.originalStates.minimapBorderTextureAlpha
            if alpha == nil then
                alpha = 0
            end
            borderTexture:SetAlpha(alpha)
            if self.originalStates.minimapBorderTextureShown then
                borderTexture:Show()
            else
                borderTexture:Hide()
            end
        end
        if circle then
            local circleAlpha = self.originalStates.minimapCircleAlpha
            if circleAlpha == nil or circleAlpha == 0 then
                circleAlpha = 1
            end
            circle:SetAlpha(circleAlpha)
            if self.originalStates.minimapCircleShown ~= false then
                circle:Show()
            else
                circle:Hide()
            end
            EnsureCentinela_UICirclePriority()
        end
        if toggleButton then
            local toggleAlpha = self.originalStates.minimapToggleButtonAlpha
            if toggleAlpha == nil then
                toggleAlpha = 1
            end
            toggleButton:SetAlpha(toggleAlpha)
            if self.originalStates.minimapToggleButtonShown ~= false then
                toggleButton:Show()
            else
                toggleButton:Hide()
            end
            if self.originalStates.minimapToggleButtonEnabled == false then
                if toggleButton.Disable then
                    toggleButton:Disable()
                end
            elseif toggleButton.Enable then
                toggleButton:Enable()
            end
        end
    end

    self.originalStates.minimapBorderTextureHiddenByDecorations = nil
    self.originalStates.minimapBorderTextureAlpha = nil
    self.originalStates.minimapBorderTextureShown = nil
    self.originalStates.minimapCircleHiddenByDecorations = nil
    self.originalStates.minimapCircleAlpha = nil
    self.originalStates.minimapCircleShown = nil
    self.originalStates.minimapToggleButtonHiddenByDecorations = nil
    self.originalStates.minimapToggleButtonAlpha = nil
    self.originalStates.minimapToggleButtonShown = nil
    self.originalStates.minimapToggleButtonEnabled = nil
    self.applied = false
    self.currentPreset = nil
    self.currentOpacity = nil

    RefreshMinimapMaskState()
end

function MinimapDecorationsModule:Apply()
    if not Minimap or not IsEffectEnabled() then
        self:Restore()
        return
    end

    ClearTextures()

    local presetName = GetPresetName()
    local preset = PRESETS[presetName] or PRESETS[PRESET_ORDER[1]]
    local config = GetMinimapConfig()
    local opacity = ClampOpacity(config and config.animated_border_opacity or 1)
    local scaleMultiplier = GetDecorationScale()

    config.animated_border_hide_dragonui_border = true      -- lo leen el minimapa y su línea fina
    local hasRotations = ApplyPreset(preset, opacity, scaleMultiplier)

    if hasRotations then
        StartAnimation()
    else
        StopAnimation()
    end

    EnsureCentinela_UICirclePriority()
    EnsureMinimapTopPriority()
    UpdateCentinela_UIBorderVisibility()
    RefreshMinimapMaskState()

    self.currentPreset = presetName
    self.currentOpacity = opacity
    self.applied = true
end

function MinimapDecorationsModule:Refresh()
    if IsEffectEnabled() then
        self:Apply()
    else
        -- Hide Centinela_UI Border only applies while decorations are on; clear stale flag on disable.
        local minimapConfig = GetMinimapConfig()
        if minimapConfig and minimapConfig.animated_border_enabled ~= true
            and minimapConfig.animated_border_hide_dragonui_border then
            minimapConfig.animated_border_hide_dragonui_border = false
        end
        self:Restore()
        if IsModuleEnabled()
            and IsMinimapSystemEnabled()
            and addon.MinimapModule
            and addon.MinimapModule.applied then
            UpdateCentinela_UIBorderVisibility()
            RefreshMinimapMaskState()
        end
    end
end

function MinimapDecorationsModule:Initialize()
    if self.initialized then return end
    self.initialized = true

    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:SetScript("OnEvent", function()
        MinimapDecorationsModule:Refresh()
    end)
    self.frames.eventFrame = eventFrame

    if addon.RegisterCallback then
        addon:RegisterCallback("OnProfileChanged", function() MinimapDecorationsModule:Refresh() end)
        addon:RegisterCallback("OnProfileCopied", function() MinimapDecorationsModule:Refresh() end)
        addon:RegisterCallback("OnProfileReset", function() MinimapDecorationsModule:Refresh() end)
    end
end

MinimapDecorationsModule:Initialize()




