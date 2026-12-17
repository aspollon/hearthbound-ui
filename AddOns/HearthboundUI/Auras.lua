-- Buffs and debuffs in the kit's square frames: brass for buffs, green for weapon enchants, red for debuffs.
-- The frame's opening is 220 of its 336 pixels, so the frame is that much larger than the icon.
local HB = HearthboundUI

local function Frame(btn, file)
  if not btn or btn.hbFrame then return end
  local f = btn:CreateTexture(nil, "OVERLAY")
  f:SetTexture(HB.MEDIA .. file)
  f:SetPoint("CENTER"); f:SetSize(btn:GetWidth() * 336 / 220, btn:GetHeight() * 336 / 220)
  btn.hbFrame = f
  local icon = _G[btn:GetName() .. "Icon"]
  if icon then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  local border = _G[btn:GetName() .. "Border"]
  if border then HB.Kill(border) end
  local dur = _G[btn:GetName() .. "Duration"]
  if dur then HB.Font(dur, 10) end
end

local function All()
  for i = 1, BUFF_MAX_DISPLAY or 32 do Frame(_G["BuffButton" .. i], "AuraBuff") end
  for i = 1, DEBUFF_MAX_DISPLAY or 16 do Frame(_G["DebuffButton" .. i], "AuraDebuff") end
  for i = 1, 3 do Frame(_G["TempEnchant" .. i], "AuraGreen") end
end

HB.Module("Auras", function()
  All()
  -- the map's ring is wider than the stock border: the buffs start left of it
  if BuffFrame and Minimap then
    BuffFrame:ClearAllPoints()
    BuffFrame:SetPoint("TOPRIGHT", Minimap, "TOPLEFT", -Minimap:GetWidth() * 0.165 - 14, 8)
  end
  -- aura buttons are made when first needed
  if AuraButton_Update then hooksecurefunc("AuraButton_Update", function() pcall(All) end) end
  if BuffFrame_UpdateAllBuffAnchors then hooksecurefunc("BuffFrame_UpdateAllBuffAnchors", function() pcall(All) end) end
end)
