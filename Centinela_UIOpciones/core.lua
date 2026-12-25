-- Copyright (c) 2026 NeticSoul. Licensed under the MIT License; see LICENSE.

--[[
================================================================================
Centinela_UI Options - Core
================================================================================
This file provides the options registration system and initialization.
Inspired by the ElvUI_OptionsUI pattern - accesses Centinela_UI addon via global.
================================================================================
]]

-- Access the main Centinela_UI addon (exposed globally in Centinela_UI/core.lua)
local addon = Centinela_UI

-- Initialize localization before any fallback/error path uses it.
-- Load-on-demand, so unlike Centinela_UI/config.lua this always sees the stored override.
local activeLocale = addon and addon.GetActiveLocale and addon.GetActiveLocale()
local L = LibStub("AceLocale-3.0-Centinela_UI"):GetLocale("Centinela_UI", activeLocale)
local LO = LibStub("AceLocale-3.0-Centinela_UI"):GetLocale("Centinela_UIOpciones", activeLocale)

if not addon then
    print("|cFFFF0000[Centinela UI (ajustes)]|r " .. ((LO and LO["Error: Centinela UI addon not found!"]) or "Error: Centinela UI addon not found!"))
    return
end

addon.LO = LO  -- Expose for other option files

-- Dropped reload-only changes: the open tab re-reads the saved values its toggles now show again.
addon.Reload.OnDiscard(function()
    local panel = addon.OptionsPanel
    if panel and panel.frame and panel.frame:IsShown() and panel.currentTab then
        panel:SelectTab(panel.currentTab)
    end
end)

StaticPopupDialogs["CENTINELAUI_DELETE_PROFILE"] = {
    text = LO["Are you sure you want to delete the profile '%s'? This cannot be undone."],
    button1 = LO["Delete"],
    button2 = LO["Not Now"],
    OnAccept = function(self)
        local profileName = self.data
        if profileName and addon.db then
            addon.db:DeleteProfile(profileName, true)
            -- Left set, the next new character would recreate it empty.
            if addon.GetDefaultProfileKey and addon:GetDefaultProfileKey() == profileName then
                addon:SetDefaultProfileKey(nil)
            end
            addon:Print((LO["Deleted profile: "] or "Deleted profile: ") .. profileName)
            if addon.OptionsPanel then
                addon.OptionsPanel:SelectTab("profiles")
            end
        end
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3
}

-- ============================================================================
-- INITIALIZE OPTIONS (called after all option files are loaded)
-- ============================================================================

function addon:InitializeOptions()
    -- Register a minimal BlizzOptions entry that redirects to the custom panel
    addon.Options.args.open_panel = {
        type = "execute",
        name = "|cff1784d1" .. (LO["Open Centinela UI Settings"] or "Open Centinela UI Settings") .. "|r",
        desc = LO["Open the Centinela UI configuration panel."] or "Open the Centinela UI configuration panel.",
        func = function()
            local AceConfigDialog = LibStub("AceConfigDialog-3.0")
            if AceConfigDialog then
                AceConfigDialog:Close("Centinela_UI")
            end
            if addon.OptionsPanel then
                addon.OptionsPanel:Toggle()
            end
        end,
        order = 1,
        width = "full"
    }
    addon.Options.args.info = {
        type = "description",
        name = "\n" .. (LO["Use /cui to open the full settings panel."] or "Use /cui to open the full settings panel."),
        order = 2
    }

    LibStub("AceConfig-3.0"):RegisterOptionsTable("Centinela_UI", addon.Options)
    LibStub("AceConfigDialog-3.0"):AddToBlizOptions("Centinela_UI", "Centinela_UI")

    addon.OptionsLoaded = true
end

-- Initialize when this addon finishes loading
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("ADDON_LOADED")
initFrame:SetScript("OnEvent", function(self, event, loadedAddon)
    if loadedAddon == "Centinela_UIOpciones" then
        addon:InitializeOptions()
        self:UnregisterAllEvents()
    end
end)
