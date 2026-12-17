-- Night mode: the same art, darker. Wood and brass are tinted down, parchment becomes dark leather and the text on
-- it turns light. Switched with the moon button at the map or /hb night; remembered per account.
local HB = HearthboundUI
local MEDIA = HB.MEDIA:lower()
local WOOD, PAPER = { 0.55, 0.56, 0.62 }, { 0.30, 0.27, 0.25 }
local PAPERS = { parchment = true, questwindow = true, dialogpanel = true, nameplate = true }
local KEEP = { barfill = true, round_glow = true, slothighlight = true }
local INK_DAY, INK_NIGHT = { 0.24, 0.14, 0.06 }, { 0.93, 0.87, 0.74 }
local stockText, stockTitle

local function On() return HearthboundUIDB and HearthboundUIDB.night end

-- which tint a texture gets: nil for anything that is not Hearthbound art
local function TintFor(t)
  local file = t:GetTexture()
  if type(file) ~= "string" then return end
  file = file:lower():gsub("/", "\\"):gsub("%.blp$", "")
  if file:sub(1, #MEDIA) == MEDIA then
    local name = file:sub(#MEDIA + 1)
    if KEEP[name] then return end
    return PAPERS[name] and PAPER or WOOD
  end
  if HB.NightFiles[file] then return WOOD end
end

local function Paint(t)
  local c = TintFor(t)
  if not c then return end
  if On() then t:SetVertexColor(c[1], c[2], c[3]) else t:SetVertexColor(1, 1, 1) end
end

local function Walk(frame, depth)
  if not frame or depth > 12 then return end
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == "Texture" then Paint(r) end
  end
  for _, c in ipairs({ frame:GetChildren() }) do Walk(c, depth + 1) end
end

-- the text the game and the add-on put on parchment
local function Ink()
  local c = On() and INK_NIGHT or INK_DAY
  if MATERIAL_TEXT_COLOR_TABLE then
    stockText = stockText or { unpack(MATERIAL_TEXT_COLOR_TABLE.Parchment) }
    stockTitle = stockTitle or { unpack(MATERIAL_TITLETEXT_COLOR_TABLE.Parchment) }
    MATERIAL_TEXT_COLOR_TABLE.Parchment = On() and { c[1], c[2], c[3] } or stockText
    MATERIAL_TITLETEXT_COLOR_TABLE.Parchment = On() and { 1, 0.82, 0.4 } or stockTitle
  end
  for i = 1, STATICPOPUP_NUMDIALOGS or 4 do
    local text = _G["StaticPopup" .. i .. "Text"]
    if text and text.hbInk then text.hbInk(c[1], c[2], c[3]) end
  end
  HB.ink = c
end

function HB.NightApply()
  Ink()
  local f = EnumerateFrames()
  while f do
    Walk(f, 11)
    f = EnumerateFrames(f)
  end
  if HB.nightButton then
    HB.nightButton.icon:SetTexture(On() and "Interface\\Icons\\Spell_Holy_SurgeOfLight" or "Interface\\Icons\\Spell_Nature_Starfall")
  end
end

function HB.NightToggle(on)
  if on == nil then on = not On() end
  HearthboundUIDB.night = on and true or nil
  HB.NightApply()
end

HB.Module("Night", function()
  -- a moon on the map's ring; it becomes a sun while the night mode is on
  local b = CreateFrame("Button", "HearthboundNightButton", Minimap)
  b:SetSize(26, 26)
  b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
  -- beside the zone plate: the ring itself is crowded with the game's and other add-ons' buttons
  if HB.zonePlate then b:SetPoint("RIGHT", HB.zonePlate, "LEFT", -2, 0) else b:SetPoint("TOPRIGHT", Minimap, "BOTTOMLEFT", 0, 0) end
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetPoint("CENTER"); b.icon:SetSize(18, 18)
  b:SetHighlightTexture(HB.MEDIA .. "Round_glow")
  b:GetHighlightTexture():SetBlendMode("ADD")
  local ring = b:CreateTexture(nil, "OVERLAY")
  ring:SetTexture(HB.MEDIA .. "RoundRing"); ring:SetPoint("CENTER"); ring:SetSize(28, 28)
  b.icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
  b:SetScript("OnClick", function() HB.NightToggle() end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Hearthbound")
    GameTooltip:AddLine(On() and "Click for the day look." or "Click for the night look: darker wood, light text.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  HB.nightButton = b

  -- windows build their art the first time they open; they get the current look then
  local function Fresh(frame) if On() and frame then Walk(frame, 0) end end
  hooksecurefunc("ShowUIPanel", Fresh)
  if StaticPopup_Show then hooksecurefunc("StaticPopup_Show", function(which)
    for i = 1, STATICPOPUP_NUMDIALOGS or 4 do Fresh(_G["StaticPopup" .. i]) end
  end) end
  for i = 1, NUM_CONTAINER_FRAMES or 13 do
    local c = _G["ContainerFrame" .. i]
    if c then c:HookScript("OnShow", Fresh) end
  end
  for _, f in ipairs({ GameTooltip, LootFrame, QuestFrame, MerchantFrame }) do
    if f then f:HookScript("OnShow", Fresh) end
  end
  HB.NightApply()
  HB.After(3, HB.NightApply)
end)

SLASH_HEARTHBOUND1 = "/hb"
SlashCmdList.HEARTHBOUND = function(msg)
  msg = (msg or ""):lower():match("^%s*(%S*)")
  if msg == "night" or msg == "dark" then HB.NightToggle(true)
  elseif msg == "day" or msg == "light" then HB.NightToggle(false)
  else
    HB.NightToggle()
    DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aHearthbound:|r " .. (On() and "night" or "day") .. " look. /hb night, /hb day")
  end
end
