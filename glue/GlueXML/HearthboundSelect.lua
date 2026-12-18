-- Hearthbound character select: CoA's roster and buttons keep all their logic; we only dress them in the
-- Hearthbound kit (wood panel, plaque rows, banner under the name), in the spirit of Esteria's roster.
local TEX = "Interface\\Glues\\Hearthbound\\"

-- nine textures cut from one square kit picture; corners keep their shape at `edge` px
local function Nine(owner, file, edge, inset)
  local parts = {}
  local c = 0.22
  local uv = {
    TL = { 0, c, 0, c }, T = { c, 1 - c, 0, c }, TR = { 1 - c, 1, 0, c },
    L = { 0, c, c, 1 - c }, M = { c, 1 - c, c, 1 - c }, R = { 1 - c, 1, c, 1 - c },
    BL = { 0, c, 1 - c, 1 }, B = { c, 1 - c, 1 - c, 1 }, BR = { 1 - c, 1, 1 - c, 1 },
  }
  for k, t in pairs(uv) do
    local tex = owner:CreateTexture(nil, "BACKGROUND")
    tex:SetTexture(file)
    tex:SetTexCoord(t[1], t[2], t[3], t[4])
    parts[k] = tex
  end
  local o = inset or 0
  parts.TL:SetPoint("TOPLEFT", -o, o); parts.TL:SetSize(edge, edge)
  parts.TR:SetPoint("TOPRIGHT", o, o); parts.TR:SetSize(edge, edge)
  parts.BL:SetPoint("BOTTOMLEFT", -o, -o); parts.BL:SetSize(edge, edge)
  parts.BR:SetPoint("BOTTOMRIGHT", o, -o); parts.BR:SetSize(edge, edge)
  parts.T:SetPoint("TOPLEFT", parts.TL, "TOPRIGHT"); parts.T:SetPoint("BOTTOMRIGHT", parts.TR, "BOTTOMLEFT")
  parts.B:SetPoint("TOPLEFT", parts.BL, "TOPRIGHT"); parts.B:SetPoint("BOTTOMRIGHT", parts.BR, "BOTTOMLEFT")
  parts.L:SetPoint("TOPLEFT", parts.TL, "BOTTOMLEFT"); parts.L:SetPoint("BOTTOMRIGHT", parts.BL, "TOPRIGHT")
  parts.R:SetPoint("TOPLEFT", parts.TR, "BOTTOMLEFT"); parts.R:SetPoint("BOTTOMRIGHT", parts.BR, "TOPRIGHT")
  parts.M:SetPoint("TOPLEFT", parts.TL, "BOTTOMRIGHT"); parts.M:SetPoint("BOTTOMRIGHT", parts.BR, "TOPLEFT")
  return parts
end

-- art that sits behind a frame: a sibling one level lower, so the frame's own text stays on top
local function Behind(frame, parent)
  local art = CreateFrame("Frame", nil, parent or frame:GetParent())
  art:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
  return art
end

local function SkinPanel()
  local f = CharacterSelectCharacterFrame
  if not f or f.hbArt then return end
  if f.SetBackdrop then f:SetBackdrop(nil) end
  -- the whole roster a little lower, so the realm banner fits above it on screen
  local point, rel, relPoint, x, y = f:GetPoint(1)
  if point then f:SetPoint(point, rel, relPoint, x, (y or 0) - 26) end
  local art = Behind(f)
  art:SetPoint("TOPLEFT", f, "TOPLEFT", -6, 8)
  art:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 6, -8)
  Nine(art, TEX .. "Panel", 44, 0)
  -- the realm's name on a banner at the head of the roster
  local banner = art:CreateTexture(nil, "ARTWORK")
  banner:SetTexture(TEX .. "Banner")
  -- the realm's name sits in the band of the banner, not on its lower edge
  banner:SetPoint("TOP", art, "TOP", 0, 2)
  banner:SetSize(math.min(290, f:GetWidth() + 20), 72)
  f.hbArt = art
end

-- the race portrait of a row: CoA's own icon table for the added races, the stock achievement faces otherwise
local STOCK = { ["Human"] = "Human", ["Dwarf"] = "Dwarf", ["Gnome"] = "Gnome", ["Night Elf"] = "NightElf",
  ["Orc"] = "Orc", ["Tauren"] = "Tauren", ["Troll"] = "Troll", ["Undead"] = "Undead", ["Blood Elf"] = "BloodElf",
  ["Draenei"] = "Draenei" }
local FILE = { ["Human"] = "HUMAN", ["Dwarf"] = "DWARF", ["Gnome"] = "GNOME", ["Night Elf"] = "NIGHTELF", ["Orc"] = "ORC",
  ["Tauren"] = "TAUREN", ["Troll"] = "TROLL", ["Undead"] = "SCOURGE", ["Blood Elf"] = "BLOODELF", ["Draenei"] = "DRAENEI" }
