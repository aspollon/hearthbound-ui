-- Hearthbound: the camp painting behind the login and our logo in place of Ascension's and WotLK's.
-- Shipped in its own MPQ so CoA's and CoA Custom's glue files stay untouched.
local BACKGROUND = "Interface\\Glues\\Hearthbound\\Background"
local LOGO = "Interface\\Glues\\Hearthbound\\Logo"
local LOGO_W, LOGO_H = 440, 260 -- the logo's own 959x567 shape

-- any texture of these files is a logo we replace, wherever the screen keeps it
local OLD = { "ascensionlogo", "wotlklogo", "conquestazerothcore" }

local function IsOldLogo(region)
  if not region.GetTexture then return false end
  local path = region:GetTexture()
  if type(path) ~= "string" then return false end
  path = path:lower()
  for _, name in ipairs(OLD) do
    if path:find(name, 1, true) then return true end
  end
  return false
end

local function ReplaceLogos(frame, depth)
  if not frame or depth > 6 then return end
  for _, region in ipairs({ frame:GetRegions() }) do
    if IsOldLogo(region) then
      if region:GetTexture():lower():find("conquestazerothcore", 1, true) then
        region:Hide() -- the subtitle under Ascension's logo
      else
        region:SetTexture(LOGO)
        region:SetTexCoord(0, 1, 0, 1)
        region:SetSize(LOGO_W, LOGO_H)
      end
    end
  end
  for _, child in ipairs({ frame:GetChildren() }) do ReplaceLogos(child, depth + 1) end
end

-- the painting over the 3D login scene, under every button and box
local function Backdrop(parent)
  local f = CreateFrame("Frame", nil, parent)
  f:SetAllPoints(GlueParent or parent)
  f:SetFrameLevel(parent:GetFrameLevel())
  local t = f:CreateTexture(nil, "BACKGROUND")
  t:SetTexture(BACKGROUND)
  t:SetAllPoints(f)
  return f
end

if AccountLogin then
  Backdrop(AccountLogin)
  ReplaceLogos(AccountLogin, 0)
end
if CharacterSelect then
  ReplaceLogos(CharacterSelect, 0)
  CharacterSelect:HookScript("OnShow", function(self) ReplaceLogos(self, 0) end)
end
