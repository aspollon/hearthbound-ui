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
      -- white text would vanish on parchment
      local text = _G["StaticPopup" .. i .. "Text"]
      if text then text:SetTextColor(0.24, 0.14, 0.06); text:SetShadowOffset(0, 0); text.SetTextColor = function() end end
    end
  end
end

HB.Module("Windows", function()
  Skin(LootFrame, "LootWindow", { 2, 2, 64, 6 })
  Skin(QuestFrame, "QuestWindow", { 4, 4, 26, 62 }, { "ui-questdetails", "ui-questgreeting", "ui-questframe-" })
  Skin(MerchantFrame, "MerchantWindow", { 2, -14, 24, 58 })
  Popups()
end)
