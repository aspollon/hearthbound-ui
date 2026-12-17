-- Buffs and debuffs in the kit's square frames: brass for buffs, green for weapon enchants, red for debuffs.
-- The frame's opening is 220 of its 336 pixels, so the frame is that much larger than the icon.
local HB = HearthboundUI

local function Frame(btn, file)
  if not btn or btn.hbFrame then return end
  local f = btn:CreateTexture(nil, "BORDER")
  f:SetTexture(HB.MEDIA .. file)
  f:SetPoint("CENTER"); f:SetSize(btn:GetWidth() * 336 / 220, btn:GetHeight() * 336 / 220)
  btn.hbFrame = f
  local icon = _G[btn:GetName() .. "Icon"]
  if icon then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  local border = _G[btn:GetName() .. "Border"]
  if border then HB.Kill(border) end
  local dur = _G[btn:GetName() .. "Duration"]
  if dur then
    HB.Font(dur, 10)
    -- below the frame, not under it
    dur:ClearAllPoints(); dur:SetPoint("TOP", btn, "BOTTOM", 0, -btn:GetHeight() * 0.22)
    dur:SetDrawLayer("OVERLAY")
  end
  local count = _G[btn:GetName() .. "Count"]
  if count and count.SetDrawLayer then count:SetDrawLayer("OVERLAY") end
end

local function All()
  for i = 1, BUFF_MAX_DISPLAY or 32 do Frame(_G["BuffButton" .. i], "AuraBuff") end
  for i = 1, DEBUFF_MAX_DISPLAY or 16 do Frame(_G["DebuffButton" .. i], "AuraDebuff") end
  for i = 1, 3 do Frame(_G["TempEnchant" .. i], "AuraGreen") end
end

-- the game packs aura buttons 5 apart; the frames need 14 and the time below each its own row
local function Spread()
  for _, prefix in ipairs({ "BuffButton", "DebuffButton", "TempEnchant" }) do
    for i = 1, 40 do
      local b = _G[prefix .. i]
      if not b then break end
      if b:IsShown() and b:GetNumPoints() == 1 then
        local p, rel, rp, x, y = b:GetPoint(1)
        if p == "RIGHT" and rp == "LEFT" and x and x > -10 then
          b:ClearAllPoints(); b:SetPoint(p, rel, rp, -14, y or 0)
        elseif p == "TOP" and rp == "BOTTOM" and y and y > -20 then
          b:ClearAllPoints(); b:SetPoint(p, rel, rp, x or 0, -22)
        end
      end
    end
  end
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
  if BuffFrame_UpdateAllBuffAnchors then hooksecurefunc("BuffFrame_UpdateAllBuffAnchors", function() pcall(All); pcall(Spread) end) end
  if DebuffButton_UpdateAnchors then hooksecurefunc("DebuffButton_UpdateAnchors", function() pcall(Spread) end) end
  pcall(Spread)
end)