CUSTOM_RACE_ICONS = CUSTOM_RACE_ICONS or {
  ZandalariTroll = "Interface\\Icons\\achievement_alliedrace_zandalaritroll",
  KulTiran = "Interface\\Icons\\achievement_alliedrace_kultiranhuman",
  Vulpera = "Interface\\Icons\\achievement_alliedrace_vulpera",
  VulperaEsteria = "Interface\\Icons\\achievement_alliedrace_vulpera",
  Pandaren = "Interface\\Icons\\achievement_character_pandaren_female",
  FelOrc = "Interface\\Icons\\achievement_boss_hellfire_felorccouncil",
  Broken = "Interface\\Icons\\achievement_boss_triumvirate_voidbrokenbrute",
  Vrykul = "Interface\\Icons\\inv_misc_head_vrykul",
  Tuskarr = "Interface\\Icons\\inv_misc_head_tuskarr",
  Naga = "Interface\\Icons\\achievement_boss_nagazone",
  Troglodyte = "Interface\\Icons\\inv_misc_head_kobold_01",
  -- the older round sheet that also has these two: male and female box
  Goblin = { old = { { 0.625, 0.75, 0.25, 0.5 }, { 0.625, 0.75, 0.75, 1.0 } } },
  Worgen = { old = { { 0.625, 0.75, 0.0, 0.25 }, { 0.625, 0.75, 0.5, 0.75 } } },
  -- no picture of their own: the face of the race they are built on
  HighElf = { "BLOODELF" }, Earthen = { "DWARF" }, DrakkariTroll = { "TROLL" }, ForestTroll = { "TROLL" },
  IceTroll = { "TROLL" }, LeperTroll = { "TROLL" }, Taunka = { "TAUREN" }, Skeleton = { "SCOURGE" },
  NorthrendSkeleton = { "SCOURGE" }, ThinHuman = { "HUMAN" }, HumanCultist = { "HUMAN" },
}
-- round portraits as the creation screen shows them: the stock races from Blizzard's round race sheet, the added
-- ones cut to a circle from CoA's own icon
local function SetRacePortrait(tex, race, sex)
  local gender = (sex == 1 or sex == 3) and "FEMALE" or "MALE"
  local file = race and FILE[race]
  if file and RACE_ICON_TCOORDS and RACE_ICON_TCOORDS[file .. "_" .. gender] then
    local c = RACE_ICON_TCOORDS[file .. "_" .. gender]
    tex:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Races_Round")
    tex:SetTexCoord(c[1], c[2], c[3], c[4])
    return
  end
  -- the races of mod-custom-races (ilusixn): its CustomRaces.lua keeps their pictures in a local table, keyed by the
  -- race's file name ("Zandalari Troll" -> ZandalariTroll); those without a picture borrow their base race's face
  local key = race and race:gsub("[%s%-']", "")
  local extra = key and CUSTOM_RACE_ICONS[key]
  if type(extra) == "table" and extra.old then
    local c = extra.old[gender == "FEMALE" and 2 or 1]
    tex:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CHARACTERCREATE-RACESROUND")
    tex:SetTexCoord(c[1], c[2], c[3], c[4]); return
  elseif type(extra) == "table" then
    tex:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Races_Round")
    local c = RACE_ICON_TCOORDS and RACE_ICON_TCOORDS[extra[1] .. "_" .. gender]
    if c then tex:SetTexCoord(c[1], c[2], c[3], c[4]); return end
  end
  local icon = race and CHAR_CREATE_EXTRA_RACE_ICONS and CHAR_CREATE_EXTRA_RACE_ICONS[race]
  if not icon and type(extra) == "string" then icon = extra end
  if not icon and file then icon = "Interface\\Icons\\Achievement_Character_" .. (STOCK[race] or "Human") .. "_" .. (gender == "FEMALE" and "Female" or "Male") end
  icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark"
  if SetPortraitToTexture then
    SetPortraitToTexture(tex, icon)
    tex:SetTexCoord(0, 1, 0, 1)
  else
    tex:SetTexture(icon)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
end

