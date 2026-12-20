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
  ActionBoardWide = { 0, 1, 0.214844, 0.785156 },
  Backpack = { 0.015625, 0.984375, 0, 1 },
  BagWindow = { 0.0878906, 0.912109, 0, 1 },
  CastBar = { 0, 1, 0.125, 0.867188 },
  ChatPanelBottom = { 0, 1, 0.0625, 0.929688 },
  ChatPanelTop = { 0, 1, 0.164062, 0.833984 },
  ChatTab = { 0, 1, 0.09375, 0.90625 },
  ChatTabOn = { 0, 1, 0.109375, 0.875 },
  DialogPanel = { 0, 1, 0.177734, 0.820312 },
  LootWindow = { 0.0078125, 0.992188, 0, 1 },
  MerchantWindow = { 0.113281, 0.886719, 0, 1 },
  NameplateRail = { 0, 1, 0.125, 0.84375 },
  PartyFrame = { 0, 1, 0.125, 0.871094 },
  QuestWindow = { 0, 1, 0.139648, 0.860352 },
  ToTFrame = { 0.0859375, 0.910156, 0, 1 },
  Tooltip = { 0, 1, 0.21875, 0.78125 },
  XPBar = { 0, 1, 0.1875, 0.804688 },
}
for k, v in pairs({
  Micro_KeyRing = { 0, 1.000000, 0, 1.000000 },
  Micro_Ascension = { 0, 1.000000, 0, 1.000000 },
  Micro_Trials = { 0, 1.000000, 0, 1.000000 },
  Micro_Neighborhood = { 0, 1.000000, 0, 1.000000 },
  MailWindow = { 0, 0.800781, 0, 0.530273 },
  BankWindow = { 0, 0.792969, 0, 0.890625 },
  LetterSheet = { 0, 0.664062, 0, 0.912109 },
  TrainerWindow = { 0, 0.574219, 0, 0.705078 },
  TaxiFrame = { 0, 0.792969, 0, 0.693359 },
  AuctionWindow = { 0, 0.865234, 0, 0.681641 },
  GameMenuPost = { 0, 0.800781, 0, 0.833984 },
  LFGWindow = { 0, 0.738281, 0, 0.880859 },
  RosterWindow = { 0, 0.705078, 0, 0.806641 },
  TalentWindow = { 0, 0.939453, 0, 0.796875 },
  AchievementWindow = { 0, 0.565430, 0, 0.744141 },
  PlainWindow = { 0, 0.541016, 0, 0.748047 },
  RollTray = { 0, 0.710938, 0, 0.871094 },
}) do HB.UV[k] = v end
HB.modules = {}

function HB.Tex(parent, file, layer, uvKey)
  local t = parent:CreateTexture(nil, layer or "ARTWORK")
  t:SetTexture(HB.MEDIA .. file)
  local uv = uvKey and HB.UV[uvKey]
  if uv then t:SetTexCoord(uv[1], uv[2], uv[3], uv[4]) end
  return t
end

-- a picture of the kit at its used box; `u0..v1` pick a part of it in fractions of that box (default all)
function HB.Art(parent, file, layer, u0, u1, v0, v1)
  local t = parent:CreateTexture(nil, layer or "ARTWORK")
  t:SetTexture(HB.MEDIA .. file)
  local b = HB.UV[file] or { 0, 1, 0, 1 }
  local function U(f) return b[1] + (b[2] - b[1]) * f end
  local function V(f) return b[3] + (b[4] - b[3]) * f end
  t:SetTexCoord(U(u0 or 0), U(u1 or 1), V(v0 or 0), V(v1 or 1))
  return t
end

-- puts `region` on the part of `art` given in fractions of the art's size (as measured on the kit picture)
function HB.Into(region, art, fx0, fy0, fx1, fy1)
  local w, h = art:GetWidth(), art:GetHeight()
  region:ClearAllPoints()
  region:SetPoint("TOPLEFT", art, "TOPLEFT", fx0 * w, -fy0 * h)
  region:SetPoint("BOTTOMRIGHT", art, "TOPLEFT", fx1 * w, -fy1 * h)
end

