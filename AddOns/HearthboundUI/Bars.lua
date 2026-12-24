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

-- buttons other add-ons (CoA among them) put in the menu row: their own picture on a plain wooden tile
-- their pictures are stock micro-button tabs (32x64, emblem in x 6-26, y 31-56): the emblem alone goes on the tile
local EMBLEM = { 0.17, 0.83, 0.47, 0.89 }
-- CoA's and Hearth & Home's own buttons have painted Hearthbound tiles, found by their picture's name
local OWN = { { "ascension", "Micro_Ascension" }, { "trial", "Micro_Trials" }, { "challenge", "Micro_Trials" },
              { "neighborhood", "Micro_Neighborhood" }, { "housing", "Micro_Neighborhood" } }
local function Extra(btn)
  if btn.hbTile then return end
  btn.hbTile = true
  local n = btn:GetNormalTexture()
  local file = ((n and n:GetTexture()) or "") .. " " .. (btn:GetName() or "")
  file = file:lower()
  for _, o in ipairs(OWN) do
    if file:find(o[1], 1, true) then
      local ok = pcall(Tile, btn, o[2])
      if ok then return end
    end
  end
  local w = btn:GetWidth() + 2
  local base = btn:CreateTexture(nil, "BACKGROUND")
  base:SetTexture(HB.MEDIA .. "Slot"); base:SetPoint("BOTTOM", btn, "BOTTOM", 0, 1); base:SetSize(w, w)
  for _, t in ipairs({ btn:GetNormalTexture(), btn:GetPushedTexture(), btn:GetDisabledTexture() }) do
    if t then
      t:ClearAllPoints(); t:SetPoint("CENTER", base, "CENTER"); t:SetSize(w * 0.8, w * 0.8)
      t:SetTexCoord(EMBLEM[1], EMBLEM[2], EMBLEM[3], EMBLEM[4]); t.SetTexCoord = function() end
    end
  end
  btn:SetHighlightTexture(HB.MEDIA .. "SlotHighlight")
  local h = btn:GetHighlightTexture()
  h:ClearAllPoints(); h:SetAllPoints(base); h:SetTexCoord(0, 1, 0, 1); h:SetBlendMode("ADD"); h:SetAlpha(0.35)
end

