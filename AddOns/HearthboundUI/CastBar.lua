-- The player's cast bar on the kit's wooden beam: the fill runs in its groove, the spell icon sits in the socket at
-- the left end. Measured on the picture (1390 x 129): groove x 214-1301, y 48-79; socket x 101-166, y 31-96.
local HB = HearthboundUI

HB.Module("CastBar", function()
  local bar = CastingBarFrame
  if not bar then return end
  HB.Kill(CastingBarFrameBorder); HB.Kill(CastingBarFrameBorderShield); HB.Kill(CastingBarFrameFlash)
  HB.KillByFile(bar, { "ui-castingbar-border", "ui-castingbar-flash", "ui-castingbar-small" })
  bar:SetStatusBarTexture(HB.MEDIA .. "BarFill")
  bar:SetSize(230, 16)
  -- three pieces: the groove stretched to the bar, the two end caps at the picture's own proportions, so the
  -- socket stays round and as large as the icon in it
  local art = CreateFrame("Frame", nil, bar)
  art:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))
  local k = 16 / 31                                  -- screen pixels per picture pixel, set by the groove's height
  local h = 129 * k
  local leftW, rightW = 214 * k, (1390 - 1301) * k
  art:SetPoint("TOPLEFT", bar, "TOPLEFT", -leftW, 48 * k)
  art:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", rightW, -(129 - 79) * k)
  local capL = HB.Art(art, "CastBar", "BACKGROUND", 0, 214 / 1390, 0, 1)
  capL:SetPoint("TOPLEFT", art, "TOPLEFT"); capL:SetSize(leftW, h)
  local mid = HB.Art(art, "CastBar", "BACKGROUND", 214 / 1390, 1301 / 1390, 0, 1)
  mid:SetPoint("TOPLEFT", capL, "TOPRIGHT"); mid:SetPoint("BOTTOMRIGHT", art, "BOTTOMRIGHT", -rightW, 0)
  local capR = HB.Art(art, "CastBar", "BACKGROUND", 1301 / 1390, 1, 0, 1)
  capR:SetPoint("TOPRIGHT", art, "TOPRIGHT"); capR:SetSize(rightW, h)
  local icon = CastingBarFrameIcon
  if icon then
    icon:SetParent(art)
    icon:SetDrawLayer("ARTWORK")
    -- in the round socket of the left cap
    local side = (96 - 31) * k
    icon:ClearAllPoints()
    icon:SetSize(side, side)
    icon:SetPoint("CENTER", art, "TOPLEFT", (101 + 166) / 2 * k, -(31 + 96) / 2 * k)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:Show()
    icon.Hide = function() end
    -- the spell's own icon, whether or not the game fills it in for the player's bar
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START" }) do ev:RegisterEvent(e) end
    ev:SetScript("OnEvent", function(_, e, unit)
      if unit ~= "player" then return end
      local tex = e == "UNIT_SPELLCAST_START" and select(4, UnitCastingInfo("player")) or select(4, UnitChannelInfo("player"))
      if tex then icon:SetTexture(tex) end
    end)
  end
  local text = CastingBarFrameText
  if text then text:ClearAllPoints(); text:SetPoint("CENTER", bar, "CENTER", 0, 1); HB.Font(text, 11) end
  local spark = CastingBarFrameSpark
  if spark then spark:SetHeight(32) end
end)
