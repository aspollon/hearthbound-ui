-- Hearthbound UI core: media paths, small helpers and the module list. Every module only restyles: the game's own
-- frames keep doing the work (secure buttons, unit updates), so other add-ons and combat behave as before.
HearthboundUI = HearthboundUI or {}
local HB = HearthboundUI
HB.MEDIA = "Interface\\AddOns\\HearthboundUI\\Media\\"
-- the used part of padded media pictures (left, right, top, bottom), measured when the media were cut
HB.UV = {
  UnitBars = { 0, 1, 0.11328125, 0.8828125 },
  NamePlate = { 0, 1, 0.0859375, 0.9140625 },
  ActionBoard = { 0, 1, 0.1484375, 0.84765625 },
  ActionBoardWide = { 0, 1, 0.21484375, 0.78515625 },
}
HB.modules = {}

function HB.Tex(parent, file, layer, uvKey)
  local t = parent:CreateTexture(nil, layer or "ARTWORK")
  t:SetTexture(HB.MEDIA .. file)
  local uv = uvKey and HB.UV[uvKey]
  if uv then t:SetTexCoord(uv[1], uv[2], uv[3], uv[4]) end
  return t
end

-- hides a texture for good: the game cannot show it again by setting a new file
function HB.Kill(region)
  if not region then return end
  region:SetAlpha(0)
  if region.Hide then region:Hide() end
  if region.SetTexture then region.SetTexture = function() end end
  region.Show = function() end
end

-- every texture under `frame` whose file path contains one of `patterns`
function HB.KillByFile(frame, patterns, depth)
  if not frame or (depth or 0) > 5 then return end
  for _, r in ipairs({ frame:GetRegions() }) do
    if r.GetObjectType and r:GetObjectType() == "Texture" then
      local file = (r:GetTexture() or ""):lower()
      for _, p in ipairs(patterns) do
        if file:find(p, 1, true) then HB.Kill(r) break end
      end
    end
  end
  for _, c in ipairs({ frame:GetChildren() }) do HB.KillByFile(c, patterns, (depth or 0) + 1) end
end

-- the font the kit's labels use: the game's own, outlined so it reads on wood
function HB.Font(fs, size)
  if not fs then return end
  local file = fs:GetFont()
  fs:SetFont(file or STANDARD_TEXT_FONT, size or 12, "OUTLINE")
  fs:SetShadowOffset(1, -1)
end

-- runs fn once after `delay` seconds: for frames that other code builds or re-anchors after login
local timers = CreateFrame("Frame")
local pending = {}
timers:SetScript("OnUpdate", function(_, e)
  for i = #pending, 1, -1 do
    local p = pending[i]
    p.t = p.t - e
    if p.t <= 0 then table.remove(pending, i); pcall(p.fn) end
  end
end)
function HB.After(delay, fn) table.insert(pending, { t = delay, fn = fn }) end

-- every texture region of one frame, its children left alone
function HB.KillRegions(frame, keep)
  if not frame then return end
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == "Texture" and r ~= keep then HB.Kill(r) end
  end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function()
  HearthboundUIDB = HearthboundUIDB or {}
  for _, m in ipairs(HB.modules) do
    local ok, err = pcall(m.Init)
    if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aHearthbound UI:|r " .. m.name .. ": " .. tostring(err)) end
  end
end)

function HB.Module(name, init) table.insert(HB.modules, { name = name, Init = init }) end
