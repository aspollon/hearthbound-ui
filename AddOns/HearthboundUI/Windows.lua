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

-- CoA's own windows (gossip, bank, auction house) draw their stone and iron in child frames: those go, buttons,
-- slots, lists and scroll bars stay. The kit's wooden board with brass corners goes behind.
local KEEP = { Button = true, CheckButton = true, EditBox = true, ScrollFrame = true, Slider = true, StatusBar = true,
               Model = true, PlayerModel = true, DressUpModel = true }
local function Strip(f, depth)
  if not f or depth > 3 then return end
  for _, r in ipairs({ f:GetRegions() }) do
    if r:GetObjectType() == "Texture" then
      local file = (r:GetTexture() or ""):lower()
      -- the speaker's face stays; the flight map is filled by the game only after this runs
      if not file:find("portrait", 1, true) and r ~= TaxiMap then HB.Kill(r) end
    end
  end
  for _, c in ipairs({ f:GetChildren() }) do
    if not KEEP[c:GetObjectType()] and not (c.hbArt or c.hbBoard) then Strip(c, depth + 1) end
  end
end

local function Board(frame, out, ink)
  if not frame or frame.hbBoard then return end
  Strip(frame, 0)
  local board = CreateFrame("Frame", nil, frame)
  board:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
  board:SetPoint("TOPLEFT", frame, "TOPLEFT", -out, out)
  board:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", out, -out)
  HB.Nine9(board, "ChatPanelTop", 26, 0.0486, 0.145, "BACKGROUND")
  frame.hbBoard = board
end

-- the gossip window: the quest board's pinned parchment, the same as the quest window
local function Gossip()
  local g = GossipFrame
  if not g or g.hbArt then return end
  Strip(g, 0)
  local art = CreateFrame("Frame", nil, g)
  art:SetFrameLevel(math.max(0, g:GetFrameLevel() - 1))
  art:SetPoint("TOPLEFT", g, "TOPLEFT", -18, 14)
  art:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 14, -16)
  HB.Art(art, "QuestWindow", "BACKGROUND"):SetAllPoints(art)
  g.hbArt = art
end

-- dialogs open in the middle of the screen instead of the stock left-hand slot. The game places panels in
-- FramePositionDelegate before showing them, and again when another panel opens: both are followed.
local CENTRED = { "MerchantFrame", "GossipFrame", "QuestFrame", "BankFrame", "AuctionFrame", "TaxiFrame", "MailFrame",
                  "ClassTrainerFrame", "TradeFrame", "ItemTextFrame", "TabardFrame", "PetStableFrame",
                  "GuildRegistrarFrame", "PetitionFrame", "GuildBankFrame", "BarberShopFrame" }
