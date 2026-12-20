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
  local art = CreateFrame("Frame", nil, bar)
  art:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))
  local w, h = 230 * 1390 / 1087, 16 * 129 / 31
  art:SetSize(w, h)
  art:SetPoint("TOPLEFT", bar, "TOPLEFT", -214 / 1390 * w, 48 / 129 * h)
  HB.Art(art, "CastBar", "BACKGROUND"):SetAllPoints(art)
  local icon = CastingBarFrameIcon
  if icon then
    icon:SetParent(art)
    icon:SetDrawLayer("ARTWORK")
    -- square, as tall as the socket: the beam is squeezed sideways to fit the bar, its socket with it
    local side = (96 - 31) / 129 * h
    icon:ClearAllPoints()
    icon:SetSize(side, side)
    icon:SetPoint("CENTER", art, "TOPLEFT", (101 + 166) / 2 / 1390 * w, -(31 + 96) / 2 / 129 * h)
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
