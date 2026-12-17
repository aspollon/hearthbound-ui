-- Main action bar: the stone bar, its gryphons and the level-cap strip go; one wooden board carries the whole bar,
-- buttons, menu and bags. The slots themselves come from the kit through the Hearthbound skin patch.
local HB = HearthboundUI

HB.Module("ActionBars", function()
  HB.KillByFile(MainMenuBarArtFrame, { "ui-mainmenubar-dwarf", "ui-mainmenubar-endcap", "ui-mainmenubar-maxlevel", "ui-mainmenubar-human" })
  HB.KillByFile(MainMenuBar, { "ui-mainmenubar-dwarf", "ui-mainmenubar-maxlevel" })
  for _, n in ipairs({ "MainMenuBarLeftEndCap", "MainMenuBarRightEndCap", "MainMenuBarTexture0", "MainMenuBarTexture1",
                       "MainMenuBarTexture2", "MainMenuBarTexture3", "MainMenuMaxLevelBar0", "MainMenuMaxLevelBar1",
                       "MainMenuMaxLevelBar2", "MainMenuMaxLevelBar3", "MainMenuBarPerformanceBar" }) do
    HB.Kill(_G[n])
  end
  -- the latency meter's stone socket under the key ring; its tooltip button stays
  if MainMenuBarPerformanceBarFrame then HB.KillRegions(MainMenuBarPerformanceBarFrame) end
  if not ActionButton1 then return end
  local board = CreateFrame("Frame", "HearthboundActionBoard", MainMenuBar)
  board:SetFrameLevel(math.max(0, MainMenuBar:GetFrameLevel()))
  board:SetFrameStrata(MainMenuBar:GetFrameStrata())
  local h = ActionButton1:GetHeight()
  local right = MainMenuBarBackpackButton or ActionButton12
  board:SetPoint("LEFT", ActionButton1, "LEFT", -h * 0.8, 0)
  board:SetPoint("RIGHT", right, "RIGHT", h * 0.8, 0)
  -- a band of 13 above and below the buttons: room for the experience rail, and the board ends near the screen edge
  board:SetHeight(h * 1.75)
  local t = HB.Tex(board, "ActionBoardWide", "BACKGROUND", "ActionBoardWide")
  t:SetAllPoints(board)
  -- every slot keeps a socket on the board, empty or not: the game hides empty main-bar buttons
  for i = 1, 12 do
    local b = _G["ActionButton" .. i]
    if b then
      local s = board:CreateTexture(nil, "ARTWORK")
      s:SetTexture(HB.MEDIA .. "Slot")
      s:SetPoint("CENTER", b, "CENTER"); s:SetSize(b:GetWidth() * 1.12, b:GetHeight() * 1.12)
    end
  end
end)
