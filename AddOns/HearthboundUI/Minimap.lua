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
  -- a slim brass-and-wood ring: its opening (radius 193 of 256) is the map's edge, so mail, zoom and the
  -- buttons around the map stay outside it
  local ring = HB.Tex(holder, "MinimapRing", "ARTWORK")
  ring:SetSize(size * 1.33, size * 1.33)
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
    HB.zonePlate = plate
    local p = HB.Tex(plate, "NamePlate", "BACKGROUND", "NamePlate")
    p:SetAllPoints(plate)
    MinimapZoneTextButton:SetParent(plate)
    MinimapZoneTextButton:ClearAllPoints()
    MinimapZoneTextButton:SetPoint("CENTER", plate, "CENTER", 0, 1)
    MinimapZoneTextButton:SetFrameLevel(plate:GetFrameLevel() + 1)
    MinimapZoneText:ClearAllPoints()
    MinimapZoneText:SetPoint("CENTER", MinimapZoneTextButton, "CENTER")
    HB.Font(MinimapZoneText, 12)
    -- the quest tracker hangs below the plate, not across it
    local function Watch()
      if not WatchFrame then return end
      local pts = {}
      for i = 1, WatchFrame:GetNumPoints() do pts[i] = { WatchFrame:GetPoint(i) } end
      WatchFrame:ClearAllPoints()
      -- left of the right-hand action bars when they are on
      local x, edge = 0, nil
      for _, b in ipairs({ MultiBarLeft, MultiBarRight }) do
        if b and b:IsShown() and b:GetLeft() then edge = math.min(edge or b:GetLeft(), b:GetLeft()) end
      end
      if edge and plate:GetRight() and edge - 8 < plate:GetRight() then x = edge - 8 - plate:GetRight() end
      WatchFrame:SetPoint("TOPRIGHT", plate, "BOTTOMRIGHT", x, -10)
      for _, p in ipairs(pts) do
        if p[1] and p[1]:find("BOTTOM") then WatchFrame:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
      end
    end
    if UIParent_ManageFramePositions then hooksecurefunc("UIParent_ManageFramePositions", function() pcall(Watch) end) end
    -- the tracker is moved by more than the manager (its own updates, vehicles): put it back after any move
    local busy = false
    if WatchFrame then
      hooksecurefunc(WatchFrame, "SetPoint", function()
        if busy then return end
        busy = true; pcall(Watch); busy = false
      end)
    end
    busy = true; pcall(Watch); busy = false
  end
end)

-- The buttons around the map: the kit's round wooden buttons with painted symbols. Buttons whose icon the game
-- changes (tracking type, add-on buttons) keep their icon inside the kit's open ring.
local function Round(btn, file, size)
  if not btn then return end
  size = size or 26
  btn:SetSize(size, size)
  for _, k in ipairs({ "SetNormalTexture", "SetPushedTexture", "SetDisabledTexture" }) do
    if btn[k] then btn[k](btn, HB.MEDIA .. file) end
  end
  local n, p, d = btn:GetNormalTexture(), btn:GetPushedTexture(), btn.GetDisabledTexture and btn:GetDisabledTexture()
  for _, t in ipairs({ n, p, d }) do
    if t then t:ClearAllPoints(); t:SetAllPoints(btn); t:SetTexCoord(0, 1, 0, 1); t.SetTexCoord = function() end end
  end
  if p then p:SetVertexColor(0.75, 0.7, 0.65) end
  if d and d.SetDesaturated then d:SetDesaturated(true) end
  if btn.SetHighlightTexture then
    btn:SetHighlightTexture(HB.MEDIA .. "Round_glow")
    local h = btn:GetHighlightTexture()
    h:ClearAllPoints(); h:SetPoint("CENTER"); h:SetSize(size * 1.25, size * 1.25); h:SetBlendMode("ADD"); h:SetAlpha(0.5)
  end
end

-- an icon in the open ring, cut round-ish so its corners hide under the wood
local function Ringed(btn, icon, border)
  if not btn or btn.hbRing then return end
  if border then HB.Kill(border) end
  HB.KillByFile(btn, { "minimap-trackingborder", "ui-minimap-background" })
  local r = btn:CreateTexture(nil, "OVERLAY", nil, 7)
  r:SetTexture(HB.MEDIA .. "RoundRing")
  r:SetPoint("CENTER", icon or btn, "CENTER")
  local s = math.max(btn:GetWidth(), 20) * 1.05
  r:SetSize(s, s)
  btn.hbRing = r
  if icon and icon.SetTexCoord then icon:SetTexCoord(0.1, 0.9, 0.1, 0.9) end   -- some buttons hand a frame, not a picture
end

HB.Module("MinimapButtons", function()
  Round(MinimapZoomIn, "Round_zoom_in", 24)
  Round(MinimapZoomOut, "Round_zoom_out", 24)
  -- the day-night clock moves its picture by the time of day; the calendar symbol stays still
  Round(GameTimeFrame, "Round_calendar", 30)
  -- the game writes the day of the month over it; the calendar symbol says it better
  -- after a click the game puts its own picture and the day back: both stay as the kit has them
  if GameTimeFrame then
    local g = GameTimeFrame
    for _, k in ipairs({ "SetNormalTexture", "SetPushedTexture", "SetDisabledTexture" }) do g[k] = function() end end
    for _, r in ipairs({ g:GetRegions() }) do
      if r:GetObjectType() == "FontString" then r:SetAlpha(0); r.SetAlpha = function() end; r:Hide(); r.Show = function() end end
    end
    g.SetText = function() end
  end
  if MiniMapMailFrame then
    HB.Kill(MiniMapMailBorder)
    if MiniMapMailIcon then
      MiniMapMailIcon:SetTexture(HB.MEDIA .. "Round_mail"); MiniMapMailIcon:SetTexCoord(0, 1, 0, 1)
      MiniMapMailIcon:ClearAllPoints(); MiniMapMailIcon:SetAllPoints(MiniMapMailFrame)
    end
    MiniMapMailFrame:SetSize(28, 28)
  end
  if MiniMapTracking then
    HB.Kill(MiniMapTrackingBackground)
    Ringed(MiniMapTrackingButton or MiniMapTracking, MiniMapTrackingIcon, MiniMapTrackingButtonBorder)
  end
  if MiniMapLFGFrame then Ringed(MiniMapLFGFrame, MiniMapLFGFrameIcon, MiniMapLFGFrameBorder) end
  if MiniMapBattlefieldFrame then Ringed(MiniMapBattlefieldFrame, MiniMapBattlefieldIcon, MiniMapBattlefieldBorder) end
  -- add-on buttons (LibDBIcon and the like) carry the stock tracking border; it becomes the kit's ring
  local function AddOns()
    for _, f in ipairs({ Minimap:GetChildren() }) do
      if f:GetObjectType() == "Button" and not f.hbRing and f ~= MinimapZoomIn and f ~= MinimapZoomOut then
        for _, r in ipairs({ f:GetRegions() }) do
          local file = r.GetTexture and (r:GetTexture() or ""):lower() or ""
          if file:find("minimap-trackingborder", 1, true) then
            local icon = f.icon or _G[(f:GetName() or "") .. "Icon"]
            pcall(Ringed, f, icon, r)
            break
          end
        end
      end
    end
  end
  AddOns(); HB.After(3, AddOns); HB.After(10, AddOns)
end)
