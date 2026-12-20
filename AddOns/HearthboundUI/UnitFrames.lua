-- Player and target frames: the portrait in the kit's brass-and-wood ring with a level badge, health and power in
-- the kit's two-inset bar frame, the name on top. The game's bars and texts are only moved into the new art.
local HB = HearthboundUI

local function Bar(bar)
  if not bar then return end
  bar:SetStatusBarTexture(HB.MEDIA .. "BarFill")
end

local function Style(o)
  local frame, portrait = o.frame, o.portrait
  if not frame or not portrait then return end
  HB.KillByFile(frame, { "targetingframe", "ui-player-status", "ui-playerframe", "ui-targetingframe" })
  for _, r in ipairs(o.kill or {}) do HB.Kill(r) end

  local art = CreateFrame("Frame", nil, frame)
  art:SetFrameLevel(frame:GetFrameLevel() + 1)
  art:SetSize(230, 88)
  if o.mirror then
    art:SetPoint("TOPRIGHT", portrait, "TOPLEFT", 6, 12)
  else
    art:SetPoint("TOPLEFT", portrait, "TOPRIGHT", -6, 12)
  end
  o.art = art
  frame.hbArt = art
  local bars = HB.Tex(art, "UnitBars", "BACKGROUND", "UnitBars")
  bars:SetAllPoints(art)
  if o.mirror then local u = HB.UV.UnitBars; bars:SetTexCoord(u[2], u[1], u[3], u[4]) end

  -- health in the upper inset, power in the lower; the texts the game anchors to the bars follow them
  -- CoA re-anchors and resizes these bars on its own updates, so the placement is checked and put back
  local function Place()
    for i, bar in ipairs({ o.health, o.power }) do
      if bar then
        local want = i == 1 and -20 or -49
        local _, rel, _, x, y = bar:GetPoint(1)
        if rel ~= art or x ~= 21 or y ~= want or math.abs(bar:GetWidth() - 188) > 0.5 then
          bar:ClearAllPoints()
          -- the insets, measured on the art: x 20-210, y 19-40 and 48-68 of 230 x 88
          bar:SetPoint("TOPLEFT", art, "TOPLEFT", 21, want)
          bar:SetSize(188, i == 1 and 19 or 18)
        end
        bar:SetFrameLevel(art:GetFrameLevel() + 2)
      end
    end
  end
  for _, bar in ipairs({ o.health, o.power }) do Bar(bar) end
  Place()
  local t = 0
  art:SetScript("OnUpdate", function(_, e) t = t + e; if t > 0.25 then t = 0; Place() end end)

  local holder = CreateFrame("Frame", nil, frame)
  holder:SetFrameLevel(art:GetFrameLevel() + 4)
  holder:SetAllPoints(frame)
  local ring = HB.Tex(holder, "PortraitRing", "ARTWORK")
  ring:SetSize(portrait:GetWidth() * 1.62, portrait:GetHeight() * 1.62)
  ring:SetPoint("CENTER", portrait, "CENTER")
  local badge = HB.Tex(holder, "LevelBadge", "OVERLAY")
  badge:SetSize(30, 30)
  badge:SetPoint("CENTER", ring, o.mirror and "BOTTOMLEFT" or "BOTTOMRIGHT", o.mirror and 14 or -14, 14)
  if o.level then
    o.level:SetParent(holder)
    o.level:SetDrawLayer("OVERLAY")
    o.level:ClearAllPoints()
    o.level:SetPoint("CENTER", badge, "CENTER", 0, 0)
    HB.Font(o.level, 11)
    -- the game moves the target's level on every new target (elite, boss, rare): back into the badge each time
    local busy = false
    hooksecurefunc(o.level, "SetPoint", function(self)
      if busy then return end
      busy = true
      self:ClearAllPoints(); self:SetPoint("CENTER", badge, "CENTER", 0, 0)
      busy = false
    end)
  end
  -- CoA's extra resource bar (mana under rage/runic power): a slim strip right under the art, its old border gone
  if o.extra then
    HB.KillRegions(o.extra, o.extra:GetStatusBarTexture())
    for _, ch in ipairs({ o.extra:GetChildren() }) do HB.KillRegions(ch) end
    Bar(o.extra)
    o.extra:ClearAllPoints()
    o.extra:SetPoint("TOPLEFT", art, "BOTTOMLEFT", 30, 10)
    o.extra:SetSize(170, 9)
    o.extra:SetFrameLevel(art:GetFrameLevel() + 2)
  end
  if o.name then
    o.name:SetParent(holder)
    o.name:SetDrawLayer("OVERLAY")
    o.name:ClearAllPoints()
    o.name:SetPoint("BOTTOM", art, "TOP", 0, -14)   -- on the brass top rim: a frame at the screen's edge keeps it
    o.name:SetWidth(200)
    HB.Font(o.name, 13)
  end
