--[[
    Centinela Suite 6 - Modo edición común
      C.EditMode:Register(frame, etiqueta, clave)  -- el marco se mueve con el modo edición; posición en el perfil
      C.EditMode:Toggle(activo?) / :IsActive() / :ApplyAll()
    Recuadros bronce sobre cada marco registrado: arrastrar para mover, clic derecho para restablecer.
    Se apaga solo al entrar en combate (nada protegido en combate). Avisa con CENTINELA_EDITMODE(activo).
]]
local C = Centinela
local K = C.Kit
local L = C.L
local COL = K.COLORS

local E = { items = {}, order = {}, active = false }
C.EditMode = E

local function Positions()
    local p = C.db and C.db.profile
    if not p then return nil end
    if type(p.positions) ~= "table" then p.positions = {} end
    return p.positions
end

local function SavePoint(item)
    local f = item.frame
    local point, _, relPoint, x, y = f:GetPoint(1)
    if not point then return end
    local pos = Positions()
    if pos then pos[item.key] = { point, relPoint, math.floor(x + 0.5), math.floor(y + 0.5) } end
end

local function Apply(item)
    local f = item.frame
    if f:IsProtected() and InCombatLockdown() then return end
    local pos = Positions()
    local p = pos and pos[item.key]
    if type(p) ~= "table" or not p[1] then p = item.default end
    if not p or not p[1] then return end
    f:ClearAllPoints()
    f:SetPoint(p[1], UIParent, p[2] or p[1], p[3] or 0, p[4] or 0)
end

function E:ApplyAll()
    for _, item in ipairs(self.order) do Apply(item) end
end

