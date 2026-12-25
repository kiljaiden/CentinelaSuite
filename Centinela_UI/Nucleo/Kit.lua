--[[
    Centinela UI - Kit Forever común
      * Cajas Forever (FUI.AttachBoxBorder): el relleno va en el propio marco, DEBAJO de su contenido. En el
        original va en el hijo del borde, que se dibuja encima, y apaga iconos y textos (buscador, social...).
      * FUI.CenInset(padre, alfa): caja hundida sin la columna del marco interior de opciones.
      * FUI.CenSkin(boton, "red" | "dark"): el botón común de la comunidad (rojo Forever de puntas recortadas
        u oscuro de los desplegables de retail); boton:CenStyle(estilo) lo cambia.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local FUI = addon and addon.ForeverUI
if not FUI then return end

-------------------------------------------------------------------------------
-- Cajas con relleno por debajo
-------------------------------------------------------------------------------
if FUI.AttachBoxBorder and not FUI._cenBoxFix then
    FUI._cenBoxFix = true
    local orig = FUI.AttachBoxBorder
    function FUI.AttachBoxBorder(frame, fill)
        local border = orig(frame)
        if fill then
            local t = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
            t:SetTexture("Interface\\Buttons\\WHITE8X8")
            t:SetVertexColor(fill[1], fill[2], fill[3], fill[4] or 1)
            t:SetPoint("TOPLEFT", 1, -1); t:SetPoint("BOTTOMRIGHT", -1, 1)
            t._cenOwn = true
            border.Fill = t
        end
        return border
    end
end

if not FUI.CenInset then
    function FUI.CenInset(parent, alpha)
        local f = CreateFrame("Frame", nil, parent)
        f.fill = f:CreateTexture(nil, "BACKGROUND", nil, -8)
        f.fill:SetTexture("Interface\\Buttons\\WHITE8X8")
        f.fill:SetVertexColor(0.03, 0.028, 0.026, alpha or 0.92)
        f.fill:SetPoint("TOPLEFT", 3, -3); f.fill:SetPoint("BOTTOMRIGHT", -3, 3)
        local NS = _G.Centinela_UI_NineSlice
        local lay = NS and NS.GetLayout and NS.GetLayout("InsetFrameTemplate")
        if lay then pcall(NS.ApplyLayout, f, lay) end
        return f
    end
end

-------------------------------------------------------------------------------
-- Botón común de la comunidad
-------------------------------------------------------------------------------
local AT = addon.ForeverAtlas
if AT and not FUI.CenSkin then
    local function Coords(t, e, f0, f1)
        local l, r = e[4], e[5]
        t:SetTexture(e[1])
        t:SetTexCoord(l + (r - l) * (f0 or 0), l + (r - l) * (f1 or 1), e[6], e[7])
    end
    local function Enabled(b) local v = b:IsEnabled(); return v == 1 or v == true end
    local function Names(b)
        local st = "normal"
        if not Enabled(b) then st = "disabled" elseif b._cenDown then st = "pressed" elseif b._cenOver then st = "hover" end
        if b._cenStyle == "red" then
            local s = st == "pressed" and "-pressed" or st == "disabled" and "-disabled" or ""
            return "128-redbutton-left" .. s, "_128-redbutton-center" .. s, "128-redbutton-right" .. s, 128, st
        end
        local p = "common-dropdown-c-button" .. (st == "hover" and "-hover-1" or st == "pressed" and "-pressed-1"
            or st == "disabled" and "-disabled" or "") .. "-slice-"
        return p .. "left", p .. "middle", p .. "right", 39, st
    end
    local function Paint(b)
        local ln, cn, rn, base, st = Names(b)
        local le, ce, re = AT[ln], AT[cn], AT[rn]
        if not (le and ce and re) then return end
        local h, w = b:GetHeight() or 22, b:GetWidth() or 100
        local lw, rw = le[2] * h / base, re[2] * h / base
        local lf, rf = 1, 1
        -- botón estrecho: se recorta el arte de las puntas en lugar de aplastarlo
        if lw + rw > w - 2 then
            local k = (w - 2) / (lw + rw)
            lf, rf = k, k
            lw, rw = lw * k, rw * k
        end
        b._cenL:SetWidth(math.max(1, lw)); b._cenR:SetWidth(math.max(1, rw))
        Coords(b._cenL, le, 0, lf); Coords(b._cenR, re, 1 - rf, 1); Coords(b._cenC, ce)
        if b._cenStyle == "red" and st == "hover" then b._cenHL:Show() else b._cenHL:Hide() end
        local fs = b._cenText
        if fs then
            if st == "disabled" then fs:SetTextColor(0.5, 0.5, 0.5)
            elseif st == "hover" then fs:SetTextColor(1, 1, 1)
            else fs:SetTextColor(1, 0.82, 0) end
        end
    end
    function FUI.CenSkin(b, style, textObj)
        if not b then return end
        if not b._cenL then
            b._cenL = b:CreateTexture(nil, "BACKGROUND", nil, 3)
            b._cenR = b:CreateTexture(nil, "BACKGROUND", nil, 3)
            b._cenC = b:CreateTexture(nil, "BACKGROUND", nil, 3)
            b._cenL:SetPoint("TOPLEFT"); b._cenL:SetPoint("BOTTOMLEFT")
            b._cenR:SetPoint("TOPRIGHT"); b._cenR:SetPoint("BOTTOMRIGHT")
            b._cenC:SetPoint("TOPLEFT", b._cenL, "TOPRIGHT"); b._cenC:SetPoint("BOTTOMRIGHT", b._cenR, "BOTTOMLEFT")
            b._cenHL = b:CreateTexture(nil, "ARTWORK", nil, 7)
            local hl = AT["128-redbutton-highlight"]
            if hl then b._cenHL:SetTexture(hl[1]); b._cenHL:SetTexCoord(hl[4], hl[5], hl[6], hl[7]) end
            b._cenHL:SetBlendMode("ADD")
            b._cenHL:SetAllPoints(b)
            b._cenHL:Hide()
            if b.GetHighlightTexture and b:GetHighlightTexture() then b:GetHighlightTexture():SetAlpha(0) end
            b:HookScript("OnEnter", function(self) self._cenOver = true; Paint(self) end)
            b:HookScript("OnLeave", function(self) self._cenOver = nil; Paint(self) end)
            b:HookScript("OnMouseDown", function(self) if Enabled(self) then self._cenDown = true; Paint(self) end end)
            b:HookScript("OnMouseUp", function(self) self._cenDown = nil; Paint(self) end)
            b:HookScript("OnShow", function(self) self._cenDown = nil; Paint(self) end)
            b:HookScript("OnSizeChanged", Paint)
            b:HookScript("OnEnable", Paint)
            b:HookScript("OnDisable", Paint)
            hooksecurefunc(b, "Enable", Paint)
            hooksecurefunc(b, "Disable", Paint)
            function b:CenStyle(s) self._cenStyle = s == "red" and "red" or "dark"; Paint(self) end
        end
        b._cenText = textObj or b._cenText or (b.GetFontString and b:GetFontString())
        b._cenStyle = style == "red" and "red" or "dark"
        Paint(b)
        return b
    end
end
