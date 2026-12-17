-- Chat: the main chat window sits on the kit's chat board (nine pieces, corners keep their brass) with its input
-- strip below; the tabs are the kit's wooden plaques.
local HB = HearthboundUI

local function Nine(owner, file, edge)
  local c = 0.18
  local uv = {
    TL = { 0, c, 0, c * 2 }, T = { c, 1 - c, 0, c * 2 }, TR = { 1 - c, 1, 0, c * 2 },
    L = { 0, c, c * 2, 1 - c * 2 }, M = { c, 1 - c, c * 2, 1 - c * 2 }, R = { 1 - c, 1, c * 2, 1 - c * 2 },
    BL = { 0, c, 1 - c * 2, 1 }, B = { c, 1 - c, 1 - c * 2, 1 }, BR = { 1 - c, 1, 1 - c * 2, 1 },
  }
  local p = {}
  for k, t in pairs(uv) do
    p[k] = owner:CreateTexture(nil, "BACKGROUND")
    p[k]:SetTexture(HB.MEDIA .. file)
    p[k]:SetTexCoord(t[1], t[2], t[3], t[4])
  end
  p.TL:SetPoint("TOPLEFT"); p.TL:SetSize(edge, edge)
  p.TR:SetPoint("TOPRIGHT"); p.TR:SetSize(edge, edge)
  p.BL:SetPoint("BOTTOMLEFT"); p.BL:SetSize(edge, edge)
  p.BR:SetPoint("BOTTOMRIGHT"); p.BR:SetSize(edge, edge)
  p.T:SetPoint("TOPLEFT", p.TL, "TOPRIGHT"); p.T:SetPoint("BOTTOMRIGHT", p.TR, "BOTTOMLEFT")
  p.B:SetPoint("TOPLEFT", p.BL, "TOPRIGHT"); p.B:SetPoint("BOTTOMRIGHT", p.BR, "BOTTOMLEFT")
  p.L:SetPoint("TOPLEFT", p.TL, "BOTTOMLEFT"); p.L:SetPoint("BOTTOMRIGHT", p.BL, "TOPRIGHT")
  p.R:SetPoint("TOPLEFT", p.TR, "BOTTOMLEFT"); p.R:SetPoint("BOTTOMRIGHT", p.BR, "TOPRIGHT")
  p.M:SetPoint("TOPLEFT", p.TL, "BOTTOMRIGHT"); p.M:SetPoint("BOTTOMRIGHT", p.BR, "TOPLEFT")
end
HB.Nine = Nine

-- the window's grey backdrop, its border corners and the see-through bordered frame of the scroll buttons; the game
-- fades these in on mouse-over and while a tab is dragged, so they go by name and for good
local function Clear(i)
  local n = "ChatFrame" .. i
  local f = _G[n]
  if not f or f.hbCleared then return end
  f.hbCleared = true
  HB.KillRegions(f)
  for _, v in ipairs(CHAT_FRAME_TEXTURES or {}) do HB.Kill(_G[n .. v]) end
  HB.KillRegions(_G[n .. "ButtonFrame"])
  local tab = _G[n .. "Tab"]
  if tab then
    -- one kit plaque per tab instead of the stock pieces and their oversized glow
    HB.KillRegions(tab, _G[n .. "TabGlow"])
    local plate = tab:CreateTexture(nil, "BACKGROUND")
    plate:SetPoint("LEFT", tab, "LEFT", 4, -3)
    plate:SetPoint("RIGHT", tab, "RIGHT", -4, -3)
    plate:SetHeight(22)
    local text = _G[n .. "TabText"]
    if text then text:ClearAllPoints(); text:SetPoint("CENTER", plate, "CENTER", 0, 1); HB.Font(text, 11) end
    tab.hbPlate = plate
  end
  local eb = _G[n .. "EditBox"]
  if eb then
    -- the board's own input strip is the field to click into
    HB.KillByFile(eb, { "ui-chatinputborder" })
  end
end

-- the selected tab gets the bright plaque, the others the dark one
local function Tabs()
  for i = 1, NUM_CHAT_WINDOWS or 10 do
    local tab = _G["ChatFrame" .. i .. "Tab"]
    if tab and tab.hbPlate then
      local on = _G["ChatFrame" .. i] == SELECTED_CHAT_FRAME
      local file = on and "ChatTabOn" or "ChatTab"
      local u = HB.UV[file]
      tab.hbPlate:SetTexture(HB.MEDIA .. file); tab.hbPlate:SetTexCoord(u[1], u[2], u[3], u[4])
    end
  end
