-- ROCKMAN X4 / MEGA MAN X4 BOOST for BizHawk (JP + US)
-- Same gameplay as Ver 2016.08.14, with one address table per game version.

-- Settings ------------------------------------------------------------------------------------
local FULL_HP = false            -- keep HP full (for testing)
local REFILL_TANKS_FW2 = true    -- Final Weapon 2: refill subtanks between refights (from the 2023 PC version)
local BOOST_LOGO = true           -- show the BOOST logo on the title and loading screens

-- Game versions (offsets in MainRAM) ------------------------------------------------------------
local JP = {
  name = "Rockman X4 (Japan)",
  player_hp = 0x141A04, player_vis = 0x1419AB, player_vis2 = 0x141A34,
  bg_front = 0x141A93, bg_mid = 0x141AE7, bg_far = 0x141B3B, scroll = 0x141AD7,
  enemies = 0x13BFB0,            -- 13 enemy records of 0x9C bytes
  shots = 0x13F408,              -- enemy shots / parts, 0x9C bytes each
  fire_a = 0x14308C, fire_b = 0x14326C,   -- Volcano fireball timers, 0x30 apart
  state = 0x172278, stage = 0x172284, area = 0x172285, checkpoint = 0x172295,
  max_hp = 0x1722BE, tanks = 0x1722D3, tank_e1 = 0x1722D4, tank_e2 = 0x1722D5, tank_w = 0x1722D6,
  id_shift = 0,
}
local US = { name = "Mega Man X4 (USA)", id_shift = -0x13C }
for k, v in pairs(JP) do
  if US[k] == nil then US[k] = v - (v >= 0x170000 and 0xB8 or 0xE0) end
end
local GAMES = { ["5EE18966"] = JP, ["314E06A8"] = US }

local function detect()
  local g = GAMES[gameinfo.getromhash()]
  if g then return g end
  local n = gameinfo.getromname():lower()   -- other dumps: go by name
  if n:find("rockman") then return JP end
  if n:find("mega") and (n:find("usa") or n:find("(u)", 1, true)) then return US end
end
local G = detect()
if not G then error("X4 BOOST: this game is not supported (Rockman X4 JP / Mega Man X4 USA only)") end

-- Memory ------------------------------------------------------------------------------------------
local RAM = "MainRAM"
local function r8(a) return memory.read_u8(a, RAM) end
local function r16(a) return memory.read_u16_le(a, RAM) end
local function w8(a, v) memory.write_u8(a, v, RAM) end
local function w16(a, v) memory.write_u16_le(a, v & 0xFFFF, RAM) end
local function cap8(a, limit, v) if r8(a) > limit then w8(a, v or limit) end end
local function swap16(a, map) local v = map[r16(a)] if v then w16(a, v) end end

-- Enemy record fields
local KIND, F0F, HSPD, VSPD, F2D, ID, T1, HP = 0x02, 0x0F, 0x22, 0x26, 0x2D, 0x30, 0x44, 0x5C
local T2, COUNT, T3, ACT84, F85, ACT88, ACT8A = 0x7C, 0x7E, 0x83, 0x84, 0x85, 0x88, 0x8A
local F8C, F8D, F8E, F8F, F90, F96 = 0x8C, 0x8D, 0x8E, 0x8F, 0x90, 0x96

-- Cooldown timers: the core of the mod
local function timer1(e) cap8(e + T1, 0x02, 0x01) end
local function timer2(e) if r16(e + T2) > 0x0F then w16(e + T2, 0x01) end end
local function timer3(e)
  local t = r8(e + T3)
  if t > 0x12 and t ~= 0x80 and t ~= 0xFF then w8(e + T3, 0x01) end
end
local function timers(e) timer1(e) timer2(e) timer3(e) end
local function timers_if_alive(e) if r8(e + HP) ~= 0 then timers(e) end end

