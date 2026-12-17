-- Tooltips on the kit's slim dark board: nine pieces so the brass corners keep their size on any tooltip.
-- Picture 1091 x 306; a corner is about 55 pixels, so 0.0504 of the width and 0.18 of the height.
local HB = HearthboundUI

local function Style(tip)
  if not tip or tip.hbNine then return end
  tip.hbNine = HB.Nine9(tip, "Tooltip", 14, 0.0504, 0.18, "BACKGROUND", 2)
  local function Clear()
    if tip.SetBackdropColor then tip:SetBackdropColor(0, 0, 0, 0); tip:SetBackdropBorderColor(0, 0, 0, 0) end
  end
  Clear()
  tip:HookScript("OnShow", Clear)
  for _, sc in ipairs({ "OnTooltipSetItem", "OnTooltipSetUnit", "OnTooltipSetSpell" }) do
    if tip:HasScript(sc) then tip:HookScript(sc, Clear) end
  end
end

HB.Module("Tooltip", function()
  for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3",
                       "WorldMapTooltip", "FriendsTooltip", "SmallTextTooltip" }) do
    pcall(Style, _G[n])
  end
  -- quality colours on items would hide behind the brass otherwise; the border colour the game sets is dropped
  if GameTooltip_SetDefaultAnchor then hooksecurefunc("GameTooltip_SetDefaultAnchor", function(t) if t.hbNine and t.SetBackdropColor then t:SetBackdropColor(0, 0, 0, 0); t:SetBackdropBorderColor(0, 0, 0, 0) end end) end
end)
