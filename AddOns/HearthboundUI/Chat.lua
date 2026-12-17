-- Chat: the main chat window sits on the kit's dark wooden panel (nine pieces, corners keep their brass). The
-- tabs and buttons come from the Hearthbound skin patch.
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
    -- the input line becomes a recessed slot from the kit, so there is always a field to click into
    HB.KillByFile(eb, { "ui-chatinputborder" })
    local field = eb:CreateTexture(nil, "BACKGROUND")
    field:SetTexture(HB.MEDIA .. "InputField")
    field:SetPoint("TOPLEFT", eb, "TOPLEFT", 0, -2)
    field:SetPoint("BOTTOMRIGHT", eb, "BOTTOMRIGHT", 0, 2)
  end
end

-- the selected tab gets the bright plaque, the others the dark one
local function Tabs()
  for i = 1, NUM_CHAT_WINDOWS or 10 do
    local tab = _G["ChatFrame" .. i .. "Tab"]
    if tab and tab.hbPlate then
      local on = _G["ChatFrame" .. i] == SELECTED_CHAT_FRAME
      tab.hbPlate:SetTexture(HB.MEDIA .. (on and "ChatTabOn" or "ChatTab"))
    end
  end
end

HB.Module("Chat", function()
  local chat = ChatFrame1
  if not chat then return end
  for i = 1, NUM_CHAT_WINDOWS or 10 do Clear(i) end
  Tabs()
  local panel = CreateFrame("Frame", "HearthboundChatPanel", UIParent)
  panel:SetFrameStrata("BACKGROUND")
  -- one board under the scroll buttons, the text and the input line; the tabs sit on its top edge
  panel:SetPoint("TOPLEFT", chat, "TOPLEFT", -40, 6)
  panel:SetPoint("BOTTOMRIGHT", chat, "BOTTOMRIGHT", 10, -38)
  Nine(panel, "PanelDark", 30)
  panel:SetAlpha(0.95)
  -- windows opened later (whispers, new tabs) get the same treatment
  for _, fn in ipairs({ "FCF_OpenTemporaryWindow", "FCF_OpenNewWindow" }) do
    if _G[fn] then hooksecurefunc(fn, function() for i = 1, NUM_CHAT_WINDOWS or 10 do pcall(Clear, i) end; Tabs() end) end
  end
  for _, fn in ipairs({ "FCF_Tab_OnClick", "FCF_DockUpdate", "FCF_SelectDockFrame" }) do
    if _G[fn] then hooksecurefunc(fn, Tabs) end
  end
  if ChatFrame1EditBox then
    ChatFrame1EditBox:ClearAllPoints()
    ChatFrame1EditBox:SetPoint("TOPLEFT", chat, "BOTTOMLEFT", -6, -4)
    ChatFrame1EditBox:SetPoint("TOPRIGHT", chat, "BOTTOMRIGHT", 6, -4)
    ChatFrame1EditBox:SetHeight(30)
  end
end)