-- Player ------------------------------------------------------------------------------------------
local function fill_hp() w8(G.player_hp, r8(G.max_hp)) end
local function fill_tanks()
  local owned = r8(G.tanks)
  if owned & 0x10 ~= 0 then w8(G.tank_e1, 0x20) end
  if owned & 0x20 ~= 0 then w8(G.tank_e2, 0x20) end
  if owned & 0x40 ~= 0 then w8(G.tank_w, 0x20) end
end
local function show_background(v) w8(G.bg_front, v) w8(G.bg_mid, v) end
local function show_player(v)
  w8(G.player_vis, v)
  if v == 0 then w8(G.player_vis2, 0) end
end

-- Bosses (only in the first enemy record), by JP enemy ID ------------------------------------------
local ball_count, fish_count, spider_started, snow_started = 0, 0, false, false
local BOSS = {}

BOSS[0x80105950] = function(e)               -- Final Sigma
  if r8(e + HP) == 0 then return end
  local form, set = r8(e + F96), r8(e + F8D) -- form 0 = gun; set = which heads appear
  if form == 0 then                          -- gun: always with the blue head, skip its entrance
    local phase = r8(e + F8C)
    w8(e + F8D, 2)
    if phase == 0 then w8(e + F8C, 2) end
  end
  if set < 6 then timers(e) else             -- big head: timer 2 runs at double speed instead
    timer1(e) timer3(e)
    local t = r16(e + T2)
    if t > 0x0F then w16(e + T2, t - 1) end
  end
end
BOSS[0x800FF640] = function(e)               -- Web Spider: wait for the fight to start
  if spider_started then timers(e) cap8(e + T2, 0x01) end
  local hp = r8(e + HP)
  if hp == 0 then spider_started = false elseif hp == 0x30 then spider_started = true end
end
BOSS[0x801020CC] = timers_if_alive           -- Split Mushroom
BOSS[0x80103558] = timers_if_alive           -- Magma Dragoon
BOSS[0x80101BA8] = function(e)               -- Storm Owl
  local act, frame = r8(e + ACT8A), emu.framecount()
  if act == 7 then                           -- wind balls: seven in a row
    w8(e + F8E, 0x01)
    if r8(e + F8D) == 3 then
      ball_count = ball_count + 1
      w8(e + F8D, ball_count < 5 and 2 or 4)
    end
    if frame % 8 == 0 then timers(e) end
  else
    ball_count = 0
  end
  if (act >= 3 and act <= 6) or act == 8 or act == 12 then timers(e) end
  if act == 9 and frame % 10 == 0 then w8(e + F90, (r8(e + F90) + 1) % 16) end   -- fan
end
BOSS[0x801013D8] = function(e)               -- Frost Walrus
  local act, f = r8(e + ACT88), emu.framecount() % 120
  timer1(e) timer3(e)
  w8(e + ACT88, f < 30 and 0x8E or f < 60 and 0x92 or 0x9E)
  if act == 0x9E or act == 0xA5 then         -- ice breath
    w8(e + COUNT, 0x10)
    w8(G.shots + 0x88, 0x01)
    local t = r8(e + T2)
    if t > 0x41 then w8(e + T2, 0x41) elseif t > 0x39 then w8(e + T2, 0x01) end
  end
  local h = r16(e + HSPD)
  if h > 0xFF00 then w16(e + HSPD, -4) elseif h > 0 then w16(e + HSPD, 4) end