local function Portrait(b)
  if b.hbRing then return end
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetSize(46, 46)   -- a little larger than the opening: the round icons' own light rim hides under the ring
  icon:SetPoint("LEFT", b, "LEFT", 17, 1)
  local holder = CreateFrame("Frame", nil, b)
  holder:SetFrameLevel(b:GetFrameLevel() + 3)
  holder:SetAllPoints(b)
  local ring = holder:CreateTexture(nil, "ARTWORK")
  ring:SetTexture(TEX .. "Ring")
  ring:SetSize(60, 60)
  ring:SetPoint("CENTER", icon, "CENTER")
  local badge = holder:CreateTexture(nil, "OVERLAY")
  badge:SetTexture(TEX .. "Badge")
  badge:SetSize(24, 24)
  badge:SetPoint("CENTER", ring, "BOTTOMRIGHT", -9, 9)
  local level = holder:CreateFontString(nil, "OVERLAY", "GlueFontNormalSmall")
  level:SetPoint("CENTER", badge, "CENTER", 0, 0)
  b.hbIcon, b.hbRing, b.hbBadge, b.hbLevel = icon, ring, badge, level
  -- the text moves right of the portrait, the faction crest becomes a small mark in the corner
  if b.Content then
    b.Content:ClearAllPoints()
    b.Content:SetPoint("LEFT", b, "LEFT", 78, 2)
    for _, key in ipairs({ "Name", "Info", "Location", "GameMode" }) do
      local fs = b.Content[key]
      if fs and fs.SetWidth then fs:SetWidth(150) end
    end
  end
  local crest = b.Overlay and b.Overlay.FactionIcon
  if crest then
    crest:ClearAllPoints()
    crest:SetSize(24, 24)
    crest:SetPoint("TOPRIGHT", b, "TOPRIGHT", -16, -12)
    -- the mail marks sit left of the crest instead of on top of it
    for _, key in ipairs({ "MailIndicationButton", "StoreMailIndicationButton" }) do
      local m = b[key]
      if m then m:ClearAllPoints(); m:SetPoint("RIGHT", crest, "LEFT", -4, 0) end
    end
  end
end

local function FillPortrait(b)
  Portrait(b)
  local show = b:IsShown() and not (CharacterSelect and CharacterSelect.viewingInactiveList)
  local name, race, level, sex
  if show and b.index and GetCharIDFromIndex then
    local ok, n, r, _, l, _, s = pcall(GetCharacterInfo, GetCharIDFromIndex(b.index))
    if ok then name, race, level, sex = n, r, l, s end
  end
  show = show and name ~= nil
  b.hbIcon:SetShown(show); b.hbRing:SetShown(show); b.hbBadge:SetShown(show and level ~= nil); b.hbLevel:SetShown(show and level ~= nil)
  if show then
    SetRacePortrait(b.hbIcon, race, sex)
    b.hbLevel:SetText(level or "")
  end
end

local function DressRow(b)
  if not b.hbPlate then
    local plate = b:CreateTexture(nil, "BACKGROUND")
    plate:SetPoint("TOPLEFT", 2, -2)
    plate:SetPoint("BOTTOMRIGHT", -2, 2)
    b.hbPlate = plate
  end
  b.hbPlate:SetTexture(TEX .. (b.selected and "RowSelected" or "Row"))
  b.hbPlate:SetShown(b:IsShown())
  pcall(FillPortrait, b)
  -- CoA's own yellow selection glow on top of our lit plaque was too much
  local hl = b.GetHighlightTexture and b:GetHighlightTexture()
  if hl then hl:SetAlpha(b.selected and 0.15 or 0.5) end
end

local function Buttons()
  local list = CharacterSelectCharacterFrame and CharacterSelectCharacterFrame.List
  local sf = list and list.ScrollFrame
  return sf and sf.buttons or {}
end

local function DressRows()
  for _, b in ipairs(Buttons()) do
    if not b.hbWrapped and b.Update then
      local update = b.Update
      b.Update = function(self, ...)
        update(self, ...)
        DressRow(self)
      end
      b.hbWrapped = true
    end
    DressRow(b)
  end
end

local function SkinName()
  local name = CharSelectCharacterName
  if not name or name.hbArt then return end
  -- the name moves into a frame of ours so the banner can sit right under it, above the 3D scene
  local art = CreateFrame("Frame", nil, CharacterSelectUI)
  art:SetFrameLevel(CharacterSelectUI:GetFrameLevel() + 1)
  art:SetPoint("BOTTOM", CharacterSelectUI, "BOTTOM", 0, 74)
  art:SetSize(300, 64)
  local t = art:CreateTexture(nil, "BACKGROUND")
  t:SetTexture(TEX .. "Banner")
  t:SetAllPoints(art)
  name:SetParent(art)
  name:SetDrawLayer("OVERLAY")
  name:ClearAllPoints()
  name:SetPoint("CENTER", art, "CENTER", 0, 2)
  name.hbArt = art
end

local function Refresh()
  SkinPanel()
  SkinName()
  DressRows()
end

-- CoA rebuilds the list in these; dress the rows again right after
for _, name in ipairs({ "UpdateCharacterList", "CharacterSelect_SelectCharacter", "CharacterSelect_UpdateCharacterListInfo" }) do
  local original = _G[name]
  if type(original) == "function" then
    _G[name] = function(...)
      local a, b, c, d = original(...)
      pcall(DressRows)
      return a, b, c, d
    end
  end
end

if CharacterSelect then
  CharacterSelect:HookScript("OnShow", function() pcall(Refresh) end)
  pcall(Refresh)
end
