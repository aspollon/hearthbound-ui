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
  -- 1792 x 128 board picture: its height follows the width so the straps keep their shape
  board:SetScript("OnSizeChanged", function(self, w) self:SetHeight(math.max(h * 1.6, w / 14)) end)
  board:SetHeight(h * 2)
  local t = HB.Tex(board, "ActionBoardWide", "BACKGROUND", "ActionBoardWide")
  t:SetAllPoints(board)
end)
