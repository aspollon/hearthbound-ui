-- Hearthbound character creation: no new frames, only CoA's own pieces in the kit's colours - the band behind each
-- race name, the name fields and the faction-tinted banner become warm wood and brass instead of blue and red.
local BAND = { 0.42, 0.26, 0.11 }       -- band behind the race names (both factions)
local FIELD = { 0.13, 0.08, 0.05, 0.92 } -- inside of the name fields
local RIM = { 0.86, 0.66, 0.32 }        -- brass edge of the name fields

local function Apply()
  for i = 1, 200 do
    local b = _G["CharCreateRaceButton" .. i]
    if not b then break end
    if b.Shadow then b.Shadow:SetVertexColor(BAND[1], BAND[2], BAND[3]) end
  end
  for _, edit in ipairs({ CharacterCreateNameEdit, CharacterCreateSecondNameEdit }) do
    if edit and edit.SetBackdropColor then
      edit:SetBackdropColor(FIELD[1], FIELD[2], FIELD[3], FIELD[4])
      edit:SetBackdropBorderColor(RIM[1], RIM[2], RIM[3])
    end
  end
  if CharCreateCustomizationFrameBanner then CharCreateCustomizationFrameBanner:SetVertexColor(RIM[1], RIM[2], RIM[3]) end
end

-- CoA colours these again whenever race, faction or step change; a light watcher puts ours back
local watch = CreateFrame("Frame", nil, CharacterCreate or GlueParent)
local wait = 0
watch:SetScript("OnUpdate", function(self, elapsed)
  wait = wait + elapsed
  if wait < 0.2 then return end
  wait = 0
  if CharacterCreate and not CharacterCreate:IsVisible() then return end
  pcall(Apply)
end)
