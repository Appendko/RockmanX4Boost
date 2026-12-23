-- Shows the BOOST logo on the title and "Now Loading" screens.
-- local logo = dofile("boost_logo.lua")("jp" or "us"). Call logo.update(on) once per frame and logo.update(false) before the script stops.
--
-- Title: the picture table at TITLE holds (count, start) per picture and 4 bytes per tile (palette/page, tile, dx, dy).
--   Picture 9 (the (R) or TM sign, drawn over the logo) is pointed at a longer copy of its list with the BOOST tiles added.
-- Loading: entry 1 of the sprite table (ROCKMAN / MEGAMAN) is pointed at a larger picture with BOOST in it.
--   That picture borrows a strip of the system texture page, only while the logo is on screen.
return function(version)
local M = {}
local dir = debug.getinfo(1, "S").source:match("^@(.*[/\\])") or ""
local D = dofile(dir .. "boost_logo_" .. version .. ".lua")
local C = ({
  -- sig: first two entries of the title picture table; old9: picture 9; tex_x: free texture space; entry: loading table; bufs: sprite packets
  jp = { sig = { 0x001F004A, 0x00690032 }, old9 = 0x00D70001, tex_x = 448, entry = 0x0EE6EC, bufs = { 0x149AA8, 0x153AA8 } },
  us = { sig = { 0x00230025, 0x0048002F }, old9 = 0x00B80001, tex_x = 512, entry = 0x0EE510, bufs = { 0x1499C8, 0x1539C8 } },
})[version]
local RAM, VRAM = "MainRAM", "GPURAM"

local function bytes(hex) local t = {} for h in hex:gmatch("%x%x") do t[#t + 1] = tonumber(h, 16) end return t end
for k, v in pairs(D) do D[k] = bytes(v) end
local r32 = function(a) return memory.read_u32_le(a, RAM) end
local w32 = function(a, v) memory.write_u32_le(a, v, RAM) end
local function rect_write(x, y, row, data)          -- x in 16-bit units, row in bytes
  for i = 0, #data // row - 1 do
    memory.write_bytes_as_array((y + i) * 2048 + x * 2, { table.unpack(data, i * row + 1, (i + 1) * row) }, VRAM)
  end
end
local function rect_read(x, y, row, rows)
  local t = {}
  for i = 0, rows - 1 do
    local r = memory.read_bytes_as_array((y + i) * 2048 + x * 2, row, VRAM)
    table.move(r, 1, row, #t + 1, t)
  end
  return t
end
local function same(a, b, n) for i = 1, n or #b do if a[i] ~= b[i] then return false end end return true end

-- Title -------------------------------------------------------------------------------------------
local TITLE, LIST, ENTRY9 = 0x178000, 0x1B7E00, 0x178024
local OLD, COUNT, START = C.old9, C.old9 & 0xFFFF, C.old9 >> 16
local NEW = (COUNT + #D.title_tiles // 4) | ((LIST - TITLE) // 4) << 16
local PAL = (480 * 1024 + 192) * 2                   -- two palettes, all black while the title is on
local function title(on)
  if r32(TITLE) ~= C.sig[1] or r32(TITLE + 4) ~= C.sig[2] then return end
  local now = r32(ENTRY9)
  if on and now == OLD then
    memory.write_bytes_as_array(LIST, memory.read_bytes_as_array(TITLE + START * 4, COUNT * 4, RAM), RAM)
    memory.write_bytes_as_array(LIST + COUNT * 4, D.title_tiles, RAM)
    w32(ENTRY9, NEW)
  elseif not on and now == NEW then
    w32(ENTRY9, OLD)
  end
  -- The menus use these palettes, so only fill them in when the title has just blacked them out.
  if on and memory.read_u32_le(PAL + 2, VRAM) == 0x80008000 and memory.read_u32_le(PAL + 34, VRAM) == 0x80008000 then
    rect_write(192, 480, 64, D.title_colours)
    rect_write(C.tex_x, 192, 48, D.title_pixels)
  end
end

-- Now Loading -------------------------------------------------------------------------------------
local ENTRY, E_OLD, E_NEW = C.entry, 0x02020570, 0x800307D0   -- tile, width, height, palette
local SX, SY, ROW, ROWS = 896, 464, 56, 48
local strip                                                    -- original pixels under our picture
-- The untouched X4 sprite must be in both packet buffers, in an unbroken run of 0x14-byte sprites from the start:
-- old packets stay in memory behind newer ones.
local function logo_visible()
  for _, buf in ipairs(C.bufs) do
    local found = false
    for i = 0, 3 do
      local a = buf + i * 0x14
      if r32(a) >> 24 ~= 4 or r32(a + 4) >> 24 ~= 0x65 then break end
      if r32(a + 8) == 0x00C00100 and r32(a + 12) & 0xFFFF == 0x7050 then found = true break end
    end
    if not found then return false end
  end
  return true
end
local function loading(on)
  local now = r32(ENTRY)
  if on and now == E_OLD and logo_visible() then
    local under = rect_read(SX, SY, ROW, ROWS)
    if not same(under, D.load_pixels) then strip = under end
    rect_write(SX, SY, ROW, D.load_pixels)
    rect_write(0, 488, 32, D.load_colours)
    w32(ENTRY, E_NEW)
  elseif now == E_NEW and not (on and logo_visible()) then
    w32(ENTRY, E_OLD)
    if strip then rect_write(SX, SY, ROW, strip) end
  end
end

function M.update(on) title(on) loading(on) end
return M
end
