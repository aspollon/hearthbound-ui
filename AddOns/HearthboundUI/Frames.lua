-- Windows: the close X moves off the new corner bracket onto the frame's top rail. CoA builds several windows
-- late (load-on-demand panels), so the pass repeats when add-ons load.
local HB = HearthboundUI

local function Shift(btn)
  if not btn or btn.hbMoved or not btn.GetPoint then return end
  local p, rel, rp, x, y = btn:GetPoint(1)
  if not p then return end
  btn.hbMoved = true
  btn:SetPoint(p, rel, rp, (x or 0) - 7, (y or 0) - 1)
end

local function Pass()
  local f = EnumerateFrames()
  while f do
    local name = f.GetName and f:GetName()
    -- only buttons of windows that wear the metal nine-slice frame, which got the new brackets
    if name and name:find("CloseButton$") then
      local parent = f:GetParent()
      if parent and (parent.NineSlice or (parent:GetParent() and parent:GetParent().NineSlice)) then Shift(f) end
    end
    if f.CloseButton and f.NineSlice then Shift(f.CloseButton) end
    f = EnumerateFrames(f)
  end
end

-- the character window's side tabs (stats, titles, equipment): the game lays a half-black cover over the tabs
-- that are not selected, which on the wooden window reads as a faded icon; they get a plain dimmer icon instead
local function SideTabs()
  for i = 1, 5 do
    local tab = _G["PaperDollSidebarTab" .. i]
    if not tab then break end
    local hider = tab.Hider or _G["PaperDollSidebarTab" .. i .. "Hider"]
    if hider then hider:SetAlpha(0); hider.SetAlpha = function() end end
    local icon = tab.Icon or _G["PaperDollSidebarTab" .. i .. "Icon"]
    if icon then icon:SetAlpha(1) end
  end
end

HB.Module("Frames", function()
  pcall(SideTabs)
  if PaperDollFrame then PaperDollFrame:HookScript("OnShow", function() pcall(SideTabs) end) end
  Pass()
  HB.After(2, Pass)
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("ADDON_LOADED")
  ev:SetScript("OnEvent", function() HB.After(0.5, Pass) end)
end)