end

HB.Module("Chat", function()
  local chat = ChatFrame1
  if not chat then return end
  for i = 1, NUM_CHAT_WINDOWS or 10 do Clear(i) end
  Tabs()
  -- the board's input strip hangs below the chat: the game's own placement keeps the chat that much higher
  local pos = UIPARENT_MANAGED_FRAME_POSITIONS
  for _, n in ipairs({ "ChatFrame1", "ChatFrame2" }) do
    -- baseY is a flag there (true: measured from the bottom bars); the height itself is yOffset
    if pos and pos[n] and not pos[n].hbRaised then pos[n].yOffset = (pos[n].yOffset or 0) + 55; pos[n].hbRaised = true end
  end
  if UIParent_ManageFramePositions then pcall(UIParent_ManageFramePositions) end
  local panel = CreateFrame("Frame", "HearthboundChatPanel", UIParent)
  panel:SetFrameStrata("BACKGROUND")
  panel:SetFrameLevel(0)
  -- one board under the scroll buttons, the text and the input strip; the tabs sit on its top edge
  panel:SetPoint("TOPLEFT", chat, "TOPLEFT", -32, 6)
  panel:SetPoint("BOTTOMRIGHT", chat, "BOTTOMRIGHT", 10, -58)
  -- the strip: rows 330-441 of the 1028-wide picture, input slot in its rows 25-75, brass caps 50 wide
  local strip = CreateFrame("Frame", nil, panel)
  strip:SetPoint("BOTTOMLEFT"); strip:SetPoint("BOTTOMRIGHT")
  local l, m, r = HB.Three(strip, "ChatPanelBottom", 0.0486, "BACKGROUND")
  l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMLEFT"); r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT")
  m:SetPoint("TOPLEFT", l, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
  local top = CreateFrame("Frame", nil, panel)
  top:SetPoint("TOPLEFT"); top:SetPoint("BOTTOMRIGHT", strip, "TOPRIGHT")
  HB.Nine9(top, "ChatPanelTop", 22, 0.0486, 0.145, "BACKGROUND")
  local function Fit()
    local w = panel:GetWidth()
    if w <= 0 then return end
    local h = w * 111 / 1028
    strip:SetHeight(h); l:SetWidth(h * 50 / 111); r:SetWidth(h * 50 / 111)
    if ChatFrame1EditBox then
      ChatFrame1EditBox:ClearAllPoints()
      ChatFrame1EditBox:SetPoint("TOPLEFT", strip, "TOPLEFT", h * 50 / 111, -h * 25 / 111)
      ChatFrame1EditBox:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", -h * 50 / 111, h * 36 / 111)
    end
  end
  panel:SetScript("OnSizeChanged", Fit)
  -- the scroll and menu buttons leave the board's edge: one row on its top right, level with the tabs
  local row = { ChatFrame1ButtonFrameBottomButton, ChatFrame1ButtonFrameDownButton, ChatFrame1ButtonFrameUpButton, ChatFrameMenuButton }
  local prev
  for _, b in ipairs(row) do
    if b then
      b:ClearAllPoints()
      if prev then b:SetPoint("RIGHT", prev, "LEFT", -2, 0) else b:SetPoint("BOTTOMRIGHT", panel, "TOPRIGHT", -8, 1) end
      prev = b
    end
  end
  Fit(); HB.After(1, Fit)
  -- windows opened later (whispers, new tabs) get the same treatment
  for _, fn in ipairs({ "FCF_OpenTemporaryWindow", "FCF_OpenNewWindow" }) do
    if _G[fn] then hooksecurefunc(fn, function() for i = 1, NUM_CHAT_WINDOWS or 10 do pcall(Clear, i) end; Tabs() end) end
  end
  -- the chat windows share the board's strata: their text must stay above the board, not only after a tab click
  local function Above()
    for i = 1, NUM_CHAT_WINDOWS or 10 do
      local f = _G["ChatFrame" .. i]
      if f and f:GetFrameLevel() < 4 then f:SetFrameLevel(4) end
    end
  end
  Above(); HB.After(1, Above); HB.After(5, Above)
  for _, fn in ipairs({ "FCF_Tab_OnClick", "FCF_DockUpdate", "FCF_SelectDockFrame" }) do
    if _G[fn] then hooksecurefunc(fn, function() Tabs(); Above() end) end
  end
end)
