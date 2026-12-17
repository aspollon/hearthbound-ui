-- Bags in the kit's leather satchel: the satchel behind the item slots, each slot in its own wooden socket.
-- Satchel picture 714 x 866: inner panel x 125-587, y 137-775. 
local HB = HearthboundUI

local function Slot(btn)
  if not btn or btn.hbSlot then return end
  local s = btn:CreateTexture(nil, "BACKGROUND", nil, -7)
  s:SetTexture(HB.MEDIA .. "Slot")
  -- slots stand 41 apart for 37-wide buttons: the socket fills that pitch, its rim shows around the icon
  s:SetPoint("CENTER"); s:SetSize(btn:GetWidth() * 1.16, btn:GetHeight() * 1.16)
  btn.hbSlot = s
  local n = btn:GetNormalTexture(); if n then n:SetAlpha(0) end
end

local function Container(i)
  local n = "ContainerFrame" .. i
  local f = _G[n]
  if not f then return end
  if not f.hbArt then
    -- the stock satchel art: its top, middle pieces, bottom and portrait go
    for _, r in ipairs({ f:GetRegions() }) do
      if r:GetObjectType() == "Texture" then HB.Kill(r) end
    end
    HB.KillByFile(_G[n .. "PortraitButton"], { "" })
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    -- the items sit right-aligned in a 192-wide frame; the satchel's panel is 0.65 of its width
    art:SetPoint("TOPLEFT", f, "TOPLEFT", -26, 10)
    art:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 28, -16)
    HB.Art(art, "BagWindow", "BACKGROUND"):SetAllPoints(art)
    f.hbArt = art
    local name = _G[n .. "Name"]
    if name then name:ClearAllPoints(); name:SetPoint("TOP", art, "TOP", 10, -18); HB.Font(name, 12) end
  end
  for s = 1, MAX_CONTAINER_ITEMS or 36 do Slot(_G[n .. "Item" .. s]) end
end

HB.Module("Bags", function()
  for i = 1, NUM_CONTAINER_FRAMES or 13 do pcall(Container, i) end
  if ContainerFrame_GenerateFrame then
    hooksecurefunc("ContainerFrame_GenerateFrame", function(frame) if frame then pcall(Container, tonumber((frame:GetName() or ""):match("%d+")) or 1) end end)
  end
end)
