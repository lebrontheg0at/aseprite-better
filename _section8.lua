-- ---------------------------------------------------------------------------
-- 8. Pixelate (downscale to pixel art with palette mining)
-- ---------------------------------------------------------------------------
--
-- Turns a large smooth illustration into small pixel art, reverse-engineered
-- from six reference pairs (1152x808 -> 345x240).  The pipeline, all of it
-- derivable from the source image alone:
--
--   1  cell grid       sx = srcW/outW, sy = srcH/outH  (independent factors)
--   2  near-white band min channel >= 252 -> pure white
--                      min channel >= 240 -> the second white
--   3  palette mining from the SOURCE:
--        HIST[c] = exact pixel count of colour c
--        VOTE[c] = for every cell, the colour that occurs most often inside
--                  that cell gets one vote - real regions win hundreds of
--                  votes even on a handful of source pixels, anti-aliasing
--                  dust wins none
--        palette = (greedy by VOTE, merge radius MR_VOTE)
--                  union (greedy by HIST, merge radius MR_HIST)
--   4  per cell: the mode of the palette labels inside the cell
--   5  black contour: a cell that contains a source pixel darker than DARK_T
--      AND whose label differs from a 4-neighbour's becomes black
--
-- Every step is plain integer arithmetic on one pass over the image, so it
-- runs inside Aseprite without any library.

-- squared RGB distance
local function rgb_d2(a, b)
  local dr = a[1] - b[1]
  local dg = a[2] - b[2]
  local db = a[3] - b[3]
  return dr * dr + dg * dg + db * db
end

-- Reads the pixels of one cel into flat r/g/b arrays plus a luminance array.
local function read_cel(img)
  local w, h = img.width, img.height
  local n = w * h
  local r, g, b, a = {}, {}, {}, {}
  local lum = {}
  for y = 0, h - 1 do
    local row = y * w
    for x = 0, w - 1 do
      local v = img:getPixel(x, y)
      local i = row + x + 1
      r[i], g[i], b[i], a[i] = pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v), pc.rgbaA(v)
      lum[i] = 0.299 * r[i] + 0.587 * g[i] + 0.114 * b[i]
    end
  end
  return { w = w, h = h, n = n, r = r, g = g, b = b, a = a, lum = lum }
end

-- Near-white band: collapses the many near-white anti-aliasing shades onto the
-- two whites the reference art uses.
local function whiten_pixel(r, g, b)
  local mn = math.min(r, g, b)
  if mn >= 252 then return 255, 255, 255 end
  if mn >= 240 then return 255, 254, 255 end
  return r, g, b
end

-- Mined palette: {c1, c2, ...} where each entry is {r, g, b}.
local opts_pp = nil

