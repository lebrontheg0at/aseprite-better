-- Aseprite Better
-- Quality-of-life commands for Aseprite:
--   1. Toggle the visibility of the bottom-most layer (Layer 1)
--   2. Drop shadow generator (hard/soft, new layer or merged, palette-aware)
--
-- Both commands follow the Aseprite UI language (Chinese or English).

local pc = app.pixelColor

-- ---------------------------------------------------------------------------
-- Shared helpers
-- ---------------------------------------------------------------------------

local function is_chinese()
  local lang = app.preferences.general.language or ""
  return lang:lower():find("^zh") ~= nil
end

local function ui_labels()
  if is_chinese() then
    return {
      -- bottom layer command
      toggle_title = "预览隐藏最底层（不改原图）",
      no_sprite = "没有打开的精灵。",
      no_layer = "请先选择一个图层。",
      -- drop shadow command
      shadow_title = "投影",
      about = "从当前图层的图形生成投影。",
      offset_x = "水平偏移",
      offset_y = "垂直偏移",
      softness = "柔化半径",
      color_mode = "颜色",
      mode_darken = "自动压暗",
      mode_custom = "自定义颜色",
      mode_palette = "吸附到调色板",
      custom_color = "阴影颜色",
      darken = "保留亮度 %",
      opacity = "不透明度 %",
      output = "输出到",
      out_layer = "新建图层（当前层下方）",
      out_merge = "合并到当前图层",
      scope = "作用范围",
      scope_cel = "当前帧",
      scope_frames = "当前图层所有帧",
      shadow_layer_name = "阴影",
      -- flatten colors command
      flatten_title = "扁平化",
      flatten_about = "把相近的颜色归并成同一个颜色，并清除半透明像素。",
      ft_tolerance = "相似色合并阈值",
      ft_black = "黑色阈值（0 = 关闭）",
      ft_black_hit = "吸附到纯黑 %d 个像素。",
      ft_clear = "清除半透明像素（0<不透明度<100%）",
      ft_indexed = "索引色模式暂不支持，请先转为 RGB 模式（精灵 → 色彩模式 → RGB）。",
      ft_summary = "扁平化完成：颜色 %d → %d，清除半透明像素 %d 个。",
      -- perfect pixel command
      pp_title = "完美像素（网格还原）",
      pp_about = "检测像素画的网格并逐格重新采样，把杂乱的边缘还原成干净的像素块。",
      pp_sampling = "采样方式",
      pp_s_majority = "多数聚类",
      pp_s_center = "中心采样",
      pp_s_median = "中位数",
      pp_grid = "网格大小",
      pp_g_auto = "自动检测",
      pp_g_manual = "手动指定",
      pp_grid_w = "横向格数",
      pp_grid_h = "纵向格数",
      pp_output = "输出到",
      pp_o_layer = "新建图层（放大回原尺寸）",
      pp_o_sprite = "新建精灵（真实像素尺寸）",
      pp_scope = "处理范围",
      pp_scope_layer = "当前图层",
      pp_layer_name = "完美像素",
      pp_fail = "网格检测失败：画面里找不到足够明显的像素边界。请改用「手动指定」格数。",
      pp_no_sel = "选区内没有像素。",
      pp_bad_size = "检测到的像素格 %.2f × %.2f px 超出合理范围（4～20 px），结果可能不对；可用手动指定。",
      pp_result_layer = "检测到像素格 %.2f × %.2f px，已在原尺寸上还原为 %d × %d 格。",
      pp_result_sprite = "检测到像素格 %.2f × %.2f px，已新建精灵 %d × %d。",
      pp_merge = "合并相近颜色（0 = 关闭）",
      pp_colors = "颜色 %d → %d。",
      -- redraw contour command
      ro_title = "重绘轮廓",
      ro_about = "检测所有细的深色轮廓线（灰黑/蓝黑等都算），统一为指定颜色和宽度；较宽的深色块保持不动。",
      ro_dark = "深色判定阈值（亮度 ≤）",
      ro_max_line = "轮廓最大宽度（更宽的深色块不处理）",
      ro_width = "轮廓宽度（px）",
      ro_color = "轮廓颜色",
      ro_output = "输出到",
      ro_o_replace = "替换当前图层",
      ro_o_layer = "新建图层（当前层上方）",
      ro_layer_name = "轮廓",
      ro_fail = "没有检测到符合条件的深色轮廓。可尝试调大深色判定阈值或轮廓最大宽度。",
      ro_summary = "已重绘 %d 条轮廓：宽度 %d px，轮廓 %d 像素，修整 %d 像素。",
      -- denoise command
      de_title = "去噪点",
      de_about = "把孤立的噪点像素替换成周围一致的颜色。只处理孤立像素，不做整体配色。",
      de_maxw = "噪点最大宽度 (px)",
      de_tol = "颜色接近阈值",
      de_summary = "去噪完成：替换 %d 个像素。",
      -- despeckle command
      ds_title = "降噪",
      ds_about = "把四周 8 个像素全都与它不同的孤立像素，换成周围出现最多的颜色（并列时取最深）。",
      ds_summary = "降噪完成：替换 %d 个像素。",
      -- pixelate command
      pix_title = "像素化",
      pix_about = "把插画缩小成像素画：自动从原图推导调色板，逐格取主色并重绘黑色描边。",
      pix_w = "输出宽度",
      pix_h = "输出高度",
      pix_orig = "按原图比例自动推算",
      pix_dark = "描边判定亮度阈值",
      pix_mv = "主色合并半径（细节）",
      pix_mh = "频次合并半径（大色块）",
      pix_nh = "大色块数量",
      pix_summary = "像素化完成：%d × %d，%d 色调色板。",
      pix_layer_name = "像素化",
      pix_err_size = "输出尺寸必须小于原图。",
    }
  end
  return {
    toggle_title = "Preview-hide Bottom Layer (source untouched)",
    no_sprite = "No sprite is open.",
    no_layer = "Select a layer first.",
    shadow_title = "Drop Shadow",
    about = "Generate a drop shadow from the active layer's artwork.",
    offset_x = "Offset X",
    offset_y = "Offset Y",
    softness = "Softness (px)",
    color_mode = "Color",
    mode_darken = "Darken artwork",
    mode_custom = "Custom color",
    mode_palette = "Snap to palette",
    custom_color = "Shadow color",
    darken = "Keep brightness %",
    opacity = "Opacity %",
    output = "Output",
    out_layer = "New layer (below current)",
    out_merge = "Merge into current layer",
    scope = "Scope",
    scope_cel = "Current frame",
    scope_frames = "All frames of current layer",
    shadow_layer_name = "Shadow",
    flatten_title = "Flatten Colors",
    flatten_about = "Merge similar colors into one and clear semi-transparent pixels.",
    ft_tolerance = "Color merge tolerance",
    ft_black = "Black threshold (0 = off)",
    ft_black_hit = "Snapped %d pixel(s) to pure black.",
    ft_clear = "Clear semi-transparent pixels (0 < alpha < 100%)",
    ft_indexed = "Indexed color mode is not supported. Convert to RGB first (Sprite → Color Mode → RGB).",
    ft_summary = "Flattened: %d colors → %d, cleared %d semi-transparent pixel(s).",
    pp_title = "Perfect Pixel (Grid Restore)",
    pp_about = "Detect the pixel grid and resample each cell, turning messy edges into clean pixel blocks.",
    pp_sampling = "Sampling",
    pp_s_majority = "Majority cluster",
    pp_s_center = "Center sample",
    pp_s_median = "Median",
    pp_grid = "Grid size",
    pp_g_auto = "Auto detect",
    pp_g_manual = "Manual",
    pp_grid_w = "Grid columns",
    pp_grid_h = "Grid rows",
    pp_output = "Output",
    pp_o_layer = "New layer (scaled back to canvas size)",
    pp_o_sprite = "New sprite (true pixel size)",
    pp_scope = "Source",
    pp_scope_layer = "Active layer",
    pp_layer_name = "Perfect Pixel",
    pp_fail = "Grid detection failed: no clear pixel boundaries were found. Use the manual grid size instead.",
    pp_no_sel = "The selection contains no pixels.",
    pp_bad_size = "Detected pixel size %.2f × %.2f px is outside the plausible range (4-20 px); the result may be wrong - consider the manual grid size.",
    pp_result_layer = "Detected %.2f × %.2f px per cell; restored to %d × %d cells at canvas size.",
    pp_result_sprite = "Detected %.2f × %.2f px per cell; created a new %d × %d sprite.",
    pp_merge = "Merge similar colors (0 = off)",
    pp_colors = "Colors %d → %d.",
    ro_title = "Redraw Contour",
    ro_about = "Detect thin dark contour lines (grey-black, blue-black, ...) and redraw them at one color and width; thicker dark blocks are left alone.",
    ro_dark = "Dark threshold (luminance ≤)",
    ro_max_line = "Max contour width (thicker dark blocks are skipped)",
    ro_width = "Contour width (px)",
    ro_color = "Contour color",
    ro_output = "Output",
    ro_o_replace = "Replace current layer",
    ro_o_layer = "New layer (above current)",
    ro_layer_name = "Contour",
    ro_fail = "No dark contour matched. Try raising the dark threshold or the max contour width.",
    ro_summary = "%d contour(s) redrawn at %d px: %d contour pixels, %d pixels adjusted.",
    de_title = "Denoise",
    de_about = "Replace isolated noise pixels with the surrounding colour. Only isolated pixels are touched; the palette is not quantised.",
    de_maxw = "Max noise size (px)",
    de_tol = "Colour similarity threshold",
    de_summary = "Denoise done: %d pixel(s) replaced.",
    ds_title = "Despeckle",
    ds_about = "Replace isolated pixels - all eight neighbours differ - with the most frequent surrounding colour (darkest on a tie).",
    ds_summary = "Despeckle done: %d pixel(s) replaced.",
    pix_title = "Pixelate",
    pix_about = "Downscale an illustration into pixel art: the palette is mined from the source, one dominant colour is taken per cell, and a black contour is redrawn.",
    pix_w = "Output width",
    pix_h = "Output height",
    pix_orig = "derive from the source aspect",
    pix_dark = "Contour luminance threshold",
    pix_mv = "Detail merge radius",
    pix_mh = "Block merge radius",
    pix_nh = "Block colour count",
    pix_summary = "Pixelated: %d × %d, %d-colour palette.",
    pix_layer_name = "Pixelate",
    pix_err_size = "The output size must be smaller than the source.",
  }
end

-- ---------------------------------------------------------------------------
-- 1. Preview-hide the bottom layer (visual only, never touches the source)
-- ---------------------------------------------------------------------------
--
-- Aseprite has no "preview visibility" layer flag: Layer.isVisible is written
-- into the file, so hiding the real bottom layer and then saving/exporting
-- produces a sprite that is missing that layer. To get a purely visual hide,
-- this command works on a thrown-away DuplicateSprite copy:
--   * first press  -> duplicate the active sprite, hide its bottom layer
--                     and activate the copy (exports of the preview see the
--                     hidden state; flatten() is deliberately NOT used because
--                     Aseprite merges hidden layers into the flatten result);
--                     the source sprite is never modified;
--   * second press -> close the preview copy and return to the source.
-- The source sprite's pixels, layers and saved file are untouched throughout.
-- sprite.layers is ordered bottom-to-top, so layers[1] is the bottom layer.

-- The preview copy is identified by this exact filename suffix.
local PREVIEW_SUFFIX = " [预览·隐藏底层]"