-- a kit frame in nine pieces that keeps its corners at `edge` pixels whatever size `owner` has; cx, cy = the
-- corner's share of the picture's width and height
function HB.Nine9(owner, file, edge, cx, cy, layer, inset)
  local p, cuts = {}, { { 0, cx }, { cx, 1 - cx }, { 1 - cx, 1 } }
  local rows = { { 0, cy }, { cy, 1 - cy }, { 1 - cy, 1 } }
  for r = 1, 3 do for c = 1, 3 do
    local t = HB.Art(owner, file, layer or "BACKGROUND", cuts[c][1], cuts[c][2], rows[r][1], rows[r][2])
    p[(r - 1) * 3 + c] = t
  end end
  local i = inset or 0
  local ex, ey = edge, edge   -- cx, cy are chosen so the corner is square on the picture
  p[1]:SetPoint("TOPLEFT", owner, "TOPLEFT", -i, i); p[1]:SetSize(ex, ey)
  p[3]:SetPoint("TOPRIGHT", owner, "TOPRIGHT", i, i); p[3]:SetSize(ex, ey)
  p[7]:SetPoint("BOTTOMLEFT", owner, "BOTTOMLEFT", -i, -i); p[7]:SetSize(ex, ey)
  p[9]:SetPoint("BOTTOMRIGHT", owner, "BOTTOMRIGHT", i, -i); p[9]:SetSize(ex, ey)
  p[2]:SetPoint("TOPLEFT", p[1], "TOPRIGHT"); p[2]:SetPoint("BOTTOMRIGHT", p[3], "BOTTOMLEFT")
  p[8]:SetPoint("TOPLEFT", p[7], "TOPRIGHT"); p[8]:SetPoint("BOTTOMRIGHT", p[9], "BOTTOMLEFT")
  p[4]:SetPoint("TOPLEFT", p[1], "BOTTOMLEFT"); p[4]:SetPoint("BOTTOMRIGHT", p[7], "TOPRIGHT")
  p[6]:SetPoint("TOPLEFT", p[3], "BOTTOMLEFT"); p[6]:SetPoint("BOTTOMRIGHT", p[9], "TOPRIGHT")
  p[5]:SetPoint("TOPLEFT", p[1], "BOTTOMRIGHT"); p[5]:SetPoint("BOTTOMRIGHT", p[9], "TOPLEFT")
  return p
end

-- a long kit bar in three pieces: its end caps keep their shape, the middle stretches
function HB.Three(owner, file, cap, layer)
  local l = HB.Art(owner, file, layer, 0, cap, 0, 1)
  local m = HB.Art(owner, file, layer, cap, 1 - cap, 0, 1)
  local r = HB.Art(owner, file, layer, 1 - cap, 1, 0, 1)
  return l, m, r
end

-- hides a texture or frame for good: shown again by the game, it is hidden right after
-- Hooks only, no replaced methods: the game calls Show on these from secure code (party, player and target frames),
-- and an add-on's own Show in its place taints that code ("prevented the call of PartyMemberFrame1:Show()").
-- Alpha is left to the game: the cast bar waits for its flash to reach full alpha before it fades out.
function HB.Kill(region)
  if not region then return end
  region:SetAlpha(0)
  if region.Hide then region:Hide() end
  if region.hbKilled then return end
  region.hbKilled = true
  if region.Show and region.Hide then
    hooksecurefunc(region, "Show", function(self)
      if not (self.IsProtected and self:IsProtected() and InCombatLockdown()) then self:Hide() end
    end)
  end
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

-- Other UI add-ons that rebuild the same parts. Two add-ons placing and dressing one frame fight over it (a bar
-- that jumps, old edges showing through): where another add-on owns a part, Hearthbound leaves it alone.
-- DragonUI: each of its modules can be switched off in its options, so ownership is read per module.
local function DragonOwns(...)
  local d = _G.DragonUI
  if not (d and d.IsModuleEnabled) then return false end
  for i = 1, select("#", ...) do
    local ok, on = pcall(d.IsModuleEnabled, d, (select(i, ...)))
    if ok and on then return true end
  end
  return false
end
-- part of Hearthbound -> what owns it elsewhere
local OWNERS = {
  ActionBars = function() return DragonOwns("mainbars") end,
  Bars = function() return DragonOwns("mainbars", "micromenu") end,
  UnitFrames = function() return DragonOwns("unitframe_layers") or _G.DragonUI ~= nil end,
  Party = function() return _G.DragonUI ~= nil end,
  CastBar = function() return _G.DragonUI ~= nil end,
  Auras = function() return DragonOwns("buffs", "auraborders") end,
  Minimap = function() return DragonOwns("minimap") end,
  MinimapButtons = function() return DragonOwns("minimap") end,
  Tooltip = function() return DragonOwns("tooltip") end,
  Nameplates = function() return DragonOwns("nameplates") end,
  Bags = function() return DragonOwns("bagster", "bags_skin") end,
  Chat = function() return DragonOwns("chatmods") end,
  -- single windows inside the Windows module
  Merchant = function() return DragonOwns("merchant") end,
  QuestDialog = function() return DragonOwns("questdialog") end,
  Loot = function() return DragonOwns("loot_skin") end,
}
function HB.Owned(part)
  local f = OWNERS[part]
  return f and f() or false
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function()
  HearthboundUIDB = HearthboundUIDB or {}
  local left = {}
  for _, m in ipairs(HB.modules) do
    if HB.Owned(m.name) then left[#left + 1] = m.name end
  end
  if #left > 0 and not HearthboundUIDB.quietOwners then
    DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aHearthbound UI:|r another UI add-on (DragonUI) already styles " ..
      table.concat(left, ", ") .. "; Hearthbound leaves those to it.")
  end
  for _, m in ipairs(HB.modules) do
    local ok, err = true, nil
    if not HB.Owned(m.name) then ok, err = pcall(m.Init) end
    if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cffd8a24aHearthbound UI:|r " .. m.name .. ": " .. tostring(err)) end
  end
end)

function HB.Module(name, init) table.insert(HB.modules, { name = name, Init = init }) end
