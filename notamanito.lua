local ADDON = "Notamanito"
local POIData = AscensionPOI_Data

local frame = CreateFrame("Frame")
frame.pins = {}

-- Debug function
local function Debug(msg)
    DEFAULT_CHAT_FRAME:AddMessage(ADDON..": "..tostring(msg))
end

local function parseKey(k)
    local n = tonumber(k)
    if not n then return nil end
    local x = math.floor(n / 10000) / 100
    local y = (n % 10000) / 100
    if x <= 0 or y <= 0 or x > 100 or y > 100 then return nil end
    return x, y
end

local tooltipFrame = CreateFrame("Frame", "NotamanitoTooltip", WorldMapFrame)
tooltipFrame:SetSize(120, 30)
tooltipFrame:Hide()

tooltipFrame:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
tooltipFrame:SetBackdropColor(0, 0, 0, 0.9)
tooltipFrame:SetBackdropBorderColor(1, 0.8, 0, 1)

tooltipFrame.text = tooltipFrame:CreateFontString(nil, "OVERLAY")
tooltipFrame.text:SetFontObject("GameFontNormalSmall")
tooltipFrame.text:SetPoint("CENTER", 0, 0)

local function CreatePin()
    local pin = CreateFrame("Button", nil, WorldMapDetailFrame)
    pin:SetFrameStrata("FULLSCREEN")
    pin:SetSize(16, 16)
    pin:EnableMouse(true)
    
    local texture = pin:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints()
    texture:SetTexture("Interface/Icons/INV_Box_01")
    texture:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    pin.texture = texture
    
    pin:SetScript("OnEnter", function(self)
        if self.nodeData then
            tooltipFrame.text:SetText(self.nodeData.name)
            local textWidth = tooltipFrame.text:GetStringWidth()
            tooltipFrame:SetWidth(textWidth + 20)
            
            -- Posicionar el tooltip sobre el pin
            tooltipFrame:ClearAllPoints()
            tooltipFrame:SetPoint("BOTTOM", self, "TOP", 0, 5)
            tooltipFrame:Show()
            
            self.texture:SetVertexColor(1, 0.8, 0)
        end
    end)
    
    pin:SetScript("OnLeave", function(self)
        tooltipFrame:Hide()
        self.texture:SetVertexColor(1, 1, 1)
    end)
    
    return pin
end

local function UpdateMap()
    --Debug("Actualizando mapa")
    
    if not WorldMapFrame:IsVisible() or not WorldMapDetailFrame:IsVisible() then
        return
    end
    
    for _, pin in pairs(frame.pins) do
        pin:Hide()
    end
    
    local mapFile = GetMapInfo()
    if not mapFile or not POIData[mapFile] then 
        -- Debug("No hay datos para el mapa: " .. tostring(mapFile))
        return 
    end
    
    -- Debug("Procesando mapa: " .. mapFile)
    
    local mapFrame = WorldMapDetailFrame
    local width = mapFrame:GetWidth()
    local height = mapFrame:GetHeight()
    
    for coord, pointData in pairs(POIData[mapFile]) do
        local x, y = parseKey(coord)
        if x and y then
            local pin = frame.pins[coord]
            if not pin then
                pin = CreatePin()
                frame.pins[coord] = pin
                --Debug("Nuevo pin creado en " .. x .. ", " .. y .. " para " .. tostring(pointData.name))
            end
            
            pin.nodeData = pointData
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", mapFrame, "TOPLEFT", width * (x/100), -height * (y/100))
            pin:Show()
        end
    end
end

frame:RegisterEvent("WORLD_MAP_UPDATE")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")

frame:RegisterEvent("ZONE_CHANGED")
frame:RegisterEvent("ZONE_CHANGED_INDOORS")

frame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        if not POIData then
            -- Debug("ERROR: Datos POI no encontrados")
            return
        end
        -- Debug("Datos POI cargados correctamente")
        UpdateMap()  -- Actualizar inmediatamente al cargar
    else
        UpdateMap()
    end
end)

if WorldMapFrame then
    WorldMapFrame:HookScript("OnHide", function()
        tooltipFrame:Hide()
    end)
end

WorldMapFrame:HookScript("OnUpdate", function()
    if tooltipFrame:IsShown() then
        tooltipFrame:SetFrameStrata("TOOLTIP")
        tooltipFrame:SetFrameLevel(WorldMapFrame:GetFrameLevel() + 100)
    end
end)
