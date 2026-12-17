-- Loot, quest, merchant and dialog windows on the kit's own frames: the treasure chest, the pinned parchment, the
-- market stall and the lantern board. The game's frames keep their buttons and text; only their art is swapped.
local HB = HearthboundUI

-- `box` = the visible part of the stock window (left, top, right, bottom insets); `patterns` = art of its panels
local function Skin(frame, file, box, patterns)
  if not frame or frame.hbArt then return end
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == "Texture" then HB.Kill(r) end
  end
  if patterns then HB.KillByFile(frame, patterns) end
  local art = CreateFrame("Frame", nil, frame)
  art:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
  art:SetPoint("TOPLEFT", frame, "TOPLEFT", box[1], -box[2])
  art:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -box[3], box[4])
  HB.Art(art, file, "BACKGROUND"):SetAllPoints(art)
  frame.hbArt = art
  return art
end

local function Popups()
  for i = 1, STATICPOPUP_NUMDIALOGS or 4 do
    local p = _G["StaticPopup" .. i]
    if p and not p.hbArt then
      local function Clear() if p.SetBackdropColor then p:SetBackdropColor(0, 0, 0, 0); p:SetBackdropBorderColor(0, 0, 0, 0) end end
      Clear(); p:HookScript("OnShow", Clear)
      local art = CreateFrame("Frame", nil, p)
      art:SetFrameLevel(math.max(0, p:GetFrameLevel() - 1))
      -- the lantern hangs above the board, so the picture reaches a little over the dialog's top
      art:SetPoint("TOPLEFT", p, "TOPLEFT", -16, 26)
      art:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 16, -14)
      HB.Art(art, "DialogPanel", "BACKGROUND"):SetAllPoints(art)
      p.hbArt = art
      -- white text would vanish on parchment (the night mode's light ink: Night.lua)
      local text = _G["StaticPopup" .. i .. "Text"]
      if text then
        local set = text.SetTextColor
        text.hbInk = function(r, g, b) set(text, r, g, b) end
        local c = HB.ink or { 0.24, 0.14, 0.06 }
        set(text, c[1], c[2], c[3]); text:SetShadowOffset(0, 0); text.SetTextColor = function() end
      end
    end
  end
end

HB.Module("Windows", function()
  -- insets worked out so each picture's inner panel covers where the stock window puts its text and buttons:
  -- the quest text from x 19, the merchant's items from x 11 (moved to 80, clear of the stall's posts; the stall reaches 46 past the frame's right edge so it is not cut off at the screen's left), loot names
  Skin(LootFrame, "LootWindow", { 2, 2, 40, 6 })
  Skin(QuestFrame, "QuestWindow", { -23, 12, -1, 20 }, { "ui-questdetails", "ui-questgreeting", "ui-questframe-" })
  Skin(MerchantFrame, "MerchantWindow", { 0, -50, -46, 25 })
  if MerchantItem1 then
    local p, rel, rp, x, y = MerchantItem1:GetPoint(1)
    if p then MerchantItem1:SetPoint(p, rel, rp, (x or 0) + 69, y) end
  end
  Popups()
end)