end
BOSS[0x80100DC0] = function(e)               -- Jet Stingray: dashes get faster as HP drops
  local act, hp = r8(e + ACT84), r8(e + HP)
  local speed = hp > 12 and (9 + (48 - hp) * 9 // 36) or 18
  if act == 0xE2 then swap16(e + VSPD, { [0xFFF7] = -speed, [0x0009] = speed }) end
  swap16(e + HSPD, { [0x0006] = speed, [0xFFFA] = -speed })
  local arc = r8(e + F2D)
  if arc == 0xBE then
    if emu.framecount() % 8 == 0 then w16(e + VSPD, r16(e + VSPD) + 1) end
    swap16(e + HSPD, { [0x0005] = speed, [0xFFFB] = -speed })
  elseif arc == 0x30 then
    swap16(e + VSPD, { [0xFFFE] = 0xFFEF })
  end
  if act == 0xC9 or act == 0xD1 then w8(e + ACT84, 0xE1) w8(e + COUNT, 0) end
  local fish = r8(e + COUNT)
  if fish == 3 then fish_count = 0
  elseif fish == 1 then                      -- release more fish
    fish_count = fish_count + 1
    w8(e + COUNT, fish_count == 8 and 0 or 2)
  end
  timers(e)
end
BOSS[0x80103C84] = function(e)               -- Iris
  timers(e)
  cap8(e + F85, 0xC0)                        -- time before the beam
  w8(e + ACT84, 0)                           -- number of drones
end
BOSS[0x801043CC] = function(e)               -- Sigma 1 (cloak) and 2 (scythe)
  if r8(e + KIND) ~= 0 then w8(e + F8F, math.random(0, 2)) return end
  timers(e)
  local n = r8(e + F8C)
  if n == 0 then ball_count = 0
  elseif n == 2 then
    ball_count = ball_count + 1
    w8(e + F8C, ball_count > 50 and 2 or 1)
  end
end
BOSS[0x800FAEA4] = function(e)               -- Sky Lagoon boss
  timers(e)
  local h = r16(e + HSPD)
  if h == 0x0008 then w16(e + HSPD, 0x0010) w16(e + VSPD, -2)
  elseif h == 0xFFF7 then w16(e + HSPD, 0xFFF0) w16(e + VSPD, -2) end
  swap16(e + HSPD, { [0x0001] = 0x0008, [0xFFFF] = 0xFFF7 })
end
BOSS[0x800FFA54] = function(e)               -- Military Train mid-boss: faster spikes
  timers(e)
  for i = 0, 2 do swap16(G.shots + i * 0x9C + HSPD, { [0xFFFC] = 0xFFFA, [0x0006] = 0x0009, [0xFFFE] = 0xFFFD }) end
end
BOSS[0x800FC3F0] = function(e)               -- Snow Base mid-boss
  local hp = r8(e + HP)
  if hp == 0x30 then snow_started = true elseif hp == 0 then snow_started = false end
  if snow_started then
    timer1(e) timer3(e)
    w8(e + F0F, 0x08)
    if r16(e + HSPD) > 0xF000 then w16(e + HSPD, 0xFFFA) end
  end
end
BOSS[0x800FE020] = function(e)               -- Bio Laboratory mid-boss
  cap8(e + T2, 0x1E)
  swap16(e + VSPD, { [0x0004] = 0x0007, [0x0006] = 0x0000 })
  swap16(e + HSPD, { [0x0004] = 0x0008, [0x0007] = 0x0001, [0xFFFC] = 0xFFF8, [0xFFF9] = 0xFFFF })
end

-- Normal enemies with extra changes, by JP enemy ID
local ENEMY = {
  [0x80104D9C] = function(e) cap8(e + F8C, 0x01) end,                                  -- large mech
  [0x800FCBC4] = function(e) cap8(e + ACT84, 0x02, 0x01) end,                          -- hive
  [0x800FBC88] = function(e) swap16(e + HSPD, { [0x0001] = 0x0005, [0xFFFF] = 0xFFFB }) end, -- small soldier
  [0x800FDE44] = function(e) swap16(e + HSPD, { [0x0003] = 0x0009, [0xFFFD] = 0xFFF7 }) end, -- bat
}

-- Stages ------------------------------------------------------------------------------------------
local function stage_effects(hp)
  local stage, area, cp = r8(G.stage), r8(G.area), r8(G.checkpoint)
  local blink = emu.framecount() % 120 < 60
  if stage == 0x04 and (area ~= 1 or cp ~= 3) then          -- Volcano: more fireballs
    for i = 0, 1 do cap8(G.fire_a + i * 0x30, 0x17) end
    for i = 0, 20 do cap8(G.fire_b + i * 0x30, 0x17) end
  elseif stage == 0x06 and area == 0 and hp > 0 then        -- Cyber Space: blinking
    if cp == 0 or cp == 4 then show_background(blink and 1 or 0) end
    if cp == 2 or cp == 4 then show_player(blink and 0 or 1) end
  elseif stage == 0x05 and cp == 0 then                     -- Marine Base: faster ride
    w8(G.scroll, 0x09)
  elseif stage == 0x0D then                                 -- stage select
    fill_tanks()
  elseif stage == 0x0C and area == 0 and (cp < 2 or cp > 9) then -- between the refights
    fill_hp()
    if REFILL_TANKS_FW2 then fill_tanks() end
  end
end

local function boost_frame()
  if FULL_HP then fill_hp() end
  local hp = r8(G.player_hp)
  stage_effects(hp)
  if hp == 0 then fill_tanks() end
  for i = 0, 12 do
    local e = G.enemies + i * 0x9C
    local id = memory.read_u32_le(e + ID, RAM) - G.id_shift
    local boss = i == 0 and BOSS[id]
    if boss then boss(e) else
      timers(e)
      if ENEMY[id] then ENEMY[id](e) end
    end
  end
end

-- Lights out ----------------------------------------------------------------------------------------
-- From x4boost-turn_off_the_light_V2.lua (2018): floors and walls are hidden, the far background stays.
local shown = {}                     -- what the game had in each layer switch before we cleared it
local function lights_on()
  for a, v in pairs(shown) do
    if r8(a) == 0 then w8(a, v) end
    shown[a] = nil
  end
end
local function lights_out()
  local stage, area = r8(G.stage), r8(G.area)
  if r8(G.state) ~= 6 or stage > 0x0C then lights_on() return end    -- only while playing a stage
  local function hide(a)
    local v = r8(a)
    if v ~= 0 then shown[a] = v w8(a, 0) end
  end
  hide(G.bg_front) hide(G.bg_mid)
  if stage == 0x02 and area == 1 then hide(G.bg_far) end              -- Snow Base 2: the far layer gives the floor away
end

-- Main loop ---------------------------------------------------------------------------------------
print("X4 BOOST - " .. G.name)
print("Press Ctrl+A to switch BOOST ON/OFF, Ctrl+L for lights out.")
local boost, light_off, was_down, was_l = true, false, false, false
local logo
if BOOST_LOGO then
  local dir = debug.getinfo(1, "S").source:match("^@(.*[/\\])") or ""
  local ok, m = pcall(function() return dofile(dir .. "boost_logo.lua")(G == JP and "jp" or "us") end)
  if ok then
    logo = m
    event.onexit(function() pcall(logo.update, false) end, "x4boost_logo")
  else print("BOOST logo not loaded: " .. tostring(m)) end
end
event.onexit(function() pcall(lights_on) end, "x4boost_light")
print("BOOST ON, May the E-tanks be with you. GOOD LUCK.")
while true do
  local k = input.get()
  local ctrl = k["Ctrl"] or k["LeftCtrl"] or k["RightCtrl"] or k["control"]
  local down, l_down = ctrl and k["A"] or false, ctrl and k["L"] or false
  if down and not was_down then
    boost = not boost
    print(boost and "BOOST ON, May the E-tanks be with you. GOOD LUCK." or "Boost OFF, welcome back to normal world!")
  end
  if l_down and not was_l then
    light_off = not light_off
    if not light_off then
      -- also after loading a state that was saved in the dark; the game starts every area with all layers on
      if r8(G.state) == 6 and r8(G.stage) <= 0x0C then
        for _, a in ipairs { G.bg_front, G.bg_mid, G.bg_far } do shown[a] = shown[a] or 1 end
      end
      lights_on()
    end
    print(light_off and "NoLight ON, May the psycho-reader be with you. GOOD LUCK." or "NoLight OFF, welcome back to normal world!")
  end
  was_down, was_l = down, l_down
  if boost then boost_frame() end
  if light_off then lights_out() end
  if logo then logo.update(boost) end
  emu.frameadvance()
end