-- every window the game manages as a panel (character, spellbook, quest log, social, ...) as well; bags are not
-- panels and stay where they are. Each opens in the middle and can be dragged; a dragged window keeps its place
-- until it closes, and the newest window is on top.
local shown = {}   -- whatever else went through ShowUIPanel (CoA's own windows among them)
local SKIP = { WorldMapFrame = true }   -- full screen, protected in a fight: left to the game
local function Names()
  local seen, out = {}, {}
  for n in pairs(SKIP) do seen[n] = true end
  for n in pairs(shown) do if not seen[n] then seen[n] = true; out[#out + 1] = n end end
  for _, n in ipairs(CENTRED) do if not seen[n] then seen[n] = true; out[#out + 1] = n end end
  for n in pairs(UIPanelWindows or {}) do if not seen[n] then seen[n] = true; out[#out + 1] = n end end
  return out
end
local function Place(f)
  if not (f and f.IsShown and f:IsShown()) then return end
  if f == OpenMailFrame and MailFrame and MailFrame:IsShown() then
    -- the opened letter lies beside the mailbox, on top of it, not centred behind it
    f:ClearAllPoints(); f:SetPoint("TOPLEFT", MailFrame, "TOPRIGHT", 40, 0)
    f:SetFrameStrata("HIGH"); f:Raise()
    return
  end
  -- protected panels (the spellbook) can only be moved out of combat
  if f:IsProtected() and InCombatLockdown() then return end
  f:ClearAllPoints()
  local p = f.hbUserPos
  if p then f:SetPoint(p[1], UIParent, p[2], p[3], p[4]); return end
  f:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
  -- the painted piece stands out unevenly (a lid on top, a shelf below): centre the piece, not the bare window
  local a = f.hbArt
  if a and a:GetTop() and f:GetTop() then
    local dx = ((f:GetLeft() - a:GetLeft()) - (a:GetRight() - f:GetRight())) / 2
    local dy = ((a:GetTop() - f:GetTop()) - (f:GetBottom() - a:GetBottom())) / 2
    f:ClearAllPoints(); f:SetPoint("CENTER", UIParent, "CENTER", dx, 30 - dy)
  end
end
local function Centre()
  for _, n in ipairs(Names()) do pcall(Place, _G[n]) end
end
local function Setup(f)
  if not f or f.hbCentred or not f.HookScript then return end
  if f:IsProtected() and InCombatLockdown() then return end
  f.hbCentred = true
  f:SetMovable(true); f:SetClampedToScreen(true); f:SetToplevel(true)
  f:EnableMouse(true); f:RegisterForDrag("LeftButton")
  f:HookScript("OnDragStart", function(self) if not (self:IsProtected() and InCombatLockdown()) then self:StartMoving() end end)
  f:HookScript("OnDragStop", function(self)
    self:StopMovingOrSizing(); self:SetUserPlaced(false)
    local p, _, rp, x, y = self:GetPoint(1)
    self.hbUserPos = { p, rp, x, y }
  end)
  f:HookScript("OnShow", function(self)
    if not (self:IsProtected() and InCombatLockdown()) then self:Raise() end
    pcall(Place, self); HB.After(0, function() pcall(Place, self) end)
  end)
  f:HookScript("OnHide", function(self) self.hbUserPos = nil end)
end
if ShowUIPanel then
  hooksecurefunc("ShowUIPanel", function(f)
    if f and f.GetName and f:GetName() and not f:GetName():find("^ContainerFrame") and not SKIP[f:GetName()] then
      shown[f:GetName()] = true; pcall(Setup, f)
      pcall(Place, f); HB.After(0, function() pcall(Place, f) end)
    end
  end)
end
-- /hbframe names the window under the mouse, for windows that open some other way
SLASH_HBFRAME1 = "/hbframe"
SlashCmdList.HBFRAME = function()
  local f = GetMouseFocus()
  while f and f:GetParent() and f:GetParent() ~= UIParent do f = f:GetParent() end
  DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aHearthbound:|r " .. tostring(f and f:GetName()))
end
local function HookAll()
  for _, name in ipairs(Names()) do pcall(Setup, _G[name]) end
end
if FramePositionDelegate and FramePositionDelegate.UpdateUIPanelPositions then
  hooksecurefunc(FramePositionDelegate, "UpdateUIPanelPositions", function() pcall(Centre) end)
end
if UpdateUIPanelPositions then hooksecurefunc("UpdateUIPanelPositions", function() pcall(Centre) end) end
local centreEv = CreateFrame("Frame")
centreEv:RegisterEvent("PLAYER_LOGIN"); centreEv:RegisterEvent("ADDON_LOADED"); centreEv:RegisterEvent("PLAYER_REGEN_ENABLED")
centreEv:SetScript("OnEvent", function() pcall(HookAll) end)

-- the answer buttons of gossip and quest windows sit side by side, centred, on the board's bottom beam
local ROWS = {
  GossipFrame = { "GossipFrameGreetingGoodbyeButton" },
  QuestFrame = { "QuestFrameAcceptButton", "QuestFrameDeclineButton", "QuestFrameCompleteButton", "QuestFrameGoodbyeButton",
                 "QuestFrameCompleteQuestButton", "QuestFrameCancelButton", "QuestFrameGreetingGoodbyeButton" },
}
local function Row(frame)
  local art, names = frame and frame.hbArt, ROWS[frame and frame:GetName() or ""]
  if not art or not names then return end
  local list, width, gap = {}, 0, 8
  for _, n in ipairs(names) do
    local b = _G[n]
    if b and b:IsVisible() then list[#list + 1] = b; width = width + b:GetWidth() end
  end
  width = width + gap * math.max(0, #list - 1)
  local x = -width / 2
  for _, b in ipairs(list) do
    b:ClearAllPoints(); b:SetPoint("LEFT", art, "BOTTOM", x, art:GetHeight() * 0.04)
    x = x + b:GetWidth() + gap
  end
end
local function Rows()
  for name in pairs(ROWS) do
    local f = _G[name]
    if f and not f.hbRows then
      f.hbRows = true
      local function Later() pcall(Row, f); HB.After(0, function() pcall(Row, f) end) end
      f:HookScript("OnShow", Later)
      for _, panel in ipairs({ "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel", "QuestFrameGreetingPanel", "GossipFrameGreetingPanel" }) do
        local p = _G[panel]
        if p and p:GetParent() == f then p:HookScript("OnShow", Later) end
      end
      for _, n in ipairs(ROWS[name]) do
        local b = _G[n]
        if b then b:HookScript("OnShow", Later); b:HookScript("OnHide", Later) end
      end
    end
  end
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
  if not HB.Owned("Loot") then Skin(LootFrame, "LootWindow", { 2, 2, 40, 6 }) end
  -- the book's scroll bar: no black track, and gone while the text fits on the page
  local sb = _G.ItemTextScrollFrameScrollBar
  if sb and ItemTextScrollFrame then
    local thumb = sb.GetThumbTexture and sb:GetThumbTexture()
    for _, r in ipairs({ sb:GetRegions() }) do
      if r:GetObjectType() == "Texture" and r ~= thumb then HB.Kill(r) end
    end
    for _, r in ipairs({ ItemTextScrollFrame:GetRegions() }) do
      if r:GetObjectType() == "Texture" then HB.Kill(r) end
    end
    local function Fit()
      local range = ItemTextScrollFrame:GetVerticalScrollRange() or 0
      if range < 1 then sb:Hide() else sb:Show() end
    end
    ItemTextScrollFrame:HookScript("OnScrollRangeChanged", Fit)
    ItemTextFrame:HookScript("OnShow", function() HB.After(0, Fit) end)
  end
  -- the item list in the middle of the chest: the stock list starts at a fixed spot for the stock frame
  if LootFrame and LootButton1 and not HB.Owned("Loot") then
    local function CentreLoot()
      local art, name = LootFrame.hbArt, _G.LootButton1NameFrame
      if not (art and art:GetLeft() and LootButton1:GetLeft()) then return end
      local right = name and name:GetRight() or LootButton1:GetRight()
      local wide = right - LootButton1:GetLeft()
      local p, rel, rp, _, y = LootButton1:GetPoint(1)
      local x = (art:GetLeft() - LootFrame:GetLeft()) + (art:GetWidth() - wide) / 2
      LootButton1:ClearAllPoints()
      LootButton1:SetPoint(p or "TOPLEFT", rel or LootFrame, rp or "TOPLEFT", x, y or -68)
    end
    LootFrame:HookScript("OnShow", function() HB.After(0, function() pcall(CentreLoot) end) end)
  end
  if not HB.Owned("QuestDialog") then
    Skin(QuestFrame, "QuestWindow", { -23, 12, -1, 20 }, { "ui-questdetails", "ui-questgreeting", "ui-questframe-" })
  end
  if not HB.Owned("Merchant") then Skin(MerchantFrame, "MerchantWindow", { 0, -50, -46, 25 }) end

  if MerchantItem1 and MerchantFrame.hbArt then
    local p, rel, rp, x, y = MerchantItem1:GetPoint(1)
    if p then MerchantItem1:SetPoint(p, rel, rp, (x or 0) + 56, y) end
  end
  -- the dark name bars ran past the stall's right post: the names stand on the wood, the columns closer together
  for i = 1, MerchantFrame.hbArt and (MERCHANT_ITEMS_PER_PAGE or 10) or 0 do
    HB.Kill(_G["MerchantItem" .. i .. "NameFrame"])
    HB.Kill(_G["MerchantItem" .. i .. "SlotTexture"])
    if i % 2 == 0 and _G["MerchantItem" .. i] then
      local it = _G["MerchantItem" .. i]
      local p, rel, rp, _, y = it:GetPoint(1)
      if p and rel == _G["MerchantItem" .. (i - 1)] then it:SetPoint(p, rel, rp, 0, y) end
    end
  end
  local art = MerchantFrame and MerchantFrame.hbArt
  if art then
    -- a wider stall: room for item names on two lines next to each other
    MerchantFrame:SetWidth(MerchantFrame:GetWidth() + 110)
    -- the goods stand in centred rows under the awning, each as a card: icon, name below it, price below that
    -- (inner panel of the stall picture: x 0.155-0.855, y 0.215-0.875 of the art)
    -- the counter's left end: "Repair Items" over its buttons, CoA's sell-junk box under them, all inside the stall
    local junk
    local function Counter()
      local w, h = art:GetWidth(), art:GetHeight()
      if not w or w <= 0 then return end
      local x, y = w * 0.155 + 6, h * 0.14 + 22
      local all, one = MerchantRepairAllButton, MerchantRepairItemButton
      if all and one then
        local guild = MerchantGuildBankRepairButton and MerchantGuildBankRepairButton:IsShown()
        all:SetPoint("BOTTOMRIGHT", art, "BOTTOMLEFT", x + one:GetWidth() + (guild and 4 or 2) + all:GetWidth(), y)
        if MerchantRepairText then
          MerchantRepairText:ClearAllPoints(); MerchantRepairText:SetPoint("BOTTOMLEFT", one, "TOPLEFT", 0, 3)
        end
      end
      if not junk then
        for _, c in ipairs({ MerchantFrame:GetChildren() }) do
          if c:GetObjectType() == "CheckButton" then junk = c break end
        end
      end
      if junk then
        junk:ClearAllPoints()
        if one and one:IsShown() then junk:SetPoint("TOPLEFT", one, "BOTTOMLEFT", -4, -2)
        else junk:SetPoint("BOTTOMLEFT", art, "BOTTOMLEFT", x - 4, h * 0.14 - 4) end
      end
    end
    local Grid
    if MerchantFrame_UpdateRepairButtons then
      -- the page row moves with the repair buttons: they come and go with the merchant
      hooksecurefunc("MerchantFrame_UpdateRepairButtons", function() pcall(Counter); if Grid then pcall(Grid) end end)
    end
    Grid = function()
      local w, h = art:GetWidth(), art:GetHeight()
      if not w or w <= 0 then return end
      local buyback = MerchantFrame.selectedTab == 2
      local count = buyback and (BUYBACK_ITEMS_PER_PAGE or 12) or (MERCHANT_ITEMS_PER_PAGE or 10)
      local shownCount = 0
      for i = 1, count do local it = _G["MerchantItem" .. i]; if it and it:IsShown() then shownCount = i end end
      local cols = 4
      local x0, x1, y0 = w * 0.155, w * 0.855, h * 0.215
      local cw = (x1 - x0) / cols
      local ch = buyback and (h * 0.66 / 3) or (h * 0.50 / 3)
      for i = 1, count do
        local it = _G["MerchantItem" .. i]
        if it then
          local row, col = math.floor((i - 1) / cols), (i - 1) % cols
          local inRow = math.min(cols, math.max(1, shownCount - row * cols))
          local left = x0 + (x1 - x0 - inRow * cw) / 2
          it:ClearAllPoints(); it:SetSize(cw, ch)
          it:SetPoint("TOP", art, "TOPLEFT", left + (col + 0.5) * cw, -(y0 + row * ch))
          local b, n = _G["MerchantItem" .. i .. "ItemButton"], _G["MerchantItem" .. i .. "Name"]
          local m, a = _G["MerchantItem" .. i .. "MoneyFrame"], _G["MerchantItem" .. i .. "AltCurrencyFrame"]
          if b then b:ClearAllPoints(); b:SetPoint("TOP", it, "TOP", 0, -2) end
          if n then
            n:ClearAllPoints(); n:SetPoint("TOP", b or it, "BOTTOM", 0, -3)
            n:SetWidth(cw - 6); n:SetHeight(26); n:SetJustifyH("CENTER"); n:SetJustifyV("TOP")
          end
          if m then m:ClearAllPoints(); m:SetPoint("TOP", n or it, "BOTTOM", 6, -1) end
          if a then
            a:ClearAllPoints()
            if m and m:IsShown() then a:SetPoint("TOP", m, "BOTTOM", 0, -1) else a:SetPoint("TOP", n or it, "BOTTOM", 6, -1) end
          end
        end
      end
      -- page controls in one centred row above the counter: [<] Prev   Page 1 of 2   Next [>]
      if MerchantPageText then
        -- centred in the room right of the repair buttons, so Prev never lies over them
        local from = w * 0.155
        local one, all = MerchantRepairItemButton, MerchantRepairAllButton
        if one and one:IsShown() then
          from = from + 6 + one:GetWidth() + 2 + (all and all:IsShown() and all:GetWidth() or 0)
          if MerchantGuildBankRepairButton and MerchantGuildBankRepairButton:IsShown() then
            from = from + 4 + MerchantGuildBankRepairButton:GetWidth()
          end
          if MerchantRepairText then from = math.max(from, w * 0.155 + 6 + MerchantRepairText:GetStringWidth()) end
          from = from + 8
        end
        MerchantPageText:ClearAllPoints()
        MerchantPageText:SetPoint("BOTTOM", art, "BOTTOMLEFT", (from + w * 0.855) / 2, h * 0.14 + 52)
        local function Label(btn)
          for _, r in ipairs({ btn:GetRegions() }) do
            if r:GetObjectType() == "FontString" and (r:GetText() or "") ~= "" then return r:GetStringWidth() end
          end
          return 0
        end
        if MerchantPrevPageButton then
          MerchantPrevPageButton:ClearAllPoints()
          MerchantPrevPageButton:SetPoint("RIGHT", MerchantPageText, "LEFT", -(Label(MerchantPrevPageButton) + 14), 0)
        end
        if MerchantNextPageButton then
          MerchantNextPageButton:ClearAllPoints()
          MerchantNextPageButton:SetPoint("LEFT", MerchantPageText, "RIGHT", Label(MerchantNextPageButton) + 14, 0)
        end
      end
      -- the slot for the last thing sold: centred on the counter
      if MerchantBuyBackItem then
        MerchantBuyBackItem:ClearAllPoints()
        -- the frame starts at its item button, whose middle goes on the counter's middle
        local bw = MerchantBuyBackItemItemButton and MerchantBuyBackItemItemButton:GetWidth() or 37
        MerchantBuyBackItem:SetPoint("BOTTOMLEFT", art, "BOTTOMLEFT", w * 0.53 - bw / 2, h * 0.14 + 8)
      end
      Counter()
    end
    for _, fn in ipairs({ "MerchantFrame_UpdateMerchantInfo", "MerchantFrame_UpdateBuybackInfo", "MerchantFrame_Update" }) do
      if _G[fn] then hooksecurefunc(fn, function() pcall(Grid) end) end
    end
    art:HookScript("OnSizeChanged", function() pcall(Grid) end)
    HB.After(1, function() pcall(Grid) end)
    -- the stall's own furniture: the name on the awning, the tabs under the counter, no grey slot bars
    local function Fit()
      local h = art:GetHeight()
      if MerchantNameText then
        MerchantNameText:ClearAllPoints(); MerchantNameText:SetPoint("CENTER", art, "TOP", 0, -h * 0.135)
        HB.Font(MerchantNameText, 16)
      end
      if MerchantFrameTab1 then
        MerchantFrameTab1:ClearAllPoints(); MerchantFrameTab1:SetPoint("TOPRIGHT", art, "BOTTOM", 0, 12)
      end
    end
    Fit(); HB.After(1, Fit)
    for i = 1, BUYBACK_ITEMS_PER_PAGE or 12 do
      HB.Kill(_G["MerchantItem" .. i .. "NameFrame"]); HB.Kill(_G["MerchantItem" .. i .. "SlotTexture"])
    end
    HB.Kill(MerchantBuyBackItemNameFrame); HB.Kill(MerchantBuyBackItemSlotTexture)
  end
  if not HB.Owned("QuestDialog") then Gossip(); pcall(Rows) end
  -- kit part 4: each window gets its own painted piece. The piece's inner panel (fractions of the picture) is laid
  -- over the window's visible area (insets from its edges); beams, lids and crowns stand out around it.
  local STD = { 14, 12, 34, 76 } -- the stock 384x512 panels
  local IN = {
    MailWindow = { 0.17, 0.38, 0.83, 0.88 }, LetterSheet = { 0.05, 0.12, 0.95, 0.97 }, BankWindow = { 0.13, 0.27, 0.87, 0.80 },
    AuctionWindow = { 0.07, 0.17, 0.93, 0.75 }, TrainerWindow = { 0.20, 0.32, 0.80, 0.85 }, TaxiFrame = { 0.11, 0.14, 0.89, 0.88 },
    GameMenuPost = { 0.12, 0.38, 0.88, 0.90 }, LFGWindow = { 0.17, 0.27, 0.83, 0.87 }, RosterWindow = { 0.12, 0.19, 0.88, 0.83 },
    TalentWindow = { 0.08, 0.12, 0.92, 0.90 }, AchievementWindow = { 0.12, 0.33, 0.88, 0.86 }, PlainWindow = { 0.10, 0.15, 0.90, 0.85 },
    RollTray = { 0.10, 0.20, 0.90, 0.80 },
  }
  local PICS = {
    { "MailFrame", "MailWindow", { 16, 37, 24, 51 } }, { "OpenMailFrame", "LetterSheet", STD }, { "TaxiFrame", "TaxiFrame", STD },
    { "BankFrame", "BankWindow", STD }, { "GameMenuFrame", "GameMenuPost", { 0, 0, 0, 0 } },
    { "FriendsFrame", "RosterWindow", STD }, { "LFDParentFrame", "LFGWindow", STD }, { "PVPParentFrame", "LFGWindow", STD },
    { "GroupLootFrame1", "RollTray", { 0, 0, 0, 0 } }, { "GroupLootFrame2", "RollTray", { 0, 0, 0, 0 } },
    { "GroupLootFrame3", "RollTray", { 0, 0, 0, 0 } }, { "GroupLootFrame4", "RollTray", { 0, 0, 0, 0 } },
    { "DressUpFrame", "PlainWindow", STD }, { "TabardFrame", "PlainWindow", STD }, { "ItemTextFrame", "PlainWindow", STD },
    { "PetitionFrame", "PlainWindow", STD }, { "GuildRegistrarFrame", "PlainWindow", STD },
    -- load on demand
    { "ClassTrainerFrame", "TrainerWindow", STD, "Blizzard_TrainerUI" },
    { "PlayerTalentFrame", "TalentWindow", STD, "Blizzard_TalentUI" },
    { "AchievementFrame", "AchievementWindow", { 0, 0, 0, 0 }, "Blizzard_AchievementUI" },
    { "InspectFrame", "PlainWindow", STD, "Blizzard_InspectUI" },
  }
  local TIDY = {}
  -- light game colours vanish on parchment: each keeps its meaning in a darker ink
  local function Ink(fs)
    if not fs or not fs.GetTextColor then return end
    fs:SetShadowOffset(0, 0)
    local r, g, b = fs:GetTextColor()
    if g > r + 0.15 and g > b then fs:SetTextColor(0.10, 0.42, 0.08)          -- available
    elseif r > 0.7 and g < 0.4 then fs:SetTextColor(0.62, 0.10, 0.08)         -- not yet
    elseif r > 0.8 and g > 0.6 and b < 0.3 then fs:SetTextColor(0.45, 0.28, 0.05) -- headings
    else fs:SetTextColor(0.24, 0.17, 0.10) end                                 -- plain and used
  end
  local function Tracks(sf)
    if not sf then return end
    for _, g in ipairs({ sf:GetRegions() }) do if g:GetObjectType() == "Texture" then g:SetAlpha(0) end end
  end
  function HB.TrainerInk()
    if not ClassTrainerFrame or ClassTrainerFrame.hbInk then return end
    ClassTrainerFrame.hbInk = true
    Tracks(ClassTrainerListScrollFrame); Tracks(ClassTrainerDetailScrollFrame)
    local function Paint()
      for _, n in ipairs({ "ClassTrainerGreetingText", "ClassTrainerSkillDescription", "ClassTrainerSkillRequirements",
                           "ClassTrainerCostLabel", "ClassTrainerSkillName" }) do
        local fs = _G[n]
        if fs then fs:SetShadowOffset(0, 0); fs:SetTextColor(n == "ClassTrainerSkillName" and 0.45 or 0.24, n == "ClassTrainerSkillName" and 0.28 or 0.17,
                                   n == "ClassTrainerSkillName" and 0.05 or 0.10) end
      end
      for i = 1, (CLASS_TRAINER_SKILLS_DISPLAYED or 11) do
        local b = _G["ClassTrainerSkill" .. i]
        if b then Ink(b:GetFontString()); Ink(_G["ClassTrainerSkill" .. i .. "SubText"]) end
      end
    end
    if ClassTrainerFrame_Update then hooksecurefunc("ClassTrainerFrame_Update", function() pcall(Paint) end) end
    if ClassTrainer_SetSelection then hooksecurefunc("ClassTrainer_SetSelection", function() pcall(Paint) end) end
    pcall(Paint)
  end
  local function Lay(f)
    local e, art = f.hbPic, f.hbArt
    local w, h = f:GetWidth(), f:GetHeight()
    if not (e and art) or w < 10 or h < 10 then return end
    local i, c = IN[e[2]], e[3]
    local cw, ch = w - c[1] - c[3], h - c[2] - c[4]
    local aw, ah = cw / (i[3] - i[1]), ch / (i[4] - i[2])
    art:ClearAllPoints()
    art:SetPoint("TOPLEFT", f, "TOPLEFT", c[1] - i[1] * aw, -c[2] + i[2] * ah)
    art:SetSize(aw, ah)
    if TIDY[e[1]] then
      local ok, err = pcall(TIDY[e[1]], f, art, aw, ah)
      if not ok and not f.hbErr then f.hbErr = true; print("|cffff8800Hearthbound|r " .. e[1] .. ": " .. tostring(err)) end
    end
  end
  -- a row of controls moved as one so it sits centred under `on`; only members anchored outside the row move
  local function CentreRow(list, on)
    local l, r, set = math.huge, -math.huge, {}
    for _, b in ipairs(list) do if b and b:IsShown() then set[b] = true end end
    for b in pairs(set) do
      if b:GetLeft() then l = math.min(l, b:GetLeft()); r = math.max(r, b:GetRight()) end
      for _, g in ipairs({ b:GetRegions() }) do
        if g:GetObjectType() == "FontString" and g:IsShown() and g:GetLeft() and (g:GetText() or "") ~= "" then
          l = math.min(l, g:GetLeft()); r = math.max(r, g:GetRight())
        end
      end
    end
    if l == math.huge or not on:GetCenter() then return end
    local d = on:GetCenter() - (l + r) / 2
    if math.abs(d) < 1 then return end
    for b in pairs(set) do
      local pt, rel, rp, x, y = b:GetPoint(1)
      if pt and not set[rel] then b:SetPoint(pt, rel, rp, (x or 0) + d, y or 0) end
    end
  end
  -- buttons in one centred row, left to right, at the height the first one had
  local function Row(on, list, gap)
    local shown, w = {}, 0
    for _, b in ipairs(list) do if b and b:IsShown() then shown[#shown + 1] = b; w = w + b:GetWidth() end end
    if #shown == 0 or not shown[1]:GetBottom() or not on:GetBottom() then return end
    local y = list[#list]:GetBottom() - on:GetBottom()
    w = w + gap * (#shown - 1)
    for i, b in ipairs(shown) do
      b:ClearAllPoints()
      if i == 1 then b:SetPoint("BOTTOMLEFT", on, "BOTTOM", -w / 2, y)
      else b:SetPoint("LEFT", shown[i - 1], "RIGHT", gap, 0) end
    end
  end
  local function Rows(row, on) -- the buttons of `on` sitting level with `row`
    local out, y = {}, select(2, row:GetCenter())
    for _, c in ipairs({ on:GetChildren() }) do
      local cy = c:IsShown() and c:GetObjectType() == "Button" and select(2, c:GetCenter())
      if cy and y and math.abs(cy - y) < 14 then out[#out + 1] = c end
    end
    return out
  end
  TIDY.BankFrame = function(f, art, aw, ah)
    -- the banker's name and "Item Slots" go; gold and the purchase button sit in the plaque, the cost centred
    for _, g in ipairs({ f:GetRegions() }) do
      local t = g:GetObjectType() == "FontString" and g:GetText()
      if t and (t == (UnitName("npc") or "") or t == ITEMSLOTTEXT or g == BankFrameTitleText) then HB.Kill(g) end
    end
    local plaque = f.hbPlaque or CreateFrame("Frame", nil, art)
    f.hbPlaque = plaque
    plaque:ClearAllPoints(); plaque:SetSize(aw * 0.6, ah * 0.09)
    plaque:SetPoint("CENTER", art, "TOPLEFT", aw * 0.5, -ah * 0.885)
    local buy, gold = BankFramePurchaseButton, BankFrameMoneyFrame
    if gold then
      gold:ClearAllPoints()
      if buy and buy:IsVisible() then
        gold:SetPoint("RIGHT", plaque, "CENTER", -8, 0)
        buy:ClearAllPoints(); buy:SetPoint("LEFT", plaque, "CENTER", 8, 0)
      else
        gold:SetPoint("CENTER", plaque, "CENTER", (gold:GetWidth() or 0) / 2 - 6, 0)
      end
    end
    local info = BankFramePurchaseInfo
    if info then
      for _, g in ipairs({ info:GetRegions() }) do
        if g:GetObjectType() == "FontString" and (g:GetText() or ""):find("?", 1, true) then
          g:ClearAllPoints(); g:SetPoint("TOP", info, "TOP", 0, 0); g:SetJustifyH("CENTER")
        end
      end
      local cost = BankFrameDetailMoneyFrame
      local label
      for _, g in ipairs({ info:GetRegions() }) do
        if g:GetObjectType() == "FontString" and not (g:GetText() or ""):find("?", 1, true) and (g:GetText() or "") ~= "" then label = g end
      end
      if cost and label then
        local w = label:GetStringWidth() + 6 + (cost:GetWidth() or 0)
        label:ClearAllPoints(); label:SetPoint("LEFT", info, "TOP", -w / 2, -34)
        cost:ClearAllPoints(); cost:SetPoint("LEFT", label, "RIGHT", 6, 0)
      end
    end
  end
  -- buttons in a centred row around a point of the painted piece
  local function RowAt(list, art, fx, fy, gap)
    local shown, w = {}, 0
    for _, b in ipairs(list) do if b and b:IsShown() then shown[#shown + 1] = b; w = w + b:GetWidth() end end
    w = w + gap * math.max(0, #shown - 1)
    for i, b in ipairs(shown) do
      b:ClearAllPoints()
      if i == 1 then b:SetPoint("LEFT", art, "TOPLEFT", art:GetWidth() * fx - w / 2, -art:GetHeight() * fy)
      else b:SetPoint("LEFT", shown[i - 1], "RIGHT", gap, 0) end
    end
  end
  TIDY.AuctionFrame = function(f, art)
    -- Browse / Bids / Auctions in the name plaque on top; the action buttons stand on the shelf
    RowAt({ AuctionFrameTab1, AuctionFrameTab2, AuctionFrameTab3 }, art, 0.5, 0.115, 6)
    RowAt({ BrowseBidButton, BrowseBuyoutButton, BrowseCloseButton }, art, 0.5, 0.805, 6)
    RowAt({ BidBidButton, BidBuyoutButton, BidCloseButton }, art, 0.5, 0.805, 6)
    RowAt({ AuctionsCreateAuctionButton, AuctionsCancelAuctionButton, AuctionsCloseButton }, art, 0.5, 0.805, 6)
  end
  TIDY.MailFrame = function(f)
    HB.After(0, function()
      local ok, err = pcall(function()
        local on = f.hbArt or f
        local down = InboxPrevPageButton and Rows(InboxPrevPageButton, InboxFrame or f) or {}
        down[#down + 1] = MailFrameTab1; down[#down + 1] = MailFrameTab2
        local set = {}
        for _, b in ipairs(down) do if b then set[b] = true end end
        for b in pairs(set) do
          local pt, rel, rp, x, y = b:GetPoint(1)
          if pt and not b.hbDown and not set[rel] then b:SetPoint(pt, rel, rp, x, (y or 0) - 25) end
          b.hbDown = true
        end
        if InboxPrevPageButton then CentreRow(Rows(InboxPrevPageButton, InboxFrame or f), on) end
        CentreRow({ MailFrameTab1, MailFrameTab2 }, on)
      end)
      if not ok then print("|cffff8800Hearthbound|r mail rows: " .. tostring(err)) end
    end)
  end
  TIDY.OpenMailFrame = function(f)
    -- the coloured stationery goes: the letter is the paper now, with dark ink on it
    HB.Kill(OpenStationeryBackgroundLeft); HB.Kill(OpenStationeryBackgroundRight)
    if OpenMailBodyText then OpenMailBodyText:SetTextColor(0.20, 0.12, 0.05) end
    -- Report Spam joins Reply, Delete and Close in one centred row
    Row(f, { OpenMailReportSpamButton, OpenMailReplyButton, OpenMailDeleteButton, OpenMailCancelButton }, 4)
  end

  local function Pic(e)
    local f = _G[e[1]]
    if not f or f.hbArt or f.hbBoard then return end
    Strip(f, 0)
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    HB.Art(art, e[2], "BACKGROUND"):SetAllPoints(art)
    f.hbArt, f.hbPic = art, e
    Lay(f)
    f:HookScript("OnShow", Lay); f:HookScript("OnSizeChanged", Lay)
  end
  for _, e in ipairs(PICS) do pcall(Pic, e) end
  if OpenMailFrame then OpenMailFrame:HookScript("OnShow", function(self) pcall(Place, self) end) end
  -- the game refills these on every change: tidy again afterwards
  if UpdateBagSlotStatus then hooksecurefunc("UpdateBagSlotStatus", function() pcall(Lay, BankFrame) end) end
  if OpenMail_Update then hooksecurefunc("OpenMail_Update", function() pcall(Lay, OpenMailFrame) end) end
  if InboxFrame_Update then hooksecurefunc("InboxFrame_Update", function() pcall(Lay, MailFrame) end) end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("ADDON_LOADED")
  ev:SetScript("OnEvent", function(_, _, name)
    for _, e in ipairs(PICS) do if e[4] == name then pcall(Pic, e) end end
    if name == "Blizzard_AuctionUI" and AuctionFrame then pcall(Board, AuctionFrame, 10) end
    if name == "Blizzard_TrainerUI" then pcall(HB.TrainerInk) end
    if false then
      hooksecurefunc("AuctionFrameTab_OnClick", function() pcall(Lay, AuctionFrame) end)
    end
  end)
  Popups()
end)