local function Micro()
  for name, key in pairs(MICRO) do
    local b = _G[name]
    if b then pcall(Tile, b, "Micro_" .. key) end
  end
  HB.Kill(MicroButtonPortrait)
  for _, parent in ipairs({ MainMenuBarArtFrame, MainMenuBar }) do
    for _, c in ipairs({ parent:GetChildren() }) do
      local n = c:GetName()
      if n and n:find("MicroButton$") and not MICRO[n] and c.GetNormalTexture then pcall(Extra, c) end
    end
  end
  -- a menu button the game cannot use yet (low level, no battleground) is greyed, not see-through
  for name in pairs(MICRO) do
    local b = _G[name]
    if b and not b.hbAlpha then b.hbAlpha = true; hooksecurefunc(b, "Disable", function(self) self:SetAlpha(1) end) end
  end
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
  -- an empty bag slot shows the bare socket, not the game's black bag silhouette
  local function Empty()
    for i = 0, 3 do
      local s, icon = _G["CharacterBag" .. i .. "Slot"], _G["CharacterBag" .. i .. "SlotIconTexture"]
      if s and icon then icon:SetAlpha(GetInventoryItemTexture("player", s:GetID()) and 1 or 0) end
    end
  end
  Empty()
  local watch = CreateFrame("Frame")
  watch:RegisterEvent("BAG_UPDATE"); watch:RegisterEvent("UNIT_INVENTORY_CHANGED"); watch:RegisterEvent("PLAYER_ENTERING_WORLD")
  watch:SetScript("OnEvent", Empty)
  -- the key ring: a menu tile with a key, the size of its neighbours, instead of the stock leather tab
  local kr = KeyRingButton
  if kr then
    HB.KillRegions(kr)
    local side = (HelpMicroButton and HelpMicroButton:GetWidth() + 2) or 30
    kr:SetSize(side, side)
    -- the key ring belongs with the bags: just left of the leftmost bag slot
    local placing
    local function Place()
      local first = CharacterBag3Slot or MainMenuBarBackpackButton
      if not first or placing then return end
      placing = true
      kr:ClearAllPoints(); kr:SetPoint("BOTTOMRIGHT", first, "BOTTOMLEFT", -3, 0)
      -- level with the menu tiles to its left: they sit 1 px above the foot of their tall tabs
      local h = HelpMicroButton
      local hb, kb = h and h:GetBottom(), kr:GetBottom()
      if hb and kb then
        kr:SetPoint("BOTTOMRIGHT", first, "BOTTOMLEFT", -3, hb * h:GetEffectiveScale() / kr:GetEffectiveScale() + 1 - kb)
      end
      placing = false
    end
    -- whoever moves the key ring afterwards (the vehicle bar's way back, the game's own bar layout): put it back
    hooksecurefunc(kr, "SetPoint", function() if not placing then HB.After(0, Place) end end)
    Place(); HB.After(2, Place)
    -- leaving a vehicle (a ship's helm) restores the stock bar layout: put the key ring back after it
    local again = CreateFrame("Frame")
    again:RegisterEvent("UNIT_EXITED_VEHICLE"); again:RegisterEvent("PLAYER_ENTERING_WORLD")
    again:SetScript("OnEvent", function(_, _, unit) if not unit or unit == "player" then HB.After(0.5, Place) end end)
    if MainMenuBar_ToPlayerArt then hooksecurefunc("MainMenuBar_ToPlayerArt", function() HB.After(0.2, Place) end) end
    if VehicleMenuBar_MoveMicroButtons then hooksecurefunc("VehicleMenuBar_MoveMicroButtons", function() HB.After(0.2, Place) end) end
    -- the painted key-ring tile of the kit
    local key = kr:CreateTexture(nil, "ARTWORK")
    key:SetTexture(HB.MEDIA .. "Micro_KeyRing")
    key:SetAllPoints(kr)
    kr:SetHighlightTexture(HB.MEDIA .. "SlotHighlight")
    kr:GetHighlightTexture():SetAllPoints(kr); kr:GetHighlightTexture():SetBlendMode("ADD"); kr:GetHighlightTexture():SetAlpha(0.35)
    for _, k in ipairs({ "SetNormalTexture", "SetPushedTexture", "SetHighlightTexture" }) do kr[k] = function() end end
  end
end

-- In a vehicle the game stacks the menu buttons in two rows in its bar's box; CoA has more of them than the box was
-- made for, so the longer row ran onto the leave button. Lay them out as an even grid inside the box instead, and
-- give every button its own anchors back when the vehicle bar goes away.
local function MicroButtons()
  local first = CharacterMicroButton
  if not first then return end
  local saved
  -- The way back from a vehicle puts the first tile of each row at the stock strip's spot, not CoA's, so the whole
  -- strip slid against the key ring and bags. Remember where they sat outside a vehicle and put them back there.
  local home = {}
  local function Remember()
    if VehicleMenuBar and VehicleMenuBar:IsShown() then return end
    for _, b in ipairs({ CharacterMicroButton, SocialsMicroButton }) do
      if b then
        local points = {}
        for i = 1, b:GetNumPoints() do points[i] = { b:GetPoint(i) } end
        home[b] = points
      end
    end
  end
  Remember(); HB.After(2, Remember)
  local function Buttons()
    local list = {}
    for _, b in ipairs({ first:GetParent():GetChildren() }) do
      local n = b:GetName()
      if n and n:match("MicroButton$") and b:IsShown() and b:GetLeft() then list[#list + 1] = b end
    end
    return list
  end
  local function Restore()
    for b, points in pairs(saved or {}) do
      b:SetScale(1)
      if not home[b] then
        b:ClearAllPoints()
        for _, p in ipairs(points) do b:SetPoint(unpack(p)) end
      end
    end
    saved = nil
    for b, points in pairs(home) do
      b:ClearAllPoints()
      for _, p in ipairs(points) do b:SetPoint(unpack(p)) end
    end
  end
  local function Fit()
    local leave = VehicleMenuBarLeaveButton
    if not (VehicleMenuBar and VehicleMenuBar:IsShown() and leave and leave:IsShown() and leave:GetLeft()) then
      Restore()
      return
    end
    if saved then return end
    local list = Buttons()
    if #list < 2 then return end
    saved = {}
    for _, b in ipairs(list) do
      local points = {}
      for i = 1, b:GetNumPoints() do points[i] = { b:GetPoint(i) } end
      saved[b] = points
    end
    -- reading order: top row first, then left to right
    table.sort(list, function(x, y)
      local tx, ty = x:GetTop(), y:GetTop()
      if math.abs(tx - ty) > 4 then return tx > ty end
      return x:GetLeft() < y:GetLeft()
    end)
    local es = UIParent:GetEffectiveScale()
    local function abs(b, v) return v * b:GetEffectiveScale() / es end
    local left, top, bottom = math.huge, -math.huge, math.huge  -- top: only to sort out the rows
    for _, b in ipairs(list) do
      left = math.min(left, abs(b, b:GetLeft())); top = math.max(top, abs(b, b:GetTop())); bottom = math.min(bottom, abs(b, b:GetBottom()))
    end
    local right = abs(leave, leave:GetLeft()) - 6
    local w, h = abs(first, first:GetWidth()), abs(first, first:GetHeight())
    local cols = math.ceil(#list / 2)
    local cell = (right - left) / cols
    local scale = math.min(1, cell / (w * 0.88))  -- the tiles overlap a little, as on the stock strip
    -- the tiles' art sits at the foot of their tall frames: keep each row's foot where the game had it
    local feet = { abs(list[1], list[1]:GetBottom()), bottom }
    local lift = (feet[1] - feet[2]) * (1 - scale) / 2  -- shrunken rows close up around the box's middle
    for i, b in ipairs(list) do
      local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
      local x = left + col * cell + (cell - w * scale) / 2
      local y = feet[row + 1] + (row == 0 and -lift or lift)
      b:SetScale(scale)
      b:ClearAllPoints()
      b:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end
  end
  if VehicleMenuBar_MoveMicroButtons then
    hooksecurefunc("VehicleMenuBar_MoveMicroButtons", function(skin)
      if skin then HB.After(0.1, Fit) else Restore() end
    end)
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
      -- in the gap between the board and the extra bottom bars, which move up by RAISE to make room
      bar:SetPoint("CENTER", board, "TOP", 0, 4)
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

-- the extra bottom bars and everything the game stacks above them (stance, pet, possess bars, chat) go up by this
local RAISE = 18
local function Bars()
  local board, b1 = HearthboundActionBoard, ActionButton1
  if InCombatLockdown() or not board or not b1 or not MultiBarBottomLeft then return end
  -- explicit anchors: the bars' own XML anchors sit on the old stone bar's height
  local y = (board:GetTop() or 0) - (b1:GetTop() or 0) + RAISE - 1
  MultiBarBottomLeft:ClearAllPoints()
  MultiBarBottomLeft:SetPoint("BOTTOMLEFT", b1, "TOPLEFT", 0, y)
  if MultiBarBottomRight then
    MultiBarBottomRight:ClearAllPoints()
    MultiBarBottomRight:SetPoint("BOTTOMLEFT", MultiBarBottomLeft, "BOTTOMRIGHT", 6, 0)
  end
end

-- The game's frame manager places the cast bar, pet and stance bars, chat and bags above the bottom bars. Its table
-- is never written to: a value an addon wrote taints the manager, and in combat it may then not move protected bars
-- ("prevented the call of VoiceChatTalkers:SetPoint()"). Instead its result is lifted right after it ran.
HB.Raise = HB.Raise or {}   -- more height for one managed frame (the chat's input strip)
local PROTECTED_VARS = { PETACTIONBAR_YPOS = true, MULTICASTACTIONBAR_YPOS = true }   -- read by the pet and totem bars
local lifted, liftedVar = setmetatable({}, { __mode = "k" }), {}
local function Reposition()
  local left = MultiBarBottomLeft and MultiBarBottomLeft:IsShown()
  local right = MultiBarBottomRight and MultiBarBottomRight:IsShown()
  for name, t in pairs(UIPARENT_MANAGED_FRAME_POSITIONS or {}) do
    if type(t) == "table" then
      -- as much as the manager adds per bottom bar shown, RAISE more for each
      local lift = HB.Raise[name] or 0
      if left and type(t.bottomLeft) == "number" and t.bottomLeft ~= 0 then lift = lift + RAISE end
      if right and type(t.bottomRight) == "number" and t.bottomRight ~= 0 then lift = lift + RAISE end
      if (left or right) and type(t.bottomEither) == "number" and t.bottomEither ~= 0 then lift = lift + RAISE end
      if lift ~= 0 then
        if t.isVar then
          local v = _G[name]
          if t.isVar == "yAxis" and not PROTECTED_VARS[name] and type(v) == "number" and v ~= liftedVar[name] then
            liftedVar[name] = v + lift
            _G[name] = v + lift
          end
        else
          local f = _G[name]
          if f and f.GetNumPoints and f:GetNumPoints() > 0 and not (InCombatLockdown() and f:IsProtected()) then
            local pt, rel, rp, x, y = f:GetPoint(1)
            if y and y ~= lifted[f] then
              f:SetPoint(pt, rel, rp, x, y + lift)
              lifted[f] = y + lift
            end
          end
        end
      end
    end
  end
end
HB.Reposition = Reposition

-- The manager runs in a fight too (a pet comes or goes) and puts the bottom bars, the stance, totem and possess bars
-- and the chat back on the stock spots; protected frames may not be lifted again until the fight ends. Once in place
-- out of combat they leave the manager (removing an entry, unlike changing it, taints nothing) and stay put.
local FROZEN = { "MultiBarBottomLeft", "MultiBarRight", "ChatFrame1", "ChatFrame2", "ShapeshiftBarFrame",
                 "PossessBarFrame", "MultiCastActionBarFrame" }
local function Freeze()
  if InCombatLockdown() or not UIPARENT_MANAGED_FRAME_POSITIONS then return end
  for _, n in ipairs(FROZEN) do
    if UIPARENT_MANAGED_FRAME_POSITIONS[n] and _G[n] and _G[n]:GetNumPoints() > 0 then UIPARENT_MANAGED_FRAME_POSITIONS[n] = nil end
  end
end

-- The pet bar hangs from the main bar at a height the game keeps in a variable; a variable written by an add-on would
-- block the bar's own moves in a fight. Its buttons sit inside it at a fixed spot the game never touches again: they
-- move up instead, once, out of combat.
local function PetLift()
  if InCombatLockdown() or not PetActionButton1 or not PetActionBarFrame then return end
  local lift = (MultiBarBottomLeft and MultiBarBottomLeft:IsShown()) and RAISE or 0
  PetActionButton1:ClearAllPoints()
  PetActionButton1:SetPoint("BOTTOMLEFT", PetActionBarFrame, "BOTTOMLEFT", 36, 2 + lift)
end

local function Lift()
  pcall(Bars)
  if UIParent_ManageFramePositions then hooksecurefunc("UIParent_ManageFramePositions", function() pcall(Reposition) end) end
  if UIParent_ManageFramePositions then pcall(UIParent_ManageFramePositions) end
  -- the game and CoA re-anchor the bars now and then (vehicles, bar options): put them back afterwards
  if UIParent_ManageFramePositions then hooksecurefunc("UIParent_ManageFramePositions", function() pcall(Bars) end) end
  if MultiActionBar_Update then hooksecurefunc("MultiActionBar_Update", function() pcall(Bars) end) end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_REGEN_ENABLED"); ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  -- after a fight, protected bars the manager moved meanwhile get their lift too
  ev:SetScript("OnEvent", function() HB.After(0.5, function() pcall(Bars); pcall(Reposition); pcall(PetLift) end) end)
  HB.After(2, function() pcall(Bars); pcall(UIParent_ManageFramePositions); pcall(Freeze); pcall(PetLift) end)
end

HB.Module("Bars", function()
  pcall(Lift)
  Micro()
  BagBar()
  MicroButtons()
  XP()
end)
