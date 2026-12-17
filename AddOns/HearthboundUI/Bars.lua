-- Menu buttons, bag bar and experience bar from kit part 1: wooden tiles with painted symbols, a leather backpack,
-- round pouch rings and a wooden rail for the experience bar.
local HB = HearthboundUI

local MICRO = {
  CharacterMicroButton = "character", SpellbookMicroButton = "spellbook", TalentMicroButton = "talents",
  AchievementMicroButton = "achievements", QuestLogMicroButton = "questlog", SocialsMicroButton = "social",
  LFDMicroButton = "lfg", PVPMicroButton = "pvp", MainMenuMicroButton = "mainmenu", HelpMicroButton = "help",
}

-- the stock micro buttons are tall tabs; the tile sits in their lower, visible part
local function Tile(btn, file)
  local w = btn:GetWidth() + 2
  local function Put(t)
    if not t then return end
    t:ClearAllPoints()
    t:SetPoint("BOTTOM", btn, "BOTTOM", 0, 1)
    t:SetSize(w, w)
    t:SetTexCoord(0, 1, 0, 1)
  end
  btn:SetNormalTexture(HB.MEDIA .. file); Put(btn:GetNormalTexture())
  btn:SetPushedTexture(HB.MEDIA .. file); Put(btn:GetPushedTexture())
  btn:GetPushedTexture():SetVertexColor(0.7, 0.65, 0.6)
  btn:SetDisabledTexture(HB.MEDIA .. file); Put(btn:GetDisabledTexture())
  if btn:GetDisabledTexture().SetDesaturated then btn:GetDisabledTexture():SetDesaturated(true) end
  btn:SetHighlightTexture(HB.MEDIA .. "SlotHighlight"); Put(btn:GetHighlightTexture())
  btn:GetHighlightTexture():SetBlendMode("ADD"); btn:GetHighlightTexture():SetAlpha(0.35)
  -- the game must not swap the files back (flashing, enable/disable)
  for _, k in ipairs({ "SetNormalTexture", "SetPushedTexture", "SetDisabledTexture", "SetHighlightTexture" }) do
    btn[k] = function() end
  end
end

local function Micro()
  for name, key in pairs(MICRO) do
    local b = _G[name]
    if b then pcall(Tile, b, "Micro_" .. key) end
  end
  HB.Kill(MicroButtonPortrait)
end

-- the backpack becomes the kit's leather backpack, the four bag slots sit in square wooden sockets
local function BagBar()
  local bp = MainMenuBarBackpackButton
  if bp then
    local icon = _G.MainMenuBarBackpackButtonIconTexture
    if icon then
      icon:SetTexture(HB.MEDIA .. "Backpack"); icon:SetTexCoord(0, 1, 0, 1)
      icon:ClearAllPoints(); icon:SetPoint("CENTER"); icon:SetSize(bp:GetWidth() * 1.25, bp:GetHeight() * 1.25)
      icon.SetTexture = function() end
    end
    HB.Kill(bp:GetNormalTexture())
  end
  for i = 0, 3 do
    local s = _G["CharacterBag" .. i .. "Slot"]
    if s then
      HB.Kill(s:GetNormalTexture())
      local icon = _G["CharacterBag" .. i .. "SlotIconTexture"]
      if icon then icon:SetTexCoord(0.12, 0.88, 0.12, 0.88) end
      -- the socket's opening is 0.87 of its size: the socket is that much larger than the slot
      local ring = s:CreateTexture(nil, "OVERLAY")
      ring:SetTexture(HB.MEDIA .. "BagSlot")
      ring:SetPoint("CENTER"); ring:SetSize(s:GetWidth() * 1.15, s:GetHeight() * 1.15)
    end
  end
end

-- the experience bar gets its own wooden rail on the action board
local function XP()
  local bar = MainMenuExpBar
  if not bar then return end
  for i = 0, 3 do HB.Kill(_G["MainMenuXPBarTexture" .. i]) end
  HB.KillByFile(bar, { "ui-mainmenubar", "ui-xp-" })
  bar:SetStatusBarTexture(HB.MEDIA .. "BarFill")
  local board = HearthboundActionBoard
  -- on the board's top plank, above the buttons, so the stance and pet bars keep their place over the board
  local function Place()
    bar:ClearAllPoints()
    if board then
      bar:SetPoint("CENTER", board, "TOP", 0, -7)
      bar:SetSize(math.max(300, board:GetWidth() * 0.72), 3)
    else
      bar:SetPoint("BOTTOM", MainMenuBar, "TOP", 0, 4); bar:SetSize(600, 3)
    end
  end
  Place(); HB.After(1, Place)
  if ReputationWatchBar_Update then hooksecurefunc("ReputationWatchBar_Update", Place) end
  -- the rail: groove x 60-1348 of 1406, y 40-65 of 108 on the picture
  local rail = CreateFrame("Frame", nil, bar)
  rail:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))
  local function Size()
    local w, h = bar:GetWidth() * 1406 / 1288, bar:GetHeight() * 108 / 25
    rail:SetSize(w, h)
    rail:ClearAllPoints(); rail:SetPoint("CENTER", bar, "CENTER", (703 - 704) / 1406 * w, -(54 - 52.5) / 108 * h)
  end
  local l, m, r = HB.Three(rail, "XPBar", 0.06, "BACKGROUND")
  l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMLEFT"); r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT")
  m:SetPoint("TOPLEFT", l, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
  local function Caps() local h = rail:GetHeight(); l:SetWidth(h * 0.06 * 1406 / 108); r:SetWidth(h * 0.06 * 1406 / 108) end
  rail:SetScript("OnSizeChanged", Caps)
  bar:HookScript("OnSizeChanged", Size)
  Size(); Caps()
  -- the bar's own text and rested marker stay readable on wood
  if MainMenuBarExpText then HB.Font(MainMenuBarExpText, 10) end
end

HB.Module("Bars", function()
  Micro()
  BagBar()
  XP()
end)