--- Mines the palette from a cel.
-- attentionSets: hist (exact colour counts) and votes (per-cell mode votes).
local function mine_palette(px, cfg, out_w, out_h)
  local w, h, n = px.w, px.h, px.n

  -- exact-colour histogram on the whitened image
  local hist, hcols = {}, {}
  local wc = {}
  for i = 1, n do
    local r, g, b = whiten_pixel(px.r[i], px.g[i], px.b[i])
    wc[i] = (r * 65536 + g * 256 + b)
    local k = wc[i]
    if hist[k] then
      hist[k] = hist[k] + 1
    else
      hist[k] = 1
      hcols[#hcols + 1] = k
    end
  end

  -- per-cell vote: the exact colour that dominates a cell gets +1
  local sx, sy = w / out_w, h / out_h
  local votes = {}
  for cy = 0, out_h - 1 do
    local y0 = math.floor(cy * sy)
    local y1 = math.min(h, math.floor((cy + 1) * sy))
    if y1 <= y0 then y1 = math.min(h, y0 + 1) end
    for cx = 0, out_w - 1 do
      local x0 = math.floor(cx * sx)
      local x1 = math.min(w, math.floor((cx + 1) * sx))
      if x1 <= x0 then x1 = math.min(w, x0 + 1) end
      local cnt, best, bestn = {}, nil, 0
      for y = y0, y1 - 1 do
        local row = y * w
        for x = x0, x1 - 1 do
          local k = wc[row + x + 1]
          local c = (cnt[k] or 0) + 1
          cnt[k] = c
          if c > bestn then bestn = c; best = k end
        end
      end
      if best then votes[best] = (votes[best] or 0) + 1 end
    end
  end

  local function unpack_key(k)
    return math.floor(k / 65536) % 256, math.floor(k / 256) % 256, k % 256
  end

  -- greedy selection by a weight table
  local function greedy(weight, want, merge)
    local keys = {}
    for k in pairs(weight) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
      local wa, wb = weight[a], weight[b]
      if wa ~= wb then return wa > wb end
      return a < b
    end)
    local kept, r2 = {}, merge * merge
    for _, k in ipairs(keys) do
      if #kept >= want then break end
      local r, g, b = unpack_key(k)
      local ok = true
      if r2 > 0 then
        for _, c in ipairs(kept) do
          if rgb_d2({ r, g, b }, c) <= r2 then ok = false break end
        end
      end
      if ok then kept[#kept + 1] = { r, g, b } end
    end
    return kept
  end

  local by_vote = greedy(votes, cfg.n_vote, cfg.merge_vote)
  local by_hist = greedy(hist, cfg.n_hist, cfg.merge_hist)

  -- union, dropping duplicates
  local pal = {}
  local function add(c)
    for _, e in ipairs(pal) do
      if e[1] == c[1] and e[2] == c[2] and e[3] == c[3] then return end
    end
    pal[#pal + 1] = c
  end
  for _, c in ipairs(by_vote) do add(c) end
  for _, c in ipairs(by_hist) do add(c) end

  -- make sure the two anchors the black/white steps rely on exist
  add({ 255, 255, 255 })
  add({ 0, 0, 0 })
  return pal
end

local function nearest_pal(pal, r, g, b)
  local best, bd = 1, math.huge
  local t = { r, g, b }
  for i = 1, #pal do
    local d = rgb_d2(t, pal[i])
    if d < bd then bd = d; best = i end
  end
  return best
end

--- Runs the pixelate pipeline on a cel and returns a new Image plus the report.
local function pixelate_cel(px, cfg, out_w, out_h)
  local w, h, n = px.w, px.h, px.n

  -- label the whole source with the palette (one pass, cached per colour key)
  local pal = mine_palette(px, cfg, out_w, out_h)
  local cache = {}
  local lab = {}
  for i = 1, n do
    local k = px.r[i] * 65536 + px.g[i] * 256 + px.b[i]
    local wi = cache[k]
    if wi == nil then
      local r, g, b = whiten_pixel(px.r[i], px.g[i], px.b[i])
      wi = nearest_pal(pal, r, g, b)
      cache[k] = wi
    end
    lab[i] = wi
  end

  local sx, sy = w / out_w, h / out_h
  local out = Image(out_w, out_h)
  local dark = cfg.dark_T

  -- cell bounds reused for the neighbour test
  local cell_lab = {}
  for cy = 0, out_h - 1 do
    local y0 = math.floor(cy * sy)
    local y1 = math.min(h, math.floor((cy + 1) * sy))
    if y1 <= y0 then y1 = math.min(h, y0 + 1) end
    for cx = 0, out_w - 1 do
      local x0 = math.floor(cx * sx)
      local x1 = math.min(w, math.floor((cx + 1) * sx))
      if x1 <= x0 then x1 = math.min(w, x0 + 1) end
      -- mode of the labels inside the cell
      local cnt, best, bestn = {}, nil, 0
      local has_dark = false
      for y = y0, y1 - 1 do
        local row = y * w
        for x = x0, x1 - 1 do
          local i = row + x + 1
          local l = lab[i]
          local c = (cnt[l] or 0) + 1
          cnt[l] = c
          if c > bestn then bestn = c; best = l end
          if not has_dark and px.lum[i] < dark then has_dark = true end
        end
      end
      cell_lab[cy * out_w + cx + 1] = { lab = best or 1, dark = has_dark }
    end
  end

  for cy = 0, out_h - 1 do
    for cx = 0, out_w - 1 do
      local idx = cy * out_w + cx + 1
      local cell = cell_lab[idx]
      local li = cell.lab
      -- black contour: dark source inside the cell and a differing neighbour
      if cell.dark then
        local bd = false
        local function differs(nx, ny)
          if nx < 0 or nx >= out_w or ny < 0 or ny >= out_h then return false end
          return cell_lab[ny * out_w + nx + 1].lab ~= li
        end
        if differs(cx - 1, cy) or differs(cx + 1, cy)
          or differs(cx, cy - 1) or differs(cx, cy + 1) then
          bd = true
        end
        if bd then li = #pal end -- the appended {0,0,0}
      end
      -- resolve to the palette index of black when the contour fired
      local col
      if cell.dark and li == #pal then
        col = pal[#pal]
      else
        col = pal[li]
      end
      out:putPixel(cx, cy, pc.rgba(col[1], col[2], col[3], 255))
    end
  end
  return out, #pal, w, h
end

-- Public entry point -------------------------------------------------------

--- Pixelates the active cel into a NEW sprite of the given size.
-- opts fields: out_w, out_h (target size), dark_T, merge_vote, merge_hist,
--              n_vote, n_hist
-- Returns { w, h, colors } or nil + message key.
function pixelate(opts)
  local spr = app.activeSprite
  if not spr then return nil, "no_sprite" end
  local layer = app.activeLayer
  if not layer then return nil, "no_layer" end
  local frame = opts.frame or app.frame
  local cel = layer:cel(frame)
  if not cel then return nil, "no_cel" end

  local out_w = math.max(1, math.floor(opts.out_w or 345))
  local out_h = math.max(1, math.floor(opts.out_h or 240))
  local cfg = {
    dark_T = opts.dark_T or 50,
    merge_vote = opts.merge_vote or 38,
    merge_hist = opts.merge_hist or 24,
    n_vote = opts.n_vote or 40,
    n_hist = opts.n_hist or 14,
  }

  local px = read_cel(cel.image)
  local img, ncol, sw, sh = pixelate_cel(px, cfg, out_w, out_h)

  local ns = Sprite(out_w, out_h)
  local nl = ns.layers[1]
  nl.name = ui_labels().pix_layer_name
  ns:newCel(nl, 1, img, Point(0, 0))

  return { w = out_w, h = out_h, colors = ncol, src_w = sw, src_h = sh }
end