function E:Register(frame, label, key)
    if not frame then return end
    key = key or (frame.GetName and frame:GetName()) or tostring(label)
    local item = self.items[key]
    if not item then
        item = { key = key }
        self.items[key] = item
        self.order[#self.order + 1] = item
    end
    item.frame, item.label = frame, label or key
    -- posición por defecto = la que tenga ahora (la de «Restablecer»)
    local point, rel, relPoint, x, y = frame:GetPoint(1)
    if point then
        local relName = rel and rel.GetName and rel:GetName()
        if rel == nil or rel == UIParent or relName == "UIParent" then
            item.default = { point, relPoint, x or 0, y or 0 }
        else
            -- anclado a otro marco: se pasa a coordenadas de pantalla
            local cx, cy = frame:GetCenter()
            if cx then
                local s = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
                local ux, uy = UIParent:GetCenter()
                item.default = { "CENTER", "CENTER", cx - ux / s, cy - uy / s }
            end
        end
    end
    if not item.default then item.default = { "CENTER", "CENTER", 0, 0 } end
    if C.db then Apply(item) end
    if self.active then self:ShowOverlay(item) end
end

-------------------------------------------------------------------------------
-- Recuadros
-------------------------------------------------------------------------------
local function OnDragStart(ov)
    local item = ov.item
    local f = item.frame
    if f:IsProtected() and InCombatLockdown() then return end
    f:SetMovable(true)
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    f:StartMoving()
    ov.moving = true
end

local function OnDragStop(ov)
    if not ov.moving then return end
    ov.moving = nil
    local item = ov.item
    local f = item.frame
    f:StopMovingOrSizing()
    if f.SetUserPlaced then f:SetUserPlaced(false) end
    SavePoint(item)
    -- vuelve a anclar a UIParent con el punto guardado (StartMoving deja otro ancla)
    Apply(item)
end

local function Reset(item)
    local pos = Positions()
    if pos then pos[item.key] = nil end
    Apply(item)
end

function E:ShowOverlay(item)
    local ov = item.overlay
    if not ov then
        ov = CreateFrame("Button", nil, UIParent)
        ov:SetFrameStrata("DIALOG")
        ov:EnableMouse(true)
        ov:RegisterForDrag("LeftButton")
        ov:RegisterForClicks("RightButtonUp")
        K:Backdrop(ov, { COL.bronze[1] * 0.3, COL.bronze[2] * 0.3, COL.bronze[3] * 0.3, 0.45 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.95 })
        ov.text = K:Text(ov, 11, COL.gold, "OUTLINE")
        ov.text:SetPoint("CENTER")
        ov.text:SetJustifyH("CENTER")
        ov.item = item
        ov:SetScript("OnDragStart", OnDragStart)
        ov:SetScript("OnDragStop", OnDragStop)
        ov:SetScript("OnHide", OnDragStop)
        ov:SetScript("OnClick", function(self, button) if button == "RightButton" then Reset(self.item) end end)
        ov:SetScript("OnEnter", function(self)
            self.cenBackdrop:SetColors({ COL.bronze[1] * 0.5, COL.bronze[2] * 0.5, COL.bronze[3] * 0.5, 0.6 })
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(self.item.label, 1, 0.82, 0)
            GameTooltip:AddLine(L.EDIT_TIP, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        ov:SetScript("OnLeave", function(self)
            self.cenBackdrop:SetColors({ COL.bronze[1] * 0.3, COL.bronze[2] * 0.3, COL.bronze[3] * 0.3, 0.45 })
            GameTooltip:Hide()
        end)
        item.overlay = ov
    end
    local f = item.frame
    ov:ClearAllPoints()
    local w, h = f:GetWidth() or 0, f:GetHeight() or 0
    if w < 24 or h < 16 then
        ov:SetPoint("CENTER", f, "CENTER")
        local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
        ov:SetWidth(math.max(w * s, 120)); ov:SetHeight(math.max(h * s, 28))
    else
        ov:SetPoint("TOPLEFT", f, "TOPLEFT"); ov:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
    end
    ov.text:SetText(item.label)
    ov:Show()
end

-------------------------------------------------------------------------------
-- Rejilla y barra del modo edición
-------------------------------------------------------------------------------
local grid
local function ShowGrid(on)
    if not on then if grid then grid:Hide() end return end
    if not grid then
        grid = CreateFrame("Frame", nil, UIParent)
        grid:SetAllPoints(UIParent)
        grid:SetFrameStrata("BACKGROUND")
        local w, h = UIParent:GetWidth(), UIParent:GetHeight()
        local step = 32
        local cx, cy = w / 2, h / 2
        local function Line(vertical, off, center)
            local t = grid:CreateTexture(nil, "BACKGROUND")
            t:SetTexture(C.WHITE)
            if center then t:SetVertexColor(0.9, 0.3, 0.2, 0.6) else t:SetVertexColor(0, 0, 0, 0.35) end
            if vertical then
                t:SetWidth(1); t:SetPoint("TOP", grid, "TOPLEFT", off, 0); t:SetPoint("BOTTOM", grid, "BOTTOMLEFT", off, 0)
            else
                t:SetHeight(1); t:SetPoint("LEFT", grid, "BOTTOMLEFT", 0, off); t:SetPoint("RIGHT", grid, "BOTTOMRIGHT", 0, off)
            end
        end
        for i = 0, math.ceil(cx / step) do
            Line(true, cx + i * step, i == 0)
            if i > 0 then Line(true, cx - i * step) end
        end
        for i = 0, math.ceil(cy / step) do
            Line(false, cy + i * step, i == 0)
            if i > 0 then Line(false, cy - i * step) end
        end
    end
    grid:Show()
end

local bar
local function Bar()
    if bar then return bar end
    bar = CreateFrame("Frame", "CentinelaEditModeBar", UIParent)
    bar:SetWidth(470); bar:SetHeight(64)
    bar:SetPoint("TOP", 0, -24)
    bar:SetFrameStrata("FULLSCREEN_DIALOG")
    bar:EnableMouse(true)
    bar:SetMovable(true)
    bar:SetClampedToScreen(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", bar.StartMoving)
    bar:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self:SetUserPlaced(false) end)
    K:Backdrop(bar, K.COLORS.bg, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.8 })
    local accent = bar:CreateTexture(nil, "ARTWORK")
    K.Solid(accent, COL.bronze, 0.9)
    accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)
    local title = K:Text(bar, 13, COL.gold)
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText(L.EDIT_TITLE)
    local hint = K:Text(bar, 11, COL.muted)
    hint:SetPoint("TOPRIGHT", -12, -11)
    hint:SetJustifyH("RIGHT")
    hint:SetText(L.EDIT_HINT)
    local gridC = K:Check(bar, L.EDIT_GRID,
        function() return C.db.global.grid end,
        function(v) C.db.global.grid = v; ShowGrid(v) end)
    gridC:SetWidth(110)
    gridC:SetPoint("BOTTOMLEFT", 10, 8)
    local reset = K:Button(bar, L.EDIT_RESET_ALL, 140, 24, "dark")
    reset:SetPoint("BOTTOMRIGHT", -112, 8)
    reset:SetScript("OnClick", function()
        C:Confirm(L.EDIT_RESET_ASK, function() for _, item in ipairs(E.order) do Reset(item) end end)
    end)
    local done = K:Button(bar, L.EDIT_DONE, 96, 24, "red")
    done:SetPoint("BOTTOMRIGHT", -10, 8)
    done:SetScript("OnClick", function() E:Toggle(false) end)
    bar.grid = gridC
    return bar
end

function E:IsActive() return self.active end

function E:Toggle(on)
    if on == nil then on = not self.active end
    if on and InCombatLockdown() then C:Print(L.EDIT_COMBAT) return end
    if on == self.active then return end
    self.active = on
    if on then
        for _, item in ipairs(self.order) do self:ShowOverlay(item) end
        local b = Bar()
        b.grid:Refresh()
        b:Show()
        ShowGrid(C.db.global.grid)
        if C.Control and C.Control.frame and C.Control.frame:IsShown() then C.Control.frame:Hide(); self.reopen = true end
    else
        for _, item in ipairs(self.order) do if item.overlay then item.overlay:Hide() end end
        if bar then bar:Hide() end
        ShowGrid(false)
        if self.reopen then self.reopen = nil; C:Open() end
    end
    C:Fire("CENTINELA_EDITMODE", on)
end

C:Listen("PLAYER_REGEN_DISABLED", function()
    if E.active then
        E:Toggle(false)
        C:Print(L.EDIT_COMBAT_OFF)
    end
end)