end

HB.Module("UnitFrames", function()
  local player = { frame = PlayerFrame, portrait = PlayerPortrait, health = PlayerFrameHealthBar, power = PlayerFrameManaBar,
          name = PlayerName, level = PlayerLevelText, extra = PlayerFrameAlternateManaBar, kill = { PlayerFrameTexture, PlayerFrameBackground, PlayerStatusTexture } }
  Style(player)
  local target = { frame = TargetFrame, portrait = TargetFramePortrait, health = TargetFrameHealthBar, power = TargetFrameManaBar,
          name = TargetFrameTextureFrameName, level = TargetFrameTextureFrameLevelText, mirror = true,
          kill = { TargetFrameTextureFrameTexture, TargetFrameBackground, TargetFrameNameBackground } }
  Style(target)
  -- both boards are wider than the stock frames: the target moves right so a gap stays between the two
  local function Gap()
    if InCombatLockdown() or not player.art or not target.art then return end
    local pr, pl, tl, tf = player.art:GetRight(), PlayerFrame:GetLeft(), target.art:GetLeft(), TargetFrame:GetLeft()
    if not (pr and pl and tl and tf) then return end
    local x = (pr - pl) + 40 - (tl - tf)
    local _, rel, _, ox = TargetFrame:GetPoint(1)
    if rel == PlayerFrame and math.abs((ox or 0) - x) < 1 then return end
    TargetFrame:ClearAllPoints()
    TargetFrame:SetPoint("TOPLEFT", PlayerFrame, "TOPLEFT", x, 0)
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("PLAYER_TARGET_CHANGED")
  ev:RegisterEvent("PLAYER_REGEN_ENABLED")
  ev:SetScript("OnEvent", function() HB.After(0.2, Gap) end)
  HB.After(1, Gap)
  -- the game starts the target's buffs inside the stock frame, which is now under the board: they start below it
  if TargetFrame_UpdateAuraPositions and target.art then
    hooksecurefunc("TargetFrame_UpdateAuraPositions", function(self)
      if self ~= TargetFrame then return end
      for _, kind in ipairs({ "TargetFrameBuff", "TargetFrameDebuff" }) do
        for i = 1, 40 do
          local b = _G[kind .. i]
          if not b then break end
          local _, rel, rp = b:GetPoint(1)
          if rel == TargetFrame and rp == "BOTTOMLEFT" then
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", target.art, "BOTTOMLEFT", 22, 4)
          end
          b:SetFrameLevel(target.art:GetFrameLevel() + 5)
        end
      end
    end)
  end
  -- AFK Roleplay's RP button sits on the stock frame's corner, which is now under the target's name: it goes into
  -- the gap between the two boards
  if AFKRP_TargetButton and target.art then
    AFKRP_TargetButton:ClearAllPoints()
    AFKRP_TargetButton:SetPoint("RIGHT", target.art, "LEFT", -3, 6)
  end
end)

-- /hbbars lists the status bars on the player frame, in case CoA draws its own in place of the stock ones
SLASH_HBBARS1 = "/hbbars"
SlashCmdList.HBBARS = function()
  local function Walk(f, d)
    if d > 4 then return end
    for _, c in ipairs({ f:GetChildren() }) do
      if c:GetObjectType() == "StatusBar" and c:IsShown() then
        local p, rel, rp, x, y = c:GetPoint(1)
        DEFAULT_CHAT_FRAME:AddMessage(("%s  %dx%d  %s %s %s %.0f %.0f"):format(c:GetName() or "?", c:GetWidth(), c:GetHeight(),
          tostring(p), rel and rel.GetName and (rel:GetName() or "art") or "-", tostring(rp), x or 0, y or 0))
      end
      Walk(c, d + 1)
    end
  end
  Walk(PlayerFrame, 0)
end