local function _is_preview_copy(spr)
  if not spr then return false end
  local name = spr.filename or ""
  return name:sub(-#PREVIEW_SUFFIX) == PREVIEW_SUFFIX
end

local function _close_preview_copy()
  -- find and close the preview copy (created by DuplicateSprite)
  for i = 1, #app.sprites do
    local s = app.sprites[i]
    if _is_preview_copy(s) then
      local src = nil
      -- the source is the sprite whose filename is the preview name minus suffix
      for j = 1, #app.sprites do
        local o = app.sprites[j]
        if o ~= s and o.filename == s.filename:sub(1, -#PREVIEW_SUFFIX - 1) then
          src = o
          break
        end
      end
      s:close()
      if src then app.activeSprite = src end
      return src ~= nil
    end
  end
  return false
end

local function _open_preview_copy(src)
  if not src then return false end
  app.activeSprite = src
  app.command.DuplicateSprite{}
  local dup = app.activeSprite
  if not dup or dup == src then return false end
  -- rename the copy unambiguously (DuplicateSprite appends " 复制")
  dup.filename = (src.filename or "Sprite") .. PREVIEW_SUFFIX
  local layers = dup.layers
  if layers and #layers > 0 then
    layers[1].isVisible = false
  end
  -- NOTE: do NOT flatten(): Aseprite's flatten merges hidden layers too, which
  -- would bake the bottom layer back into the preview. Leaving the copy
  -- layered means its export honours isVisible, exactly like the editor view.
  app.refresh()
  return true
end

-- Kept for compatibility with older scripts/tests: reports whether the
-- bottom layer of the given sprite is preview-hidden is meaningless on the
-- source, so this simply toggles the preview copy instead and returns
-- whether a preview is now active.
function toggle_bottom_layer(spr)
  local src = spr or app.activeSprite
  if not src then return false end
  if _is_preview_copy(src) then
    -- pressing Alt while on the preview closes it and returns to the source
    _close_preview_copy()
    return false
  end
  if _close_preview_copy() then
    return false
  end
  return _open_preview_copy(src)
end

-- True when a preview copy is currently open (used by the command to decide
-- whether to offer close-preview behaviour).
function preview_hide_active()
  for i = 1, #app.sprites do
    if _is_preview_copy(app.sprites[i]) then return true end
  end
  return false
end

-- ---------------------------------------------------------------------------
-- 2. Drop shadow
-- ---------------------------------------------------------------------------

-- Nearest palette entry to col (RGB distance), so palette-aware shadows keep
-- the sprite's indexed palette intact.
local function nearest_palette_color(spr, col)
  local pal = spr.palettes[1]
  local best, best_d = col, math.huge
  for i = 0, 255 do
    local ok, c = pcall(function() return pal:getColor(i) end)
    if not ok then break end
    local d = (c.red - col.red) ^ 2 + (c.green - col.green) ^ 2 + (c.blue - col.blue) ^ 2
    if d < best_d then
      best_d = d
      best = Color{ r = c.red, g = c.green, b = c.blue, a = 255 }
    end
  end
  return best
end

-- Separable box blur over a flat alpha array (clamped edges), radius r.
local function box_blur(alpha, w, h, r)
  if r < 1 then return alpha end
  local tmp = {}
  for y = 0, h - 1 do
    local row = y * w
    for x = 0, w - 1 do
      local sum, cnt = 0, 0
      for k = -r, r do
        local xx = x + k
        if xx < 0 then xx = 0 elseif xx > w - 1 then xx = w - 1 end
        sum = sum + alpha[row + xx + 1]
        cnt = cnt + 1
      end
      tmp[row + x + 1] = sum / cnt
    end
  end
  local out = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local sum, cnt = 0, 0
      for k = -r, r do
        local yy = y + k
        if yy < 0 then yy = 0 elseif yy > h - 1 then yy = h - 1 end
        sum = sum + tmp[yy * w + x + 1]
        cnt = cnt + 1
      end
      out[y * w + x + 1] = sum / cnt
    end
  end
  return out
end

local function build_shadow_image(src, opts)
  local w, h = src.width, src.height
  local colors, alpha = {}, {}
  local factor = opts.darken / 100

  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local v = src:getPixel(x, y)
      local idx = y * w + x + 1
      local a = pc.rgbaA(v)
      -- with a selection, artwork outside it contributes no shadow
      if opts.inside and not opts.inside(x + (opts.ox or 0), y + (opts.oy or 0)) then
        a = 0
      end
      alpha[idx] = a
      if opts.flat_color then
        colors[idx] = { opts.flat_color.red, opts.flat_color.green, opts.flat_color.blue }
      else
        colors[idx] = {
          math.floor(pc.rgbaR(v) * factor),
          math.floor(pc.rgbaG(v) * factor),
          math.floor(pc.rgbaB(v) * factor),
        }
      end
    end
  end

  if opts.softness >= 1 then
    alpha = box_blur(alpha, w, h, opts.softness)
  end

  local out = Image(w, h)
  local op = opts.opacity / 100
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local idx = y * w + x + 1
      local a = math.floor(alpha[idx] * op + 0.5)
      if a > 0 then
        local c = colors[idx]
        out:putPixel(x, y, pc.rgba(c[1], c[2], c[3], a))
      end
    end
  end
  return out
end

-- Returns a predicate testing whether a sprite-space pixel lies inside the
-- active selection, or nil when there is no selection (process everything).
-- Commands use it to restrict their output: the surrounding artwork outside
-- the selection still provides context (components, silhouettes), but nothing
-- outside the selection is modified.
local function selection_filter(spr)
  local sel = spr.selection
  if not sel or sel.isEmpty then return nil end
  return function(x, y)
    return sel:contains(x, y)
  end
end

local function frames_to_process(spr, opts)
  if opts.all_frames then
    local list = {}
    for i = 1, #spr.frames do list[#list + 1] = i end
    return list
  end
  return { app.frame }
end

-- opts fields:
--   dx, dy      number, offset in pixels
--   softness    number, 0 = hard
--   mode        "darken" | "custom" | "palette"
--   color       Color, used by custom/palette
--   darken      number 0..100 (keep-brightness percentage)
--   opacity     number 0..100
--   output      "layer" | "merge"
--   all_frames  boolean
--   layer       Layer (defaults to the active layer)
-- Returns a short result string.
function apply_drop_shadow(opts)
  local spr = app.activeSprite
  if not spr then return "no sprite" end
  local layer = opts.layer or app.activeLayer
  if not layer then return "no layer" end

  local flat = nil
  if opts.mode == "custom" then
    flat = opts.color
  elseif opts.mode == "palette" then
    flat = nearest_palette_color(spr, opts.color)
  end

  local params = {
    inside = selection_filter(spr),
    dx = opts.dx or 1,
    dy = opts.dy or 1,
    softness = math.max(0, math.floor(opts.softness or 0)),
    flat_color = flat,
    darken = opts.darken or 60,
    opacity = opts.opacity or 100,
    all_frames = opts.all_frames or false,
  }

  local labels = ui_labels()
  local done = 0

  app.transaction(function()
    local shadow_layer = nil
    if opts.output == "layer" then
      shadow_layer = spr:newLayer()
      shadow_layer.name = labels.shadow_layer_name
      -- stackIndex is 1-based from the bottom; writing it reorders the stack
      -- and pushes the layers above it up by one.
      shadow_layer.stackIndex = layer.stackIndex
    end

    for _, frame in ipairs(frames_to_process(spr, params)) do
      local cel = layer:cel(frame)
      if cel then
        params.ox = cel.position.x
        params.oy = cel.position.y
        local simg = build_shadow_image(cel.image, params)
        local sx = cel.position.x + params.dx
        local sy = cel.position.y + params.dy

        if shadow_layer then
          local existing = shadow_layer:cel(frame)
          if existing then
            existing.image = simg
            existing.position = Point(sx, sy)
          else
            spr:newCel(shadow_layer, frame, simg, Point(sx, sy))
          end
        else
          -- Merge: grow the cel to cover artwork + shadow, then write shadow
          -- pixels only where the artwork is transparent.
          local ox, oy = cel.position.x, cel.position.y
          local ow, oh = cel.image.width, cel.image.height
          local minx = math.min(ox, sx)
          local miny = math.min(oy, sy)
          local maxx = math.max(ox + ow, sx + simg.width)
          local maxy = math.max(oy + oh, sy + simg.height)
          local nw, nh = maxx - minx, maxy - miny

          local merged = Image(nw, nh)
          merged:drawImage(cel.image, Point(ox - minx, oy - miny))
          for y = 0, simg.height - 1 do
            for x = 0, simg.width - 1 do
              local v = simg:getPixel(x, y)
              if pc.rgbaA(v) > 0 then
                local dx2 = (sx - minx) + x
                local dy2 = (sy - miny) + y
                if dx2 >= 0 and dx2 < nw and dy2 >= 0 and dy2 < nh then
                  if pc.rgbaA(merged:getPixel(dx2, dy2)) == 0 then
                    merged:putPixel(dx2, dy2, v)
                  end
                end
              end
            end
          end
          cel.image = merged
          cel.position = Point(minx, miny)
        end
        done = done + 1
      end
    end
  end)

  app.refresh()
  return string.format("shadow applied to %d cel(s)", done)
end

-- ---------------------------------------------------------------------------
-- 3. Flatten colors
-- ---------------------------------------------------------------------------

-- Turns semi-transparent pixels fully transparent and merges similar colors
-- into a single color, so the artwork ends up with few flat colors and no
-- visible gradients.
--
-- The color histogram is collected across every processed frame first and
-- clustered once, so the same input color always maps to the same output color
-- in all frames (important for animation).
--
-- opts fields:
--   layer        Layer (defaults to the active layer)
--   tolerance    number, max RGB distance for two colors to be merged (0..255)
--   black_tol    number, every channel of a near-black color must be <= this
--                to snap it to pure black (0 = off)
--   clear_semi   boolean, clear pixels with 0 < alpha < 255 (default true)
--   all_frames   boolean
-- Returns a table { before = n, after = n, cleared = n, black = n }.
function flatten_colors(opts)
  local spr = app.activeSprite
  if not spr then return nil end
  local layer = opts.layer or app.activeLayer
  if not layer then return nil end
  if spr.colorMode == ColorMode.INDEXED then return nil end

  local tol = math.max(0, math.min(255, math.floor(opts.tolerance or 24)))
  local black_tol = math.max(0, math.min(255, math.floor(opts.black_tol or 0)))
  local tol2 = tol * tol
  local clear_semi = opts.clear_semi
  if clear_semi == nil then clear_semi = true end

  local frames = frames_to_process(spr, { all_frames = opts.all_frames })
  local counts, keys = {}, {}
  local centers, map = {}, {}
  local cleared = 0
  local black_snapped = 0

  local function color_key(r, g, b)
    return r * 65536 + g * 256 + b
  end

  local working = {}
  local inside = selection_filter(spr)
  app.transaction(function()
    -- pass 1: clear semi-transparent pixels, collect the color histogram
    for _, frame in ipairs(frames) do
      local cel = layer:cel(frame)
      if cel then
        -- work on a clone; assigning it back is what makes this undoable
        local img = cel.image:clone()
        working[frame] = img
        local ox, oy = cel.position.x, cel.position.y
        for y = 0, img.height - 1 do
          for x = 0, img.width - 1 do
            local v = img:getPixel(x, y)
            local a = pc.rgbaA(v)
            if a > 0 and (inside == nil or inside(ox + x, oy + y)) then
              if a < 255 then
                if clear_semi then
                  img:putPixel(x, y, pc.rgba(0, 0, 0, 0))
                  cleared = cleared + 1
                end
              else
                local key = color_key(pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v))
                if counts[key] then
                  counts[key] = counts[key] + 1
                else
                  counts[key] = 1
                  keys[#keys + 1] = key
                end
              end
            end
          end
        end
      end
    end

    -- cluster: walk colors from most to least frequent, keep a color as a new
    -- cluster center only when it is not already close to an existing one
    table.sort(keys, function(a, b) return counts[a] > counts[b] end)

    -- Black gets its own threshold: any color with every channel at or below
    -- black_tol is snapped to pure black before the normal merge runs. The
    -- threshold is per channel (not Euclidean) because "near black" means all
    -- three channels are low, and that is how the number is easiest to reason
    -- about. Pure black then joins the cluster centers, so later colors may
    -- still merge into it under the normal tolerance.
    if black_tol > 0 then
      local black = { 0, 0, 0 }
      centers[#centers + 1] = black
      for _, key in ipairs(keys) do
        local r = math.floor(key / 65536) % 256
        local g = math.floor(key / 256) % 256
        local b = key % 256
        if r <= black_tol and g <= black_tol and b <= black_tol then
          map[key] = black
          black_snapped = black_snapped + counts[key]
        end
      end
    end

    for _, key in ipairs(keys) do
      if not map[key] then
        local r = math.floor(key / 65536) % 256
        local g = math.floor(key / 256) % 256
        local b = key % 256
        local best, best_d = nil, math.huge
        for _, c in ipairs(centers) do
          local dr, dg, db = r - c[1], g - c[2], b - c[3]
          local d = dr * dr + dg * dg + db * db
          if d < best_d then
            best_d = d
            best = c
          end
        end
        if best and best_d <= tol2 then
          map[key] = best
        else
          local c = { r, g, b }
          centers[#centers + 1] = c
          map[key] = c
        end
      end
    end

    -- pass 2: remap every opaque pixel to its cluster center
    for _, frame in ipairs(frames) do
      local img = working[frame]
      local cel = layer:cel(frame)
      if img and cel then
        local ox, oy = cel.position.x, cel.position.y
        for y = 0, img.height - 1 do
          for x = 0, img.width - 1 do
            local v = img:getPixel(x, y)
            if pc.rgbaA(v) == 255 and (inside == nil or inside(ox + x, oy + y)) then
              local r, g, b = pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v)
              local c = map[color_key(r, g, b)]
              if c and (c[1] ~= r or c[2] ~= g or c[3] ~= b) then
                img:putPixel(x, y, pc.rgba(c[1], c[2], c[3], 255))
              end
            end
          end
        end
      end
    end

    -- write the reworked frames back; the assignment is the undoable step
    for frame_num, img in pairs(working) do
      local cel = layer:cel(frame_num)
      if cel then
        cel.image = img
      end
    end
  end)

  app.refresh()
  return { before = #keys, after = #centers, cleared = cleared, black = black_snapped }
end

-- ---------------------------------------------------------------------------
-- 4. Perfect Pixel (grid restore)
-- ---------------------------------------------------------------------------
--
-- Implements the algorithm of "Perfect Pixel" by theAmusing (MIT License),
-- https://github.com/theamusing/perfectPixel — grid size estimation from
-- gradient profiles, per-grid-line snapping, then one sample per cell.
-- This Lua code is an independent implementation for the Aseprite API, not a
-- copy of the upstream Python source. See THIRD-PARTY-NOTICES.md for the full
-- attribution and license text, and README.md for the deliberate deviations
-- (gradient estimator only, percentile threshold, alpha-aware sampling).

local function to_gray(img)
  local w, h = img.width, img.height
  local gray = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local v = img:getPixel(x, y)
      gray[y * w + x + 1] = 0.299 * pc.rgbaR(v) + 0.587 * pc.rgbaG(v) + 0.114 * pc.rgbaB(v)
    end
  end
  return gray
end

-- Sobel gradients with edge clamping; returns per-column |gx| sums and
-- per-row |gy| sums, which spike on the pixel-art grid lines.
local function gradient_profiles(gray, w, h)
  local col = {}
  local row = {}
  for i = 1, w do col[i] = 0 end
  for i = 1, h do row[i] = 0 end

  local function g(x, y)
    if x < 0 then x = 0 elseif x >= w then x = w - 1 end
    if y < 0 then y = 0 elseif y >= h then y = h - 1 end
    return gray[y * w + x + 1]
  end

  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local tl, tc, tr = g(x - 1, y - 1), g(x, y - 1), g(x + 1, y - 1)
      local ml, mr = g(x - 1, y), g(x + 1, y)
      local bl, bc, br = g(x - 1, y + 1), g(x, y + 1), g(x + 1, y + 1)
      local sx = (tr + 2 * mr + br) - (tl + 2 * ml + bl)
      local sy = (bl + 2 * bc + br) - (tl + 2 * tc + tr)
      col[x + 1] = col[x + 1] + math.abs(sx)
      row[y + 1] = row[y + 1] + math.abs(sy)
    end
  end
  return col, row
end

local function median(t)
  if #t == 0 then return nil end
  local c = {}
  for i = 1, #t do c[i] = t[i] end
  table.sort(c)
  local n = #c
  if n % 2 == 1 then return c[(n + 1) / 2] end
  return (c[n / 2] + c[n / 2 + 1]) / 2
end

-- Robust reference level for the peak threshold. Upstream uses the profile
-- maximum; on a sprite with transparent margins that single hard edge
-- (empty -> artwork) can be an order of magnitude above every real grid line
-- and would hide all of them, so we use a high percentile instead.
local function profile_reference(profile, n)
  local c = {}
  for i = 1, n do c[i] = profile[i] end
  table.sort(c)
  local idx = math.max(1, math.floor(n * 0.9))
  return c[idx]
end

-- Grid size from the spacing between strong gradient peaks.
local function estimate_grid(n, profile, rel_thr, min_interval)
  local ref = profile_reference(profile, n)
  if ref <= 1e-6 then return nil end
  local thr = rel_thr * ref
  local peaks = {}
  for i = 2, n - 1 do
    if profile[i] > profile[i - 1] and profile[i] > profile[i + 1] and profile[i] >= thr then
      if #peaks == 0 or (i - peaks[#peaks]) >= min_interval then
        peaks[#peaks + 1] = i
      end
    end
  end
  if #peaks < 4 then return nil end
  local gaps = {}
  for i = 2, #peaks do gaps[#gaps + 1] = peaks[i] - peaks[i - 1] end
  local m = median(gaps)
  if not m or m <= 0 then return nil end
  return n / m
end

-- Snap one grid line: strongest local maximum within [origin-range, origin+range],
-- otherwise the rounded origin (upstream find_best_grid).
local function snap_line(origin, range, profile, n)
  local best = math.floor(origin + 0.5)
  local best_v = -1
  for i = -math.floor(range + 0.5), math.floor(range + 0.5) do
    local c = math.floor(origin + i + 0.5)
    if c >= 1 and c <= n - 2 then
      local v = profile[c + 1]
      if v > profile[c] and v > profile[c + 2] and v > best_v then
        best_v = v
        best = c
      end
    end
  end
  return best
end

-- Walk outward from the centre, snapping each successive grid line.
-- Builds exactly count+1 grid lines across [0, size]. The old version walked
-- outward from the centre adding `cell` each step, so the produced count
-- depended on rounding: with sub-2px cells it degenerated to one line per
-- pixel (a requested 345x240 came out as the image size). Here the count is
-- fixed by construction: line 0 is 0, line count is size, interior lines sit
-- at i*cell (snapped to a nearby gradient edge when the cell is wide enough
-- to make that meaningful) and are kept strictly increasing, so the sampled
-- grid always has exactly `count` cells.
local function build_lines(size, profile, n, count, intensity)
  local coords = {}
  if count <= 0 then return coords end
  local cell = size / count
  local snap_range = cell * intensity
  for i = 0, count do
    local line
    if i == 0 then
      line = 0
    elseif i == count then
      line = size
    else
      local origin = i * cell
      -- sub-3px cells have no meaningful edge to snap to
      if cell >= 3 and snap_range >= 1 then
        line = snap_line(origin, snap_range, profile, n)
      else
        line = math.floor(origin + 0.5)
      end
    end
    -- keep room for the remaining lines and for the final one at `size`
    local remaining = count - i
    if line > size - remaining then line = size - remaining end
    if line < 1 then line = 1 end
    if #coords > 0 and line <= coords[#coords] then
      line = coords[#coords] + 1
    end
    coords[#coords + 1] = line
  end
  return coords
end

-- Collect a cell's pixels (strided so huge cells stay cheap). Fully
-- transparent pixels are skipped: on a sprite they are "no artwork here", and
-- letting them take part would drag edge cells towards a muddy see-through
-- average instead of the artwork's own colour. A cell with no opaque pixel at
-- all comes back empty and is written out as fully transparent.
local function collect_cell(img, x0, y0, x1, y1, cap)
  local rs, gs, bs, as = {}, {}, {}, {}
  local n = 0
  local cw = math.max(1, x1 - x0)
  local ch = math.max(1, y1 - y0)
  local stride = 1
  if cw * ch > cap then
    stride = math.max(1, math.ceil(math.sqrt((cw * ch) / cap)))
  end
  local y = y0
  while y < y1 and n < cap do
    local x = x0
    while x < x1 and n < cap do
      local v = img:getPixel(x, y)
      local a = pc.rgbaA(v)
      if a > 0 then
        n = n + 1
        rs[n], gs[n], bs[n], as[n] = pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v), a
      end
      x = x + stride
    end
    y = y + stride
  end
  return rs, gs, bs, as, n
end

local function mean_of(rs, gs, bs, as, n)
  local sr, sg, sb, sa = 0, 0, 0, 0
  for i = 1, n do
    sr, sg, sb, sa = sr + rs[i], sg + gs[i], sb + bs[i], sa + as[i]
  end
  return sr / n, sg / n, sb / n, sa / n
end

-- Two-means split of the cell; the bigger cluster wins (upstream majority).
local function sample_majority(rs, gs, bs, as, n)
  if n == 0 then return 0, 0, 0, 0 end
  local c0r, c0g, c0b, c0a = rs[1], gs[1], bs[1], as[1]
  local bi, bd = 1, -1
  for i = 1, n do
    local dr, dg, db, da = rs[i] - c0r, gs[i] - c0g, bs[i] - c0b, as[i] - c0a
    local d = dr * dr + dg * dg + db * db + da * da
    if d > bd then
      bd = d
      bi = i
    end
  end
  local c1r, c1g, c1b, c1a = rs[bi], gs[bi], bs[bi], as[bi]
  local n0, n1 = 0, 0
  for _ = 1, 6 do
    local i0, i1 = {}, {}
    n0, n1 = 0, 0
    for i = 1, n do
      local dr0, dg0, db0, da0 = rs[i] - c0r, gs[i] - c0g, bs[i] - c0b, as[i] - c0a
      local dr1, dg1, db1, da1 = rs[i] - c1r, gs[i] - c1g, bs[i] - c1b, as[i] - c1a
      local d0 = dr0 * dr0 + dg0 * dg0 + db0 * db0 + da0 * da0
      local d1 = dr1 * dr1 + dg1 * dg1 + db1 * db1 + da1 * da1
      if d1 < d0 then
        n1 = n1 + 1
        i1[n1] = i
      else
        n0 = n0 + 1
        i0[n0] = i
      end
    end
    if n0 > 0 then
      local sr, sg, sb, sa = 0, 0, 0, 0
      for _, i in ipairs(i0) do sr, sg, sb, sa = sr + rs[i], sg + gs[i], sb + bs[i], sa + as[i] end
      c0r, c0g, c0b, c0a = sr / n0, sg / n0, sb / n0, sa / n0
    end
    if n1 > 0 then
      local sr, sg, sb, sa = 0, 0, 0, 0
      for _, i in ipairs(i1) do sr, sg, sb, sa = sr + rs[i], sg + gs[i], sb + bs[i], sa + as[i] end
      c1r, c1g, c1b, c1a = sr / n1, sg / n1, sb / n1, sa / n1
    end
  end
  if n1 >= n0 then return c1r, c1g, c1b, c1a end
  return c0r, c0g, c0b, c0a
end

local function sample_cell(img, x0, y0, x1, y1, method, cap)
  local rs, gs, bs, as, n = collect_cell(img, x0, y0, x1, y1, cap)
  if n == 0 then return 0, 0, 0, 0 end
  if method == "center" then
    local cx = math.floor((x0 + x1 - 1) / 2)
    local cy = math.floor((y0 + y1 - 1) / 2)
    local v = img:getPixel(cx, cy)
    return pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v), pc.rgbaA(v)
  elseif method == "median" then
    local tr, tg, tb, ta = {}, {}, {}, {}
    for i = 1, n do tr[i], tg[i], tb[i], ta[i] = rs[i], gs[i], bs[i], as[i] end
    return median(tr) or 0, median(tg) or 0, median(tb) or 0, median(ta) or 0
  end
  return sample_majority(rs, gs, bs, as, n)
end

local function rnd(v)
  v = math.floor(v + 0.5)
  if v < 0 then return 0 elseif v > 255 then return 255 end
  return v
end

-- Each cell is sampled on its own, so cells that share one true colour still
-- come out a few units apart (the upstream tool has the same property and
-- expects a quantisation pass afterwards). Merge those near-duplicates so the
-- restored grid really is flat. Returns colours before / after.
local function merge_grid_colors(cells, tol)
  local counts, order = {}, {}
  local function key_of(c)
    return c[1] * 16777216 + c[2] * 65536 + c[3] * 256 + c[4]
  end
  for j = 1, #cells do
    for i = 1, #cells[j] do
      local k = key_of(cells[j][i])
      if counts[k] then
        counts[k] = counts[k] + 1
      else
        counts[k] = 1
        order[#order + 1] = k
      end
    end
  end
  table.sort(order, function(a, b) return counts[a] > counts[b] end)

  local tol2 = tol * tol
  local centers, map = {}, {}
  for _, k in ipairs(order) do
    local r = math.floor(k / 16777216) % 256
    local g = math.floor(k / 65536) % 256
    local b = math.floor(k / 256) % 256
    local a = k % 256
    local best, best_d = nil, math.huge
    for _, c in ipairs(centers) do
      local dr, dg, db, da = r - c[1], g - c[2], b - c[3], a - c[4]
      local d = dr * dr + dg * dg + db * db + da * da
      if d < best_d then
        best_d = d
        best = c
      end
    end
    if best and best_d <= tol2 then
      map[k] = best
    else
      local c = { r, g, b, a }
      centers[#centers + 1] = c
      map[k] = c
    end
  end

  for j = 1, #cells do
    for i = 1, #cells[j] do
      local m = map[key_of(cells[j][i])]
      cells[j][i] = { m[1], m[2], m[3], m[4] }
    end
  end
  return #order, #centers
end

-- opts fields:
--   method      "majority" | "center" | "median"
--   grid_w      number  (0/nil = auto detect)
--   grid_h      number
--   output      "layer" | "sprite"
--   frame       number (for "layer" output)
-- Returns a table, or nil plus a message key on failure.
function perfect_pixel_restore(opts)
  local spr = app.activeSprite
  if not spr then return nil, "no_sprite" end
  local layer = app.activeLayer
  if not layer then return nil, "no_layer" end
  local frame = opts.frame or app.frame

  local w, h = spr.width, spr.height
  local src = nil
  do
    -- the active cel's own image bounds, so unrelated empty margins are ignored
    local cel = layer:cel(frame)
    if not cel then return nil, "no_cel" end
    local img = cel.image
    local ox, oy = cel.position.x, cel.position.y
    -- with a selection, analyse only its bounding box (grid detection needs
    -- a contiguous region, so a non-rectangular selection is approximated)
    local sel = selection_filter(spr)
    if sel then
      local minx, miny, maxx, maxy = img.width, img.height, -1, -1
      for yy = 0, img.height - 1 do
        for xx = 0, img.width - 1 do
          if sel(ox + xx, oy + yy) and pc.rgbaA(img:getPixel(xx, yy)) > 0 then
            if xx < minx then minx = xx end
            if xx > maxx then maxx = xx end
            if yy < miny then miny = yy end
            if yy > maxy then maxy = yy end
          end
        end
      end
      if maxx < 0 then return nil, "pp_no_sel" end
      local bw, bh = maxx - minx + 1, maxy - miny + 1
      local cropped = Image(bw, bh)
      for yy = 0, bh - 1 do
        for xx = 0, bw - 1 do
          cropped:putPixel(xx, yy, img:getPixel(minx + xx, miny + yy))
        end
      end
      img = cropped
      ox, oy = ox + minx, oy + miny
    end
    src = { img = img, x = ox, y = oy }
    w, h = img.width, img.height
  end

  local gray = to_gray(src.img)
  local col_sum, row_sum = gradient_profiles(gray, w, h)

  local gw, gh = opts.grid_w or 0, opts.grid_h or 0
  local auto = (gw <= 0 or gh <= 0)
  if auto then
    local e_col = estimate_grid(w, col_sum, 0.2, 4)
    local e_row = estimate_grid(h, row_sum, 0.2, 4)
    if not e_col or not e_row then return nil, "pp_fail" end
    gw = math.max(1, math.floor(e_col + 0.5))
    gh = math.max(1, math.floor(e_row + 0.5))
    -- implausible cell sizes mean the detection latched onto noise; a grid
    -- coarser than the artwork would also blow up the sampling loop below
    local cw, ch = w / gw, h / gh
    if cw < 2 or cw > 64 or ch < 2 or ch > 64 then return nil, "pp_fail" end
  else
    -- manual: at most one cell per pixel, so every cell keeps at least 1 px
    gw = math.max(1, math.min(w, gw))
    gh = math.max(1, math.min(h, gh))
  end

  local cell_w = w / gw
  local cell_h = h / gh
  local xs = build_lines(w, col_sum, w, gw, 0.25)
  local ys = build_lines(h, row_sum, h, gh, 0.25)
  if #xs < 2 or #ys < 2 then return nil, "pp_fail" end

  local nw, nh = #xs - 1, #ys - 1
  local method = opts.method or "majority"

  -- one sample per cell
  local cells = {}
  for j = 1, nh do
    local y0 = math.max(0, math.ceil(ys[j]))
    local y1 = math.min(h, math.ceil(ys[j + 1]))
    if y1 <= y0 then y1 = math.min(h, y0 + 1) end
    local row = {}
    for i = 1, nw do
      local x0 = math.max(0, math.ceil(xs[i]))
      local x1 = math.min(w, math.ceil(xs[i + 1]))
      if x1 <= x0 then x1 = math.min(w, x0 + 1) end
      local r, g, b, a = sample_cell(src.img, x0, y0, x1, y1, method, 128)
      row[i] = { rnd(r), rnd(g), rnd(b), rnd(a) }
    end
    cells[j] = row
  end

  local before, after = nil, nil
  if (opts.merge_tol or 0) > 0 then
    before, after = merge_grid_colors(cells, opts.merge_tol)
  end

  app.transaction(function()
    if opts.output == "sprite" then
      local ns = Sprite(nw, nh)
      local nlayer = ns.layers[1]
      nlayer.name = ui_labels().pp_layer_name
      local nimg = Image(nw, nh)
      for j = 1, nh do
        for i = 1, nw do
          local c = cells[j][i]
          nimg:putPixel(i - 1, j - 1, pc.rgba(c[1], c[2], c[3], c[4]))
        end
      end
      ns:newCel(nlayer, 1, nimg, Point(0, 0))
    else
      -- same canvas size, each cell filled as one flat block
      local out_img = Image(w, h)
      for j = 1, nh do
        local y0 = math.max(0, math.ceil(ys[j]))
        local y1 = math.min(h, math.ceil(ys[j + 1]))
        for i = 1, nw do
          local x0 = math.max(0, math.ceil(xs[i]))
          local x1 = math.min(w, math.ceil(xs[i + 1]))
          local c = cells[j][i]
          local col = pc.rgba(c[1], c[2], c[3], c[4])
          for y = y0, y1 - 1 do
            for x = x0, x1 - 1 do
              out_img:putPixel(x, y, col)
            end
          end
        end
      end
      local nl = spr:newLayer()
      nl.name = ui_labels().pp_layer_name
      spr:newCel(nl, frame, out_img, Point(src.x, src.y))
    end
  end)

  app.refresh()
  return {
    cell_w = cell_w,
    cell_h = cell_h,
    nw = nw,
    nh = nh,
    src_w = w,
    src_h = h,
    auto = auto,
    colors_before = before,
    colors_after = after,
  }
end

-- ---------------------------------------------------------------------------
-- 5. Redraw Contour
-- ---------------------------------------------------------------------------

-- ITU-R BT.601 luma.
local function lum_of(r, g, b)
  return 0.299 * r + 0.587 * g + 0.114 * b
end

-- Zhang-Suen thinning: reduces a stroke mask to a connected 1-px centreline.
local function thin_mask(mask, w, h)
  local function at(x, y)
    if x < 1 or x > w or y < 1 or y > h then return false end
    return mask[y * w + x]
  end
  local changed = true
  while changed do
    changed = false
    for step = 1, 2 do
      local del = {}
      for y = 1, h do
        for x = 1, w do
          if mask[y * w + x] then
            local p = {
              at(x, y - 1), at(x + 1, y - 1), at(x + 1, y), at(x + 1, y + 1),
              at(x, y + 1), at(x - 1, y + 1), at(x - 1, y), at(x - 1, y - 1),
            }
            local b = 0
            for i = 1, 8 do
              if p[i] then b = b + 1 end
            end
            if b >= 2 and b <= 6 then
              local a = 0
              for i = 1, 8 do
                if not p[i] and p[i % 8 + 1] then a = a + 1 end
              end
              if a == 1 then
                local ok
                if step == 1 then
                  ok = (not p[1] or not p[3] or not p[5])
                    and (not p[3] or not p[5] or not p[7])
                else
                  ok = (not p[1] or not p[3] or not p[7])
                    and (not p[1] or not p[5] or not p[7])
                end
                if ok then del[#del + 1] = y * w + x end
              end
            end
          end
        end
      end
      if #del > 0 then
        changed = true
        for _, i in ipairs(del) do mask[i] = false end
      end
    end
  end
  return mask
end

local function dilate4(mask, w, h)
  local out = {}
  for y = 1, h do
    for x = 1, w do
      local i = y * w + x
      local v = mask[i]
      if not v then
        if (x > 1 and mask[i - 1]) or (x < w and mask[i + 1])
          or (y > 1 and mask[i - w]) or (y < h and mask[i + w]) then
          v = true
        end
      end
      out[i] = v or false
    end
  end
  return out
end

local function dilate_es(mask, w, h)
  local out = {}
  for y = 1, h do
    for x = 1, w do
      local i = y * w + x
      local v = mask[i]
      if not v and ((x < w and mask[i + 1]) or (y < h and mask[i + w])) then
        v = true
      end
      out[i] = v or false
    end
  end
  return out
end

-- Distance (in px, 4-connected) from every masked cell to the nearest cell
-- outside the mask: 1 for a lone 1-px line, 2 for the centre of a 3-px line.
local function distance_inside(mask, w, h)
  local dist = {}
  local queue, qh = {}, 1
  for y = 1, h do
    for x = 1, w do
      local i = y * w + x
      if mask[i] then
        local edge = (x == 1) or (x == w) or (y == 1) or (y == h)
          or (not mask[i - 1]) or (not mask[i + 1])
          or (not mask[i - w]) or (not mask[i + w])
        if edge then
          dist[i] = 1
          queue[#queue + 1] = i
        end
      end
    end
  end
  while qh <= #queue do
    local i = queue[qh]
    qh = qh + 1
    local x = (i - 1) % w + 1
    local y = math.floor((i - 1) / w) + 1
    local d = dist[i] + 1
    if x > 1 and mask[i - 1] and dist[i - 1] == nil then dist[i - 1] = d; queue[#queue + 1] = i - 1 end
    if x < w and mask[i + 1] and dist[i + 1] == nil then dist[i + 1] = d; queue[#queue + 1] = i + 1 end
    if y > 1 and mask[i - w] and dist[i - w] == nil then dist[i - w] = d; queue[#queue + 1] = i - w end
    if y < h and mask[i + w] and dist[i + w] == nil then dist[i + w] = d; queue[#queue + 1] = i + w end
  end
  return dist
end

local function bfs_through(w, h, seeds, passable)
  local dist, pay = {}, {}
  local queue, qh = {}, 1
  for _, s in ipairs(seeds) do
    if dist[s.idx] == nil then
      dist[s.idx] = 0
      pay[s.idx] = s.val
      queue[#queue + 1] = s.idx
    end
  end
  while qh <= #queue do
    local i = queue[qh]
    qh = qh + 1
    local x = (i - 1) % w + 1
    local y = math.floor((i - 1) / w) + 1
    local d = dist[i] + 1
    if x > 1 and dist[i - 1] == nil and passable[i - 1] then
      dist[i - 1] = d; pay[i - 1] = pay[i]; queue[#queue + 1] = i - 1
    end
    if x < w and dist[i + 1] == nil and passable[i + 1] then
      dist[i + 1] = d; pay[i + 1] = pay[i]; queue[#queue + 1] = i + 1
    end
    if y > 1 and dist[i - w] == nil and passable[i - w] then
      dist[i - w] = d; pay[i - w] = pay[i]; queue[#queue + 1] = i - w
    end
    if y < h and dist[i + w] == nil and passable[i + w] then
      dist[i + w] = d; pay[i + w] = pay[i]; queue[#queue + 1] = i + w
    end
  end
  return dist, pay
end

-- Redraw every dark *contour* at one colour and one width.
--
-- "Contour" is decided per connected dark region by measuring its stroke
-- width (2 * deepest interior distance - 1): regions up to `max_line_width`
-- px thick are contours and get redrawn, anything thicker is a filled dark
-- shape and is left completely untouched. That is what keeps big black
-- blocks, dark clothing and heavy shadows intact.
--
-- opts fields:
--   layer          Layer (defaults to the active layer)
--   dark_threshold number 0..255, luma at or below this counts as dark
--   max_line_width number, dark regions thicker than this are fill (not contour)
--   width          number, target contour thickness in px (1..8)
--   color          Color, the contour colour
--   output         "replace" | "layer"
--   all_frames     boolean
-- Returns { width, contours, pixels, adjusted } or nil + "ro_fail".
function redraw_contour(opts)
  local spr = app.activeSprite
  if not spr then return nil end
  local layer = opts.layer or app.activeLayer
  if not layer then return nil end

  local thr = math.max(0, math.min(255, math.floor(opts.dark_threshold or 60)))
  local max_line = math.max(1, math.min(32, math.floor(opts.max_line_width or 5)))
  local width = math.max(1, math.min(8, math.floor(opts.width or 2)))
  local ocol = opts.color or Color{ r = 0, g = 0, b = 0, a = 255 }
  local packed = pc.rgba(ocol.red, ocol.green, ocol.blue, ocol.alpha or 255)

  local frames = frames_to_process(spr, { all_frames = opts.all_frames })
  local results = {}
  local total_contours, total_px, total_adj = 0, 0, 0
  local inside = selection_filter(spr)

  for _, frame in ipairs(frames) do
    local cel = layer:cel(frame)
    if cel then
      local iw, ih = cel.image.width, cel.image.height
      local pad = width + 2
      local w, h = iw + 2 * pad, ih + 2 * pad
      local n = w * h

      local colors, dark = {}, {}
      for y = 0, ih - 1 do
        for x = 0, iw - 1 do
          local v = cel.image:getPixel(x, y)
          if pc.rgbaA(v) > 0 then
            local i = (y + pad + 1) * w + (x + pad + 1)
            colors[i] = v
            if lum_of(pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v)) <= thr then
              dark[i] = true
            end
          end
        end
      end

      local ddist = distance_inside(dark, w, h)

      -- label dark components (8-connected) and measure each one's width
      local visited, contour = {}, {}
      local contours = 0
      for i = 1, n do
        if dark[i] and not visited[i] then
          local stack, comp = { i }, {}
          visited[i] = true
          local maxd = 0
          while #stack > 0 do
            local j = table.remove(stack)
            comp[#comp + 1] = j
            local dj = ddist[j] or 1
            if dj > maxd then maxd = dj end
            local x = (j - 1) % w + 1
            local y = math.floor((j - 1) / w) + 1
            for dy = -1, 1 do
              for dx = -1, 1 do
                if dx ~= 0 or dy ~= 0 then
                  local nx, ny = x + dx, y + dy
                  if nx >= 1 and nx <= w and ny >= 1 and ny <= h then
                    local k = ny * w + nx
                    if dark[k] and not visited[k] then
                      visited[k] = true
                      stack[#stack + 1] = k
                    end
                  end
                end
              end
            end
          end
          local comp_width = 2 * maxd - 1
          if comp_width <= max_line then
            contours = contours + 1
            for _, j in ipairs(comp) do contour[j] = true end
          end
        end
      end

      if contours > 0 then
        local skel = {}
        for i = 1, n do skel[i] = contour[i] end
        thin_mask(skel, w, h)

        local new = skel
        for _ = 1, math.floor((width - 1) / 2) do new = dilate4(new, w, h) end
        if width % 2 == 0 then new = dilate_es(new, w, h) end

        local removed = {}
        local any_removed = false
        for i = 1, n do
          if contour[i] and not new[i] then
            removed[i] = true
            any_removed = true
          end
        end

        local dA, pA, dB, pB = {}, {}, {}, {}
        if any_removed then
          local sa, st = {}, {}
          local function add_seed(j)
            if not removed[j] and not new[j] and not contour[j] then
              if colors[j] ~= nil then
                sa[#sa + 1] = { idx = j, val = colors[j] }
              else
                st[#st + 1] = { idx = j, val = "transparent" }
              end
            end
          end
          for i = 1, n do
            if removed[i] then
              local x = (i - 1) % w + 1
              local y = math.floor((i - 1) / w) + 1
              if x > 1 then add_seed(i - 1) end
              if x < w then add_seed(i + 1) end
              if y > 1 then add_seed(i - w) end
              if y < h then add_seed(i + w) end
            end
          end
          dA, pA = bfs_through(w, h, sa, removed)
          dB, pB = bfs_through(w, h, st, removed)
        end

        local img = Image(w, h)
        local cnt_new, cnt_adj = 0, 0
        local minx, miny, maxx, maxy = w, h, 1, 1
        for y = 1, h do
          for x = 1, w do
            local i = y * w + x
            local v
            -- padded pixel (x,y) maps back to sprite coords
            local keep_original = inside ~= nil
              and not inside(cel.position.x - pad + x - 1, cel.position.y - pad + y - 1)
            if keep_original then
              -- outside the selection: keep the original pixel untouched
              v = colors[i]
            elseif new[i] then
              v = packed
              cnt_new = cnt_new + 1
            elseif removed[i] then
              if dA[i] ~= nil and (dB[i] == nil or dA[i] <= dB[i]) then
                v = pA[i]
              end
              cnt_adj = cnt_adj + 1
            else
              v = colors[i]
            end
            if v ~= nil then
              img:putPixel(x - 1, y - 1, v)
              if x < minx then minx = x end
              if x > maxx then maxx = x end
              if y < miny then miny = y end
              if y > maxy then maxy = y end
            end
          end
        end

        local cw, ch = maxx - minx + 1, maxy - miny + 1
        local cropped = Image(cw, ch)
        cropped:drawImage(img, Point(1 - minx, 1 - miny))
        results[#results + 1] = {
          frame = frame,
          img = cropped,
          pos = Point(cel.position.x - pad + minx - 1, cel.position.y - pad + miny - 1),
        }
        total_contours = total_contours + contours
        total_px = total_px + cnt_new
        total_adj = total_adj + cnt_adj
      end
    end
  end

  if #results == 0 then return nil, "ro_fail" end

  local labels = ui_labels()
  app.transaction(function()
    local new_layer = nil
    if opts.output == "layer" then
      new_layer = spr:newLayer()
      new_layer.name = labels.ro_layer_name
      new_layer.stackIndex = layer.stackIndex + 1
    end
    for _, r in ipairs(results) do
      if new_layer then
        local existing = new_layer:cel(r.frame)
        if existing then
          existing.image = r.img
          existing.position = r.pos
        else
          spr:newCel(new_layer, r.frame, r.img, r.pos)
        end
      else
        local cel = layer:cel(r.frame)
        cel.image = r.img
        cel.position = r.pos
      end
    end
  end)

  app.refresh()
  return {
    width = width,
    contours = total_contours,
    pixels = total_px,
    adjusted = total_adj,
  }
end

-- ---------------------------------------------------------------------------
-- 6. Denoise
-- ---------------------------------------------------------------------------

-- Squared RGBA distance: alpha is part of the colour. Two pixels with the
-- same RGB but different opacity are different colours, and fully transparent
-- counts as a colour of its own.
local function rgba_dist2(a, b)
  local dr = pc.rgbaR(a) - pc.rgbaR(b)
  local dg = pc.rgbaG(a) - pc.rgbaG(b)
  local db = pc.rgbaB(a) - pc.rgbaB(b)
  local da = pc.rgbaA(a) - pc.rgbaA(b)
  return dr * dr + dg * dg + db * db + da * da
end

-- Finds the dominant colour among a colour list: the entry that the most
-- others agree with (within `tol2`).
local function dominant_color(list, tol2)
  local best, best_count = nil, 0
  for i = 1, #list do
    local vi = list[i]
    local cnt = 1
    for j = 1, #list do
      if j ~= i and rgba_dist2(vi, list[j]) <= tol2 then cnt = cnt + 1 end
    end
    if cnt > best_count then
      best_count = cnt
      best = vi
    end
  end
  return best, best_count
end

-- Removes speckle noise. Only the colours of EXISTING pixels are replaced -
-- this command never fills transparent pixels and never increases any pixel's
-- opacity, so it cannot generate artwork out of thin air.
--
-- How it works: pixels are grouped into colour-connected components (adjacent
-- pixels within the tolerance belong together). Each component is judged as a
-- whole:
--   * neighbouring colours are collected from around the component and
--     clustered; only components with 1 or 2 distinct surrounding colours are
--     noise candidates - components touching 3+ colours are detail and are
--     never touched (this is what keeps intentional lines and shading safe);
--   * the component must be small: pixel count <= max_width^2 and its stroke
--     half-width <= max_width. An isolated pixel, a 1x2/2x1 pair, a 2x2 or
--     3x3 blob of the wrong colour inside a flat area, and anti-aliasing
--     blocks between two flats all qualify at the right max_width;
--   * with two surrounding colours the component's own colour must be a blend
--     of them (within tolerance) - the signature of anti-aliasing residue;
--     a deliberate mid-tone line between two flats also matches this and will
--     be resolved to one side.
-- Resolution: every pixel of the component takes the colour of the nearer
-- surrounding side (multi-source BFS from the component's border), with the
-- pixel's own alpha kept unless the surrounding side is transparent (erase).
-- Alpha can only decrease or stay - soft shadows survive.
--
-- A separate SEMI pass runs first: semi-transparent pixels (0 < alpha < 255)
-- are erased when their neighbourhood is at least as transparent as not
-- (anti-aliasing residue on the artwork edge), recoloured with their own alpha
-- kept when the neighbourhood is unanimous, and left alone otherwise (protects
-- soft shadows).
--
-- opts fields:
--   layer      Layer (defaults to the active layer)
--   tolerance  number 0..255, RGB distance that still counts as "the same colour"
--   max_width  number 1..16, largest component considered noise
--   all_frames boolean
-- Returns { replaced = n }.
function denoise(opts)
  local spr = app.activeSprite
  if not spr then return nil end
  local layer = opts.layer or app.activeLayer
  if not layer then return nil end

  local tol = math.max(0, math.min(255, math.floor(opts.tolerance or 24)))
  local tol2 = tol * tol
  local max_width = math.max(1, math.min(16, math.floor(opts.max_width or 4)))

  local frames = frames_to_process(spr, { all_frames = opts.all_frames })
  local replaced = 0
  local inside = selection_filter(spr)

  app.transaction(function()
    for _, frame in ipairs(frames) do
      local cel = layer:cel(frame)
      if cel then
        local img = cel.image
        local w, h = img.width, img.height

        -- work on a clone; assigning it back to the cel at the end is what
        -- makes the whole operation a single undoable step
        local work = img:clone()
        local ox, oy = cel.position.x, cel.position.y
        local function writable(x, y)
          return inside == nil or inside(ox + x, oy + y)
        end

        local function getc(x, y)
          if x < 0 or x >= w or y < 0 or y >= h then return nil end
          return work:getPixel(x, y)
        end

        -- SEMI pass: runs once. A semi pixel is erased when its
        -- neighbourhood is at least as transparent as not (this covers
        -- floating specks and anti-aliasing residue on the artwork edge),
        -- recoloured (own alpha kept) when the neighbourhood is unanimous,
        -- and left alone otherwise (protects soft shadows).
        local function scan_semi_pass()
          local applied = 0
          local changes = {}
          for y = 0, h - 1 do
            for x = 0, w - 1 do
              local c = getc(x, y)
              local a = pc.rgbaA(c)
              if a > 0 and a < 255 then
                local neigh = {}
                for dy = -1, 1 do
                  for dx = -1, 1 do
                    if dx ~= 0 or dy ~= 0 then
                      local v = getc(x + dx, y + dy)
                      if v then neigh[#neigh + 1] = v end
                    end
                  end
                end

                if #neigh == 0 then
                  changes[#changes + 1] = { x = x, y = y, c = pc.rgba(0, 0, 0, 0) }
                else
                  local rep, count = dominant_color(neigh, tol2)
                  if rep and count == #neigh then
                    -- unanimous: erase into a transparent surrounding, or
                    -- recolour to the surrounding RGB at this pixel's own
                    -- alpha (never more opaque than it already is)
                    if pc.rgbaA(rep) == 0 then
                      changes[#changes + 1] = { x = x, y = y, c = pc.rgba(0, 0, 0, 0) }
                    else
                      local dr = pc.rgbaR(c) - pc.rgbaR(rep)
                      local dg = pc.rgbaG(c) - pc.rgbaG(rep)
                      local db = pc.rgbaB(c) - pc.rgbaB(rep)
                      if dr * dr + dg * dg + db * db > tol2 then
                        changes[#changes + 1] = {
                          x = x, y = y,
                          c = pc.rgba(pc.rgbaR(rep), pc.rgbaG(rep), pc.rgbaB(rep), a),
                        }
                      end
                    end
                  else
                    local t_count, o_count = 0, 0
                    for _, v in ipairs(neigh) do
                      if pc.rgbaA(v) == 0 then
                        t_count = t_count + 1
                      else
                        o_count = o_count + 1
                      end
                    end
                    if t_count >= o_count then
                      changes[#changes + 1] = { x = x, y = y, c = pc.rgba(0, 0, 0, 0) }
                    end
                  end
                end
              end
            end
          end
          for _, ch in ipairs(changes) do
            if writable(ch.x, ch.y) then
              work:putPixel(ch.x, ch.y, ch.c)
              applied = applied + 1
            end
          end
          return applied
        end

        -- EDGE pass: an opaque pixel on the silhouette that has NO
        -- same-coloured opaque neighbour is anti-aliasing fringe residue
        -- (it matches nothing around it) - erase it. Solid outline pixels
        -- and same-coloured 1-px edge details are safe because they match a
        -- neighbour. Iterated (bounded) so a 2-px halo is cleaned too.
        local function scan_edge_orphan_pass()
          local applied = 0
          local changes = {}
          for y = 0, h - 1 do
            for x = 0, w - 1 do
              local c = getc(x, y)
              if pc.rgbaA(c) > 0 then
                local touches_tr = false
                local nb_count = 0
                local has_same = false
                for dy = -1, 1 do
                  for dx = -1, 1 do
                    if dx ~= 0 or dy ~= 0 then
                      local v = getc(x + dx, y + dy)
                      if v == nil or pc.rgbaA(v) == 0 then
                        touches_tr = true
                      else
                        nb_count = nb_count + 1
                        if rgba_dist2(v, c) <= tol2 then has_same = true end
                      end
                    end
                  end
                end
                if touches_tr and nb_count > 0 and not has_same then
                  changes[#changes + 1] = { x = x, y = y, c = pc.rgba(0, 0, 0, 0) }
                end
              end
            end
          end
          for _, ch in ipairs(changes) do
            if writable(ch.x, ch.y) then
              work:putPixel(ch.x, ch.y, ch.c)
              applied = applied + 1
            end
          end
          return applied
        end

        -- COMPONENT pass: judge colour-connected groups as a whole.
        local function scan_component_pass()
          local applied = 0
          local n = w * h
          local comp_id = {}
          local comps = {}
          local cid = 0

          -- build colour-connected components over all visible pixels
          for y = 0, h - 1 do
            for x = 0, w - 1 do
              local start = y * w + x + 1
              if comp_id[start] == nil and pc.rgbaA(work:getPixel(x, y)) > 0 then
                cid = cid + 1
                comp_id[start] = cid
                local pixels = { start }
                local head = 1
                while head <= #pixels do
                  local j = pixels[head]
                  head = head + 1
                  local jx = (j - 1) % w
                  local jy = math.floor((j - 1) / w)
                  local jc = work:getPixel(jx, jy)
                  for dy = -1, 1 do
                    for dx = -1, 1 do
                      if dx ~= 0 or dy ~= 0 then
                        local nx, ny = jx + dx, jy + dy
                        if nx >= 0 and nx < w and ny >= 0 and ny < h then
                          local k = ny * w + nx + 1
                          if comp_id[k] == nil then
                            local vc = work:getPixel(nx, ny)
                            if pc.rgbaA(vc) > 0 and rgba_dist2(vc, jc) <= tol2 then
                              comp_id[k] = cid
                              pixels[#pixels + 1] = k
                            end
                          end
                        end
                      end
                    end
                  end
                end
                comps[cid] = { pixels = pixels }
              end
            end
          end

          -- representative colour (most common exact pixel value) per component
          for _, comp in ipairs(comps) do
            local counts, best, best_n = {}, nil, 0
            for _, j in ipairs(comp.pixels) do
              local v = work:getPixel((j - 1) % w, math.floor((j - 1) / w))
              if counts[v] then
                counts[v] = counts[v] + 1
              else
                counts[v] = 1
              end
              if counts[v] > best_n then
                best_n = counts[v]
                best = v
              end
            end
            comp.rep = best
          end

          -- stroke half-width per component: BFS from every component pixel
          -- that touches a pixel of a different component (or transparency)
          for _, comp in ipairs(comps) do
            comp.maxd = 0
          end
          local dist = {}
          local queue, qh = {}, 1
          for ci, comp in ipairs(comps) do
            for _, j in ipairs(comp.pixels) do
              local jx = (j - 1) % w
              local jy = math.floor((j - 1) / w)
              local edge = false
              for dy = -1, 1 do
                for dx = -1, 1 do
                  if not edge then
                    local nx, ny = jx + dx, jy + dy
                    if nx < 0 or nx >= w or ny < 0 or ny >= h then
                      edge = true
                    else
                      local k = ny * w + nx + 1
                      if comp_id[k] ~= ci then edge = true end
                    end
                  end
                end
              end
              if edge then
                dist[j] = 1
                if comp.maxd < 1 then comp.maxd = 1 end
                queue[#queue + 1] = j
              end
            end
          end
          while qh <= #queue do
            local j = queue[qh]
            qh = qh + 1
            local jx = (j - 1) % w
            local jy = math.floor((j - 1) / w)
            local ci = comp_id[j]
            local nd = dist[j] + 1
            for dy = -1, 1 do
              for dx = -1, 1 do
                if dx ~= 0 or dy ~= 0 then
                  local nx, ny = jx + dx, jy + dy
                  if nx >= 0 and nx < w and ny >= 0 and ny < h then
                    local k = ny * w + nx + 1
                    if comp_id[k] == ci and dist[k] == nil then
                      dist[k] = nd
                      if comps[ci].maxd < nd then comps[ci].maxd = nd end
                      queue[#queue + 1] = k
                    end
                  end
                end
              end
            end
          end

          -- surrounding colours: for each component, the colours of pixels
          -- just outside it (transparency included)
          local flanks = {}
          for ci, comp in ipairs(comps) do
            local list = {}
            for _, j in ipairs(comp.pixels) do
              local jx = (j - 1) % w
              local jy = math.floor((j - 1) / w)
              for dy = -1, 1 do
                for dx = -1, 1 do
                  if dx ~= 0 or dy ~= 0 then
                    local nx, ny = jx + dx, jy + dy
                    if nx >= 0 and nx < w and ny >= 0 and ny < h then
                      local k = ny * w + nx + 1
                      if comp_id[k] ~= ci then
                        list[#list + 1] = work:getPixel(nx, ny)
                      end
                    end
                  end
                end
              end
            end
            -- dedupe within tolerance
            local uniq = {}
            for _, v in ipairs(list) do
              local dup = false
              for _, u in ipairs(uniq) do
                if rgba_dist2(v, u) <= tol2 then
                  dup = true
                  break
                end
              end
              if not dup then uniq[#uniq + 1] = v end
            end
            flanks[ci] = uniq
          end

          -- decide per component, then resolve via multi-source BFS
          for ci, comp in ipairs(comps) do
            local fl = flanks[ci]
            -- judge by THICKNESS only: transition bands along an edge are
            -- thin but can be very long (a gradient ramp between the outline
            -- and the fill), so a total-pixel-count cap would miss them.
            --
            -- Components touching 3+ surrounding colours are normally
            -- protected (detail), but a TINY one (<= max_width^2 pixels) is
            -- a single anti-aliasing step on a gradient staircase - it sits
            -- between three or four shades. For those, use the most-distant
            -- pair of surrounding colours (e.g. black and cream) as the two
            -- sides of the transition.
            local tiny = #comp.pixels <= max_width * max_width
            if #fl >= 1 and (#fl <= 2 or tiny) and comp.maxd * 2 <= max_width + 1 then
              local f1, f2 = fl[1], fl[2]
              if #fl > 2 then
                local bd = -1
                for i = 1, #fl do
                  for j = i + 1, #fl do
                    local dd = rgba_dist2(fl[i], fl[j])
                    if dd > bd then
                      bd = dd
                      f1, f2 = fl[i], fl[j]
                    end
                  end
                end
              end
              if #fl == 2 then
                -- two surrounding colours: the component must be a blend of
                -- them (anti-aliasing signature) and they must genuinely differ
                if rgba_dist2(f1, f2) <= tol2 then
                  -- same colour twice: treat as one flank
                  f2 = nil
                else
                  local f1r, f1g, f1b, f1a = pc.rgbaR(f1), pc.rgbaG(f1), pc.rgbaB(f1), pc.rgbaA(f1)
                  local f2r, f2g, f2b, f2a = pc.rgbaR(f2), pc.rgbaG(f2), pc.rgbaB(f2), pc.rgbaA(f2)
                  local rr, rg, rb, ra = pc.rgbaR(comp.rep), pc.rgbaG(comp.rep), pc.rgbaB(comp.rep), pc.rgbaA(comp.rep)
                  local s1, s2, s3, s4 = f2r - f1r, f2g - f1g, f2b - f1b, f2a - f1a
                  local seg2 = s1 * s1 + s2 * s2 + s3 * s3 + s4 * s4
                  if seg2 == 0 then
                    f2 = nil
                  else
                    local t = ((rr - f1r) * s1 + (rg - f1g) * s2 + (rb - f1b) * s3 + (ra - f1a) * s4) / seg2
                    local pr = f1r + s1 * t
                    local pg = f1g + s2 * t
                    local pb = f1b + s3 * t
                    local pa = f1a + s4 * t
                    local d = (rr - pr) ^ 2 + (rg - pg) ^ 2 + (rb - pb) ^ 2 + (ra - pa) ^ 2
                    if t < 0 or t > 1 or d > tol2 then
                      -- not a blend: intentional detail, leave it alone
                      f1, f2 = nil, nil
                    end
                  end
                end
              end
              if f1 then
                -- multi-source BFS inside the component from its border,
                -- carrying the nearer flank colour
                local distC, pay = {}, {}
                local queue, qh = {}, 1
                for _, j in ipairs(comp.pixels) do
                  local jx = (j - 1) % w
                  local jy = math.floor((j - 1) / w)
                  for dy = -1, 1 do
                    for dx = -1, 1 do
                      local nx, ny = jx + dx, jy + dy
                      if nx >= 0 and nx < w and ny >= 0 and ny < h then
                        local k = ny * w + nx + 1
                        if comp_id[k] ~= ci then
                          local nc = work:getPixel(nx, ny)
                          -- match the flank this border pixel actually touches
                          local flank
                          if rgba_dist2(nc, f1) <= tol2 then
                            flank = f1
                          elseif f2 and rgba_dist2(nc, f2) <= tol2 then
                            flank = f2
                          end
                          if flank and distC[j] == nil then
                            distC[j] = 1
                            pay[j] = flank
                            queue[#queue + 1] = j
                          end
                        end
                      end
                    end
                  end
                end
                while qh <= #queue do
                  local j = queue[qh]
                  qh = qh + 1
                  local jx = (j - 1) % w
                  local jy = math.floor((j - 1) / w)
                  local nd = distC[j] + 1
                  for dy = -1, 1 do
                    for dx = -1, 1 do
                      if dx ~= 0 or dy ~= 0 then
                        local nx, ny = jx + dx, jy + dy
                        if nx >= 0 and nx < w and ny >= 0 and ny < h then
                          local k = ny * w + nx + 1
                          if comp_id[k] == ci and distC[k] == nil then
                            distC[k] = nd
                            pay[k] = pay[j]
                            queue[#queue + 1] = k
                          end
                        end
                      end
                    end
                  end
                end
                for _, j in ipairs(comp.pixels) do
                  local col = pay[j]
                  if col then
                    local jx = (j - 1) % w
                    local jy = math.floor((j - 1) / w)
                    local own = work:getPixel(jx, jy)
                    local na = pc.rgbaA(own)
                    local fa = pc.rgbaA(col)
                    local final_a = na
                    if fa < na then final_a = fa end
                    local out = pc.rgba(pc.rgbaR(col), pc.rgbaG(col), pc.rgbaB(col), final_a)
                    -- only real changes count; writing the same colour again
                    -- would make the iteration never converge
                    if out ~= own and writable(jx, jy) then
                      work:putPixel(jx, jy, out)
                      applied = applied + 1
                    end
                  end
                end
              end
            end
          end

          return applied
        end

        -- semi pass once (no cascade into soft shadows), then the component
        -- pass judges every colour-connected group as a whole
        local n = scan_semi_pass()
        replaced = replaced + n
        for _ = 1, 3 do
          n = scan_edge_orphan_pass()
          replaced = replaced + n
          if n == 0 then break end
        end
        -- iterate: a gradient ramp between two flats is a chain of thin
        -- components, and one pass only moves each layer one step towards
        -- its neighbours - repeating pushes them out to the two end colours
        for _ = 1, 6 do
          n = scan_component_pass()
          replaced = replaced + n
          if n == 0 then break end
        end

        if replaced > 0 then
          cel.image = work
        end
      end
    end
  end)

  app.refresh()
  return { replaced = replaced }
end
-- ---------------------------------------------------------------------------
-- 7. Despeckle (single pixels)
-- ---------------------------------------------------------------------------

-- Replaces single pixels with their surrounding colour.
--
-- A pixel counts as "single" when ALL EIGHT of its neighbours (orthogonal and
-- diagonal) are different from it. Such a pixel takes the neighbour colour
-- that occurs most often; when two or more colours share that highest count,
-- the DARKEST one wins (ties in darkness go to the more opaque one, then to
-- the smaller RGB sum, so the result is deterministic).
--
-- Guarantees kept from the other pixel commands: only existing pixels are
-- touched (transparent areas are never filled), a pixel's opacity never
-- increases, a selection clips the result, and the whole run is one undo step.
--
-- opts fields:
--   layer      Layer (defaults to the active layer)
--   tolerance  number 0..255, RGBA distance that still counts as "the same colour"
--   all_frames boolean
-- Returns { replaced = n }.
function despeckle(opts)
  local spr = app.activeSprite
  if not spr then return nil end
  local layer = opts.layer or app.activeLayer
  if not layer then return nil end

  local tol = math.max(0, math.min(255, math.floor(opts.tolerance or 24)))
  local tol2 = tol * tol
  local frames = frames_to_process(spr, { all_frames = opts.all_frames })
  local inside = selection_filter(spr)
  local replaced = 0

  -- ranking: most frequent, then darkest, then more opaque, then smaller RGB sum
  local function better(a, b)
    if a.count ~= b.count then return a.count > b.count end
    local la = 0.299 * pc.rgbaR(a.col) + 0.587 * pc.rgbaG(a.col) + 0.114 * pc.rgbaB(a.col)
    local lb = 0.299 * pc.rgbaR(b.col) + 0.587 * pc.rgbaG(b.col) + 0.114 * pc.rgbaB(b.col)
    if la ~= lb then return la < lb end
    local aa, ab = pc.rgbaA(a.col), pc.rgbaA(b.col)
    if aa ~= ab then return aa > ab end
    return (pc.rgbaR(a.col) + pc.rgbaG(a.col) + pc.rgbaB(a.col))
      < (pc.rgbaR(b.col) + pc.rgbaG(b.col) + pc.rgbaB(b.col))
  end

  app.transaction(function()
    for _, frame in ipairs(frames) do
      local cel = layer:cel(frame)
      if cel then
        local img = cel.image
        local w, h = img.width, img.height
        -- clone + assign back at the end: one undo step
        local work = img:clone()
        local ox, oy = cel.position.x, cel.position.y
        local changes = {}

        for y = 0, h - 1 do
          for x = 0, w - 1 do
            local c = work:getPixel(x, y)
            if pc.rgbaA(c) > 0 and (inside == nil or inside(ox + x, oy + y)) then
              local nb = {}
              local complete = true
              for dy = -1, 1 do
                for dx = -1, 1 do
                  if dx ~= 0 or dy ~= 0 then
                    local nx, ny = x + dx, y + dy
                    if nx < 0 or nx >= w or ny < 0 or ny >= h then
                      complete = false
                      break
                    end
                    nb[#nb + 1] = work:getPixel(nx, ny)
                  end
                end
                if not complete then break end
              end

              if complete then
                -- "single" = every one of the eight neighbours differs from it
                local all_different = true
                for _, v in ipairs(nb) do
                  if rgba_dist2(v, c) <= tol2 then
                    all_different = false
                    break
                  end
                end

                if all_different then
                  -- cluster the neighbours by tolerance and count them
                  local cands = {}
                  for _, v in ipairs(nb) do
                    local found = nil
                    for _, cd in ipairs(cands) do
                      if rgba_dist2(v, cd.col) <= tol2 then
                        found = cd
                        break
                      end
                    end
                    if found then
                      found.count = found.count + 1
                      found.votes[v] = (found.votes[v] or 0) + 1
                    else
                      local votes = {}
                      votes[v] = 1
                      cands[#cands + 1] = { col = v, count = 1, votes = votes }
                    end
                  end

                  -- most frequent, darkest on a tie
                  local best = cands[1]
                  for i = 2, #cands do
                    if better(cands[i], best) then best = cands[i] end
                  end

                  -- take the exact colour most represented inside that cluster
                  local rep, best_v = nil, 0
                  for v, n in pairs(best.votes) do
                    if n > best_v then
                      best_v = n
                      rep = v
                    end
                  end

                  if rep then
                    local na = pc.rgbaA(c)
                    local ra = pc.rgbaA(rep)
                    local final_a = na
                    if ra < na then final_a = ra end
                    local out = pc.rgba(pc.rgbaR(rep), pc.rgbaG(rep), pc.rgbaB(rep), final_a)
                    if out ~= c then
                      changes[#changes + 1] = { x = x, y = y, c = out }
                    end
                  end
                end
              end
            end
          end
        end

        for _, ch in ipairs(changes) do
          work:putPixel(ch.x, ch.y, ch.c)
          replaced = replaced + 1
        end
        if #changes > 0 then
          cel.image = work
        end
      end
    end
  end)

  app.refresh()
  return { replaced = replaced }
end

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
  -- Cell bounds must use ceil on the far edge: the reference pipeline cuts the
  -- grid that way, and floor leaves every cell one pixel short (232 of 240 rows
  -- differ), which shifts every sampled colour.
  local sx, sy = w / out_w, h / out_h
  local votes = {}
  for cy = 0, out_h - 1 do
    local y0 = math.min(h - 1, math.floor(cy * sy))
    local y1 = math.min(h, math.ceil((cy + 1) * sy))
    if y1 <= y0 then y1 = math.min(h, y0 + 1) end
    for cx = 0, out_w - 1 do
      local x0 = math.min(w - 1, math.floor(cx * sx))
      local x1 = math.min(w, math.ceil((cx + 1) * sx))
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

  -- Greedy selection over ALL colours present in the image (missing weights
  -- count as 0), so a leg can always fill up to `want` entries: the vote leg in
  -- particular has zero-weight colours that are still valid region colours.
  local function greedy(weight, want, merge)
    -- `hcols` is in source-scan order, which is the stable tie-break the
    -- reference implementation uses (argsort with kind="stable"); sorting by
    -- colour key instead shifts every same-weight choice and the palette drifts.
    local order = {}
    for i, k in ipairs(hcols) do order[i] = i end
    table.sort(order, function(ia, ib)
      local wa = weight[hcols[ia]] or 0
      local wb = weight[hcols[ib]] or 0
      if wa ~= wb then return wa > wb end
      -- ties by ascending colour key: the reference histograms are key-sorted
      -- and it uses a stable argsort, so this reproduces its choice exactly
      return hcols[ia] < hcols[ib]
    end)
    local keys = {}
    for _, i in ipairs(order) do keys[#keys + 1] = hcols[i] end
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

  -- make sure the two anchors the black/white steps rely on exist, and report
  -- the black index explicitly: assuming "black is the last entry" breaks as
  -- soon as the union already contained black, which silently painted the
  -- contour with an arbitrary colour
  add({ 255, 255, 255 })
  add({ 0, 0, 0 })
  local black_i = #pal
  for i, c in ipairs(pal) do
    if c[1] == 0 and c[2] == 0 and c[3] == 0 then black_i = i break end
  end
  return pal, black_i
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
  local pal, black_i = mine_palette(px, cfg, out_w, out_h)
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
    local y0 = math.min(h - 1, math.floor(cy * sy))
    local y1 = math.min(h, math.ceil((cy + 1) * sy))
    if y1 <= y0 then y1 = math.min(h, y0 + 1) end
    for cx = 0, out_w - 1 do
      local x0 = math.min(w - 1, math.floor(cx * sx))
      local x1 = math.min(w, math.ceil((cx + 1) * sx))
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
        local function differs(nx, ny)
          if nx < 0 or nx >= out_w or ny < 0 or ny >= out_h then return false end
          return cell_lab[ny * out_w + nx + 1].lab ~= li
        end
        if differs(cx - 1, cy) or differs(cx + 1, cy)
          or differs(cx, cy - 1) or differs(cx, cy + 1) then
          li = black_i
        end
      end
      local col = pal[li]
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
    merge_vote = opts.merge_vote or 46,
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

-- ---------------------------------------------------------------------------
-- Registration
-- ---------------------------------------------------------------------------

function init(plugin)
  local labels = ui_labels()

  -- Built-in hair brush: reinstall the stamp into slot 1 on every startup if
  -- it is missing from user.aseprite-brushes. The file is user-editable, so
  -- Aseprite rewrites it on exit from its in-memory list; a stale running
  -- instance can therefore erase it. Re-checking on load makes the brush
  -- effectively built in (Alt+1) without re-importing by hand.
  local function _install_hair_brush()
    local path = (os.getenv("APPDATA") or "") .. "/Aseprite/user.aseprite-brushes"
    if path == "/Aseprite/user.aseprite-brushes" then return end
    local fh = io.open(path, "rb")
    local content = fh and fh:read("*a") or ""
    if fh then fh:close() end
    if content:find('type="image"', 1, true) and content:find('width="96"', 1, true) then
      return  -- already installed
    end
    local b64 = [[AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/KCAc/9jMuP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9jMuP/YzLj/2My4/yggHP/YzLj/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/18u3/9fLt//Xy7f/18u3/9fLt/8oIBz/18u3/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9bKtv/Wyrb/1sq2/9bKtv/Wyrb/1sq2/9bKtv/Wyrb/1sq2/yggHP/Wyrb/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/VybX/1cm1/9XJtf/VybX/1cm1/9XJtf/VybX/1cm1/9XJtf/VybX/1cm1/9XJtf/VybX/KCAc/9XJtf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/1Mi1/9TItf/UyLX/1Mi1/9TItf/UyLX/1Mi1/9TItf/UyLX/1Mi1/9TItf/UyLX/1Mi1/9TItf/UyLX/1Mi1/9TItf8oIBz/1Mi1/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/9TItP/UyLT/1Mi0/yggHP/UyLT/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/08ez/9PHs//Tx7P/KCAc/9PHs/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs//SxrP/0saz/9LGs/8oIBz/0saz/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/0cWy/9HFsv/RxbL/KCAc/9HFsv8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf/RxbH/0cWx/9HFsf8oIBz/0cWx/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/0MSw/9DEsP/QxLD/KCAc/9DEsP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/z8Ow/8/DsP/Pw7D/KCAc/8/DsP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/87Cr//Owq//zsKv/yggHP/Owq//KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv/Owq7/zsKu/87Crv8oIBz/zsKu/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv/Nwa7/zcGu/83Brv8oIBz/zcGu/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/zMCt/8zArf/MwK3/KCAc/8zArf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/y7+s/8u/rP/Lv6z/KCAc/8u/rP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/8u/q//Lv6v/y7+r/yggHP/Lv6v/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/8q+q//Kvqv/yr6r/yggHP/Kvqv/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/8m9qv/Jvar/yb2q/yggHP/Jvar/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/yggHP/IvKn/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/8i8qf/IvKn/yLyp/yggHP/IvKn/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/x7uo/8e7qP/Hu6j/KCAc/8e7qP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/xrqn/8a6p//Guqf/KCAc/8a6p/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv/Fuab/xbmm/8W5pv8oIBz/xbmm/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/8S4pv/EuKb/xLim/yggHP/EuKb/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/xLil/8S4pf/EuKX/KCAc/8S4pf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP/Dt6T/w7ek/8O3pP8oIBz/w7ek/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/8K2pP/CtqT/wrak/yggHP/CtqT/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/wbWj/8G1o//BtaP/KCAc/8G1o/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov/BtaL/wbWi/8G1ov8oIBz/wbWi/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/8C0of/AtKH/wLSh/yggHP/AtKH/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/7+zof+/s6H/v7Oh/7+zof+/s6H/v7Oh/7+zof+/s6H/v7Oh/7+zof+/s6H/v7Oh/7+zof+/s6H/v7Oh/7+zof+/s6H/v7Oh/7+zof+/s6H/KCAc/7+zof8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/76yoP++sqD/vrKg/76yoP++sqD/vrKg/76yoP++sqD/vrKg/76yoP++sqD/vrKg/76yoP++sqD/vrKg/76yoP++sqD/vrKg/76yoP8oIBz/vrKg/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP++sp//vrKf/76yn/++sp//vrKf/76yn/++sp//vrKf/76yn/++sp//vrKf/76yn/++sp//vrKf/76yn/++sp//vrKf/yggHP++sp//KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+9sZ7/vbGe/72xnv+9sZ7/vbGe/72xnv+9sZ7/vbGe/72xnv+9sZ7/vbGe/72xnv+9sZ7/vbGe/72xnv+9sZ7/vbGe/yggHP+9sZ7/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+8sJ7/vLCe/7ywnv+8sJ7/vLCe/7ywnv+8sJ7/vLCe/7ywnv+8sJ7/vLCe/7ywnv+8sJ7/vLCe/7ywnv+8sJ7/KCAc/7ywnv8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/u6+d/7uvnf+7r53/u6+d/7uvnf+7r53/u6+d/7uvnf+7r53/u6+d/7uvnf+7r53/u6+d/7uvnf+7r53/KCAc/7uvnf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/u6+c/7uvnP+7r5z/u6+c/7uvnP+7r5z/u6+c/7uvnP+7r5z/u6+c/7uvnP+7r5z/u6+c/7uvnP+7r5z/KCAc/7uvnP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/uq6c/7qunP+6rpz/uq6c/7qunP+6rpz/uq6c/7qunP+6rpz/uq6c/7qunP+6rpz/uq6c/7qunP8oIBz/uq6c/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+5rZv/ua2b/7mtm/+5rZv/ua2b/7mtm/+5rZv/ua2b/7mtm/+5rZv/ua2b/7mtm/+5rZv/ua2b/7mtm/+5rZv/KCAc/7mtm/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+4rJr/uKya/7ismv+4rJr/uKya/7ismv+4rJr/uKya/7ismv+4rJr/uKya/7ismv+4rJr/uKya/7ismv+4rJr/KCAc/7ismv8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+4rJn/uKyZ/7ismf+4rJn/uKyZ/7ismf+4rJn/uKyZ/7ismf+4rJn/uKyZ/7ismf+4rJn/uKyZ/7ismf+4rJn/KCAc/7ismf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/7ermf+3q5n/t6uZ/7ermf+3q5n/t6uZ/7ermf+3q5n/t6uZ/7ermf+3q5n/t6uZ/7ermf+3q5n/t6uZ/7ermf+3q5n/KCAc/7ermf8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/7aqmP+2qpj/tqqY/7aqmP+2qpj/tqqY/7aqmP+2qpj/tqqY/7aqmP+2qpj/tqqY/7aqmP+2qpj/tqqY/7aqmP+2qpj/tqqY/yggHP+2qpj/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/tamX/7Wpl/+1qZf/tamX/7Wpl/+1qZf/tamX/7Wpl/+1qZf/tamX/7Wpl/+1qZf/tamX/7Wpl/+1qZf/tamX/7Wpl/+1qZf/tamX/yggHP+1qZf/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/tKiX/7Sol/+0qJf/tKiX/7Sol/+0qJf/tKiX/7Sol/+0qJf/tKiX/7Sol/+0qJf/tKiX/7Sol/+0qJf/tKiX/7Sol/+0qJf/tKiX/7Sol/8oIBz/tKiX/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/tKiW/7Solv+0qJb/KCAc/7Solv8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/7Onlf+zp5X/s6eV/yggHP+zp5X/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/7KmlP+yppT/sqaU/yggHP+yppT/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP+xpZT/saWU/7GllP8oIBz/saWU/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/saWT/7Glk/+xpZP/KCAc/7Glk/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/7Ckkv+wpJL/sKSS/yggHP+wpJL/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv+vo5L/r6OS/6+jkv8oIBz/r6OS/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf+uopH/rqKR/66ikf8oIBz/rqKR/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/rqKQ/66ikP+uopD/KCAc/66ikP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//raGP/62hj/+toY//KCAc/62hj/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/6ygj/+soI//rKCP/yggHP+soI//KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/6ufjv+rn47/q5+O/yggHP+rn47/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/6ufjf+rn43/q5+N/yggHP+rn43/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf+qno3/qp6N/6qejf8oIBz/qp6N/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP+pnYz/qZ2M/6mdjP8oIBz/qZ2M/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/+onIv/qJyL/6ici/8oIBz/qJyL/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv+onIr/qJyK/6iciv8oIBz/qJyK/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/6ebiv+nm4r/p5uK/yggHP+nm4r/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/6aaif+mmon/ppqJ/yggHP+mmon/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/6WZiP+lmYj/pZmI/yggHP+lmYj/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/pJiI/6SYiP+kmIj/KCAc/6SYiP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/pJiH/6SYh/+kmIf/KCAc/6SYh/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv+jl4b/o5eG/6OXhv8oIBz/o5eG/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/6KWhf+iloX/opaF/yggHP+iloX/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/6GVhf+hlYX/oZWF/yggHP+hlYX/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/oZWE/6GVhP+hlYT/KCAc/6GVhP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/+glIP/oJSD/6CUg/8oIBz/oJSD/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/5+Tg/+fk4P/n5OD/yggHP+fk4P/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/npKC/56Sgv+ekoL/KCAc/56Sgv8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf+ekoH/npKB/56Sgf8oIBz/npKB/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/52RgP+dkYD/nZGA/52RgP+dkYD/nZGA/52RgP+dkYD/nZGA/52RgP+dkYD/nZGA/52RgP+dkYD/nZGA/52RgP+dkYD/nZGA/52RgP+dkYD/KCAc/52RgP8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+ckID/nJCA/5yQgP+ckID/nJCA/5yQgP+ckID/nJCA/5yQgP+ckID/nJCA/5yQgP+ckID/nJCA/5yQgP+ckID/nJCA/5yQgP8oIBz/nJCA/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/m49//5uPf/+bj3//m49//5uPf/+bj3//m49//5uPf/+bj3//m49//5uPf/+bj3//m49//5uPf/+bj3//KCAc/5uPf/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/5uPfv+bj37/m49+/5uPfv+bj37/m49+/5uPfv+bj37/m49+/5uPfv+bj37/m49+/5uPfv8oIBz/m49+/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+ajn7/mo5+/5qOfv+ajn7/mo5+/5qOfv+ajn7/mo5+/5qOfv+ajn7/mo5+/yggHP+ajn7/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/mY19/5mNff+ZjX3/mY19/5mNff+ZjX3/mY19/5mNff+ZjX3/KCAc/5mNff8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKCAc/5iMfP+YjHz/mIx8/5iMfP+YjHz/mIx8/5iMfP8oIBz/mIx8/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+YjHv/mIx7/5iMe/+YjHv/mIx7/yggHP+YjHv/KCAc/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggHP+Xi3v/l4t7/5eLe/+Xi3v/KCAc/5eLe/8oIBz/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/lop6/5aKev8oIBz/lop6/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/lop6/5aKev8oIBz/lop6/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/lop6/5aKev8oIBz/lop6/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoIBz/lop6/5aKev8oIBz/lop6/yggHP8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA]]
    local NL = string.char(10)
    local xml = '<?xml version="1.0" encoding="utf-8"?>' .. NL .. '<brushes>' .. NL
      .. '    <brush type="image" size="96" angle="0" imagecolor="false">' .. NL
      .. '        <image width="96" height="100" format="rgba">' .. b64 .. '</image>' .. NL
      .. '    </brush>' .. NL .. '    <brush/>' .. NL .. '    <brush/>' .. NL .. '    <brush/>' .. NL .. '    <brush/>' .. NL .. '</brushes>' .. NL
    local out = io.open(path, "wb")
    if out then out:write(xml); out:close() end
  end
  _install_hair_brush()


  plugin:newCommand{
    id = "HideBottomLayer",
    title = labels.toggle_title,
    group = "layer_properties",
    onclick = function()
      if not app.activeSprite then
        app.alert(labels.no_sprite)
        return
      end
      -- Pure-preview hide: duplicate -> hide bottom layer on the copy only.
      -- The source sprite (pixels, layers, file) is never modified, so
      -- saving/exporting the source afterwards still contains the bottom
      -- layer; the preview copy shows the hidden state when exported.
      toggle_bottom_layer()
      app.refresh()
    end,
  }

  plugin:newCommand{
    id = "DropShadow",
    title = labels.shadow_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end

      local dlg = Dialog{ title = labels.shadow_title }
      if not dlg then return end

      dlg:label{ label = labels.about }
      dlg:separator{}
      dlg:number{ id = "dx", label = labels.offset_x, text = "1", decimals = 0 }
      dlg:number{ id = "dy", label = labels.offset_y, text = "1", decimals = 0 }
      dlg:number{ id = "softness", label = labels.softness, text = "0", decimals = 0 }
      dlg:separator{}
      dlg:combobox{
        id = "mode", label = labels.color_mode,
        option = labels.mode_custom,
        options = { labels.mode_darken, labels.mode_custom, labels.mode_palette },
      }
      dlg:color{ id = "color", label = labels.custom_color, color = Color{ r = 0, g = 0, b = 0, a = 255 } }
      dlg:number{ id = "darken", label = labels.darken, text = "60", decimals = 0 }
      dlg:number{ id = "opacity", label = labels.opacity, text = "60", decimals = 0 }
      dlg:separator{}
      dlg:combobox{
        id = "output", label = labels.output,
        option = labels.out_layer,
        options = { labels.out_layer, labels.out_merge },
      }
      dlg:combobox{
        id = "scope", label = labels.scope,
        option = labels.scope_cel,
        options = { labels.scope_cel, labels.scope_frames },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local mode = "darken"
      if data.mode == labels.mode_custom then mode = "custom"
      elseif data.mode == labels.mode_palette then mode = "palette" end

      apply_drop_shadow{
        layer = app.activeLayer,
        dx = data.dx,
        dy = data.dy,
        softness = data.softness,
        mode = mode,
        color = data.color,
        darken = math.max(0, math.min(100, data.darken)),
        opacity = math.max(0, math.min(100, data.opacity)),
        output = (data.output == labels.out_merge) and "merge" or "layer",
        all_frames = (data.scope == labels.scope_frames),
      }
    end,
  }

  plugin:newCommand{
    id = "FlattenColors",
    title = labels.flatten_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end
      if spr.colorMode == ColorMode.INDEXED then
        app.alert(labels.ft_indexed)
        return
      end

      local dlg = Dialog{ title = labels.flatten_title }
      if not dlg then return end

      dlg:label{ label = labels.flatten_about }
      dlg:separator{}
      dlg:number{ id = "tolerance", label = labels.ft_tolerance, text = "24", decimals = 0 }
      dlg:number{ id = "black_tol", label = labels.ft_black, text = "0", decimals = 0 }
      dlg:check{ id = "clear_semi", text = labels.ft_clear, selected = true }
      dlg:separator{}
      dlg:combobox{
        id = "scope", label = labels.scope,
        option = labels.scope_cel,
        options = { labels.scope_cel, labels.scope_frames },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local res = flatten_colors{
        layer = app.activeLayer,
        tolerance = data.tolerance,
        black_tol = data.black_tol,
        clear_semi = data.clear_semi,
        all_frames = (data.scope == labels.scope_frames),
      }
      if res then
        local msg = string.format(labels.ft_summary, res.before, res.after, res.cleared)
        if res.black and res.black > 0 then
          msg = msg .. " " .. string.format(labels.ft_black_hit, res.black)
        end
        app.alert(msg)
      end
    end,
  }

  plugin:newCommand{
    id = "PerfectPixel",
    title = labels.pp_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end

      local dlg = Dialog{ title = labels.pp_title }
      if not dlg then return end

      dlg:label{ label = labels.pp_about }
      dlg:separator{}
      dlg:combobox{
        id = "sampling", label = labels.pp_sampling,
        option = labels.pp_s_center,
        options = { labels.pp_s_majority, labels.pp_s_center, labels.pp_s_median },
      }
      dlg:combobox{
        id = "grid", label = labels.pp_grid,
        option = labels.pp_g_manual,
        options = { labels.pp_g_auto, labels.pp_g_manual },
      }
      dlg:number{ id = "grid_w", label = labels.pp_grid_w, text = "32", decimals = 0 }
      dlg:number{ id = "grid_h", label = labels.pp_grid_h, text = "32", decimals = 0 }
      dlg:number{ id = "merge", label = labels.pp_merge, text = "10", decimals = 0 }
      dlg:separator{}
      dlg:combobox{
        id = "output", label = labels.pp_output,
        option = labels.pp_o_sprite,
        options = { labels.pp_o_sprite, labels.pp_o_layer },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local method = "majority"
      if data.sampling == labels.pp_s_center then method = "center"
      elseif data.sampling == labels.pp_s_median then method = "median" end

      local manual = (data.grid == labels.pp_g_manual)
      local out_sprite = (data.output == labels.pp_o_sprite)

      local res, err = perfect_pixel_restore{
        method = method,
        grid_w = manual and data.grid_w or 0,
        grid_h = manual and data.grid_h or 0,
        merge_tol = math.max(0, math.min(255, data.merge or 0)),
        output = out_sprite and "sprite" or "layer",
        frame = app.frame,
      }
      if not res then
        if err == "pp_no_sel" then
          app.alert(labels.pp_no_sel)
        elseif err == "pp_fail" then
          app.alert(labels.pp_fail)
        else
          app.alert(labels.no_layer)
        end
        return
      end
      if res.auto and (res.cell_w < 4 or res.cell_w > 20 or res.cell_h < 4 or res.cell_h > 20) then
        app.alert(string.format(labels.pp_bad_size, res.cell_w, res.cell_h))
      end
      local msg
      if out_sprite then
        msg = string.format(labels.pp_result_sprite, res.cell_w, res.cell_h, res.nw, res.nh)
      else
        msg = string.format(labels.pp_result_layer, res.cell_w, res.cell_h, res.nw, res.nh)
      end
      if res.colors_before then
        msg = msg .. " " .. string.format(labels.pp_colors, res.colors_before, res.colors_after)
      end
      app.alert(msg)
    end,
  }

  plugin:newCommand{
    id = "RedrawOutline",
    title = labels.ro_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end

      local dlg = Dialog{ title = labels.ro_title }
      if not dlg then return end

      dlg:label{ label = labels.ro_about }
      dlg:separator{}
      dlg:number{ id = "dark", label = labels.ro_dark, text = "60", decimals = 0 }
      dlg:number{ id = "max_line", label = labels.ro_max_line, text = "5", decimals = 0 }
      dlg:number{ id = "width", label = labels.ro_width, text = "2", decimals = 0 }
      dlg:color{ id = "color", label = labels.ro_color, color = Color{ r = 0, g = 0, b = 0, a = 255 } }
      dlg:separator{}
      dlg:combobox{
        id = "output", label = labels.ro_output,
        option = labels.ro_o_replace,
        options = { labels.ro_o_replace, labels.ro_o_layer },
      }
      dlg:combobox{
        id = "scope", label = labels.scope,
        option = labels.scope_cel,
        options = { labels.scope_cel, labels.scope_frames },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local res, err = redraw_contour{
        layer = app.activeLayer,
        dark_threshold = data.dark,
        max_line_width = data.max_line,
        width = data.width,
        color = data.color,
        output = (data.output == labels.ro_o_layer) and "layer" or "replace",
        all_frames = (data.scope == labels.scope_frames),
      }
      if not res then
        app.alert(err == "ro_fail" and labels.ro_fail or labels.no_layer)
        return
      end
      app.alert(string.format(labels.ro_summary, res.contours, res.width, res.pixels, res.adjusted))
    end,
  }
  plugin:newCommand{
    id = "Denoise",
    title = labels.de_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end

      local dlg = Dialog{ title = labels.de_title }
      if not dlg then return end

      dlg:label{ label = labels.de_about }
      dlg:separator{}
      dlg:number{ id = "maxw", label = labels.de_maxw, text = "4", decimals = 0 }
      dlg:number{ id = "tol", label = labels.de_tol, text = "24", decimals = 0 }
      dlg:separator{}
      dlg:combobox{
        id = "scope", label = labels.scope,
        option = labels.scope_cel,
        options = { labels.scope_cel, labels.scope_frames },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local res = denoise{
        layer = app.activeLayer,
        tolerance = data.tol,
        max_width = data.maxw,
        all_frames = (data.scope == labels.scope_frames),
      }
      if res then
        app.alert(string.format(labels.de_summary, res.replaced))
      end
    end,
  }

  plugin:newCommand{
    id = "Despeckle",
    title = labels.ds_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end

      local dlg = Dialog{ title = labels.ds_title }
      if not dlg then return end

      dlg:label{ label = labels.ds_about }
      dlg:separator{}
      dlg:number{ id = "tol", label = labels.de_tol, text = "24", decimals = 0 }
      dlg:separator{}
      dlg:combobox{
        id = "scope", label = labels.scope,
        option = labels.scope_cel,
        options = { labels.scope_cel, labels.scope_frames },
      }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end

      local res = despeckle{
        layer = app.activeLayer,
        tolerance = data.tol,
        all_frames = (data.scope == labels.scope_frames),
      }
      if res then
        app.alert(string.format(labels.ds_summary, res.replaced))
      end
    end,
  }

  plugin:newCommand{
    id = "Pixelate",
    title = labels.pix_title,
    group = "edit_fx",
    onclick = function()
      local spr = app.activeSprite
      if not spr then
        app.alert(labels.no_sprite)
        return
      end
      if not app.activeLayer then
        app.alert(labels.no_layer)
        return
      end
      local cel = app.activeLayer:cel(app.frame)
      if not cel then
        app.alert(labels.no_cel or labels.no_layer)
        return
      end
      local sw, sh = cel.image.width, cel.image.height
      -- default target: the same 1/3.34 scale the reference art uses
      local def_w = math.max(1, math.floor(sw / 3.34 + 0.5))
      local def_h = math.max(1, math.floor(sh / 3.37 + 0.5))

      local dlg = Dialog{ title = labels.pix_title }
      if not dlg then return end

      dlg:label{ label = labels.pix_about }
      dlg:separator{}
      dlg:number{ id = "ow", label = labels.pix_w, text = tostring(def_w), decimals = 0 }
      dlg:number{ id = "oh", label = labels.pix_h, text = tostring(def_h), decimals = 0 }
      dlg:separator{}
      dlg:number{ id = "dark", label = labels.pix_dark, text = "50", decimals = 0 }
      dlg:number{ id = "mv", label = labels.pix_mv, text = "46", decimals = 0 }
      dlg:number{ id = "mh", label = labels.pix_mh, text = "24", decimals = 0 }
      dlg:number{ id = "nh", label = labels.pix_nh, text = "14", decimals = 0 }
      dlg:separator{}
      dlg:button{ id = "ok", text = "OK", focus = true }
      dlg:button{ id = "cancel", text = "Cancel" }
      dlg:show()

      local data = dlg.data
      if not data.ok then return end
      if data.ow >= sw or data.oh >= sh then
        app.alert(labels.pix_err_size)
        return
      end

      local res = pixelate{
        out_w = data.ow, out_h = data.oh,
        dark_T = data.dark,
        merge_vote = data.mv, merge_hist = data.mh, n_hist = data.nh,
        frame = app.frame,
      }
      if res then
        app.alert(string.format(labels.pix_summary, res.w, res.h, res.colors))
      end
    end,
  }
end
