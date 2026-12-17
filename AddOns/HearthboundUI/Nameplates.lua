-- Nameplates on a slim wooden rail. The game makes nameplates as nameless frames under WorldFrame; one is known by
-- its stock border picture. Rail picture: groove x 0.019-0.981, y 0.368-0.649 of its size.
local HB = HearthboundUI

local function Skin(plate)
  if plate.hbRail then return end
  local border
  for _, r in ipairs({ plate:GetRegions() }) do
    if r.GetTexture and (r:GetTexture() or ""):lower():find("nameplate-border", 1, true) then border = r end
  end
  local bar = border and plate:GetChildren()
  if not bar or bar:GetObjectType() ~= "StatusBar" then return end
  HB.Kill(border)
  bar:SetStatusBarTexture(HB.MEDIA .. "BarFill")
  local rail = HB.Art(plate, "NameplateRail", "BACKGROUND")
  local function Fit()
    local w, h = bar:GetWidth(), bar:GetHeight()
    rail:ClearAllPoints()
    rail:SetSize(w / 0.962, h / 0.281)
    rail:SetPoint("CENTER", bar, "CENTER")   -- the groove sits at the rail's middle (0.51)
  end
  Fit()
  bar:HookScript("OnSizeChanged", Fit)
  plate.hbRail = rail
end

HB.Module("Nameplates", function()
  local seen, t = 0, 0
  local watch = CreateFrame("Frame")
  watch:SetScript("OnUpdate", function(_, e)
    t = t + e
    if t < 0.2 then return end
    t = 0
    local n = WorldFrame:GetNumChildren()
    if n == seen then return end
    seen = n
    for _, f in ipairs({ WorldFrame:GetChildren() }) do
      if not f.hbRail and not f:GetName() then pcall(Skin, f) end
    end
  end)
end)
