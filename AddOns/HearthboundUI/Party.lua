-- Party members and the target's target on the kit's compact frames: a round portrait ring with a slim plank.
-- Party picture (916 x 342): opening centre 168,168 radius 105; bars x 365-847, y 110-166 and 200-233.
-- Target-of-target picture (318 x 386): opening centre 157,155 radius 99; bar x 42-276, y 320-348.
local HB = HearthboundUI

local function Art(owner, portrait, file, pw, ph, cx, cy, r)
  local art = CreateFrame("Frame", nil, owner)
  art:SetFrameLevel(math.max(0, owner:GetFrameLevel() - 1))   -- below the frame, so its portrait shows in the opening
  local w = portrait:GetWidth() * pw / (2 * r)
  local h = w * ph / pw
  art:SetSize(w, h)
  art:SetPoint("TOPLEFT", portrait, "CENTER", -cx / pw * w, cy / ph * h)
  HB.Art(art, file, "BACKGROUND"):SetAllPoints(art)
  return art
end

local function Bar(bar)
  if not bar then return end
  bar:SetStatusBarTexture(HB.MEDIA .. "BarFill")
  local t = bar:GetStatusBarTexture(); if t then t:SetDrawLayer("ARTWORK") end
end

local function Party(i)
  local n = "PartyMemberFrame" .. i
  local f, portrait = _G[n], _G[n .. "Portrait"]
  if not f or not portrait or f.hbArt then return end
  HB.Kill(_G[n .. "Texture"]); HB.Kill(_G[n .. "Background"]); HB.Kill(_G[n .. "Flash"])
  local art = Art(f, portrait, "PartyFrame", 916, 342, 168, 168, 105)
  f.hbArt = art
  local hp, mp = _G[n .. "HealthBar"], _G[n .. "ManaBar"]
  Bar(hp); Bar(mp)
  if hp then hp:SetFrameLevel(art:GetFrameLevel() + 2); HB.Into(hp, art, 365 / 916, 112 / 342, 847 / 916, 164 / 342) end
  if mp then mp:SetFrameLevel(art:GetFrameLevel() + 2); HB.Into(mp, art, 365 / 916, 201 / 342, 847 / 916, 232 / 342) end
  local name = _G[n .. "Name"]
  if name then name:ClearAllPoints(); name:SetPoint("BOTTOMLEFT", art, "TOPLEFT", 365 / 916 * art:GetWidth(), -16 / 342 * art:GetHeight()); HB.Font(name, 10) end
  portrait:SetDrawLayer("ARTWORK", -1)
end

local function ToT()
  local f, portrait = TargetFrameToT, TargetFrameToTPortrait
  if not f or not portrait or f.hbArt then return end
  HB.Kill(TargetFrameToTTextureFrameTexture); HB.Kill(TargetFrameToTBackground)
  local art = Art(f, portrait, "ToTFrame", 318, 386, 157, 155, 99)
  f.hbArt = art
  local hp = TargetFrameToTHealthBar
  Bar(hp)
  if hp then hp:SetFrameLevel(art:GetFrameLevel() + 2); HB.Into(hp, art, 44 / 318, 321 / 386, 274 / 318, 347 / 386) end
  -- one slot only: the power bar stays out of sight
  if TargetFrameToTManaBar then TargetFrameToTManaBar:SetAlpha(0) end
  -- under the target's board instead of over its lower bar, clear of its portrait ring
  if TargetFrame.hbArt and not InCombatLockdown() then
    f:ClearAllPoints(); f:SetPoint("TOPLEFT", TargetFrame.hbArt, "BOTTOMLEFT", 150, -6)
  end
  local name = TargetFrameToTTextureFrameName
  if name then name:ClearAllPoints(); name:SetPoint("TOP", art, "BOTTOM", 0, 2); HB.Font(name, 9) end
end

HB.Module("Party", function()
  for i = 1, MAX_PARTY_MEMBERS or 4 do pcall(Party, i) end
  pcall(ToT)
end)
