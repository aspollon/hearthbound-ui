-- Minimap: the stock border and its top strip go; the map sits in the kit's porthole with the compass rose, the
-- zone name on a wooden plate underneath.
local HB = HearthboundUI

HB.Module("Minimap", function()
  HB.Kill(MinimapBorder)
  HB.Kill(MinimapBorderTop)
  HB.KillByFile(MinimapCluster, { "ui-minimap-border" })
  local size = Minimap:GetWidth()
  local holder = CreateFrame("Frame", nil, Minimap)
  holder:SetFrameLevel(Minimap:GetFrameLevel() + 1)
  holder:SetAllPoints(Minimap)
  -- a slim brass-and-wood ring: its opening (radius 100 of 128) is the map's edge, so mail, zoom and the
  -- buttons around the map stay outside it
  local ring = HB.Tex(holder, "MinimapRing", "ARTWORK")
  ring:SetSize(size * 1.28, size * 1.28)
  ring:SetPoint("CENTER", Minimap, "CENTER")
  local k = size / 140
  -- everything the game and other add-ons put on the map draws above the ring
  local function Lift()
    for _, f in ipairs({ Minimap:GetChildren() }) do
      if f ~= holder and f:GetFrameLevel() <= holder:GetFrameLevel() then f:SetFrameLevel(holder:GetFrameLevel() + 2) end
    end
  end
  Lift(); HB.After(3, Lift)
  if MinimapZoneTextButton and MinimapZoneText then
    local plate = CreateFrame("Frame", nil, MinimapCluster)
    plate:SetFrameLevel(holder:GetFrameLevel() + 1)
    plate:SetSize(size * 1.25, 30)
    plate:SetPoint("TOP", Minimap, "BOTTOM", 0, -12 * k)
    local p = HB.Tex(plate, "NamePlate", "BACKGROUND", "NamePlate")
    p:SetAllPoints(plate)
    MinimapZoneTextButton:SetParent(plate)
    MinimapZoneTextButton:ClearAllPoints()
    MinimapZoneTextButton:SetPoint("CENTER", plate, "CENTER", 0, 1)
    MinimapZoneTextButton:SetFrameLevel(plate:GetFrameLevel() + 1)
    MinimapZoneText:ClearAllPoints()
    MinimapZoneText:SetPoint("CENTER", MinimapZoneTextButton, "CENTER")
    HB.Font(MinimapZoneText, 12)
  end
end)
