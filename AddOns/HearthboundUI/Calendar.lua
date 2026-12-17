-- The calendar (Blizzard_Calendar, loaded on first use): its dark iron frame goes, the month sits on the kit's
-- wooden board with brass corners; the parchment day tiles stay as they are.
local HB = HearthboundUI

local function Skin()
  local cal = CalendarFrame
  if not cal or cal.hbBoard then return end
  HB.KillByFile(cal, { "calendarframe_sides", "calendarframe_topandbottom", "calendarshadows" }, 4)
  local board = CreateFrame("Frame", nil, cal)
  board:SetFrameLevel(math.max(0, cal:GetFrameLevel() - 1))
  board:SetPoint("TOPLEFT", cal, "TOPLEFT", -10, 12)
  board:SetPoint("BOTTOMRIGHT", cal, "BOTTOMRIGHT", 10, -12)
  HB.Nine9(board, "ChatPanelTop", 26, 0.0486, 0.145, "BACKGROUND")
  cal.hbBoard = board
  local month = CalendarMonthName
  if month then HB.Font(month, 18) end
  if CalendarYearName then HB.Font(CalendarYearName, 11) end
end

HB.Module("Calendar", function()
  if CalendarFrame then pcall(Skin) end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("ADDON_LOADED")
  ev:SetScript("OnEvent", function(_, _, name) if name == "Blizzard_Calendar" then pcall(Skin) end end)
end)
