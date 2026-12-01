# Aseprite Better

A small collection of quality-of-life commands for [Aseprite](https://www.aseprite.org/),
bundled in one extension.

![preview](docs/preview.png)

## Selection support

**If a selection exists, every pixel-based command only modifies pixels inside
it** — everything outside keeps its original value. The artwork outside the
selection still provides context (shadows, contours and components are computed
from the whole layer), so no artificial edges appear at the selection border.

| Command | Behaviour with a selection |
|---|---|
| Drop Shadow | Only the selected artwork casts a shadow |
| Flatten Colors | Only selected pixels are counted and remapped |
| Denoise | Only selected pixels are cleaned |
| Redraw Contour | Contours are detected on the whole layer, but only the selected part is redrawn; outside pixels are restored untouched |
| Perfect Pixel | Analyses the selection's bounding box and builds the result from that region |
| Toggle Bottom Layer | Not pixel-based — ignores the selection |

## Commands

### 1. Toggle Visibility of Bottom Layer

Toggles the bottom-most layer (Layer 1) — the layer at the bottom of the Layers
panel — regardless of which layer is currently selected. Useful for flipping
backgrounds or reference layers on and off while drawing.

Aseprite's built-in `LayerVisibility` command only affects the *active* layer;
this one always targets the bottom of the stack.

### 2. Drop Shadow

Generates a drop shadow from the active layer's artwork. Pixel edges stay crisp —
no anti-aliasing is introduced.

| Mode | What it produces |
|---|---|
| **Darken artwork** | Shadow color = each pixel's own color scaled by "Keep brightness %". Organic, palette-consistent shadows. |
| **Custom color** | One flat color for the whole shadow. Default: **black at 60% opacity** — the classic look. |
| **Snap to palette** | Like custom color, but snapped to the nearest entry of the sprite palette. |

Options: offset X/Y (negatives allowed), softness (alpha box-blur radius; 0 = hard
pixel-art edges), opacity, output (new layer below / merged into current layer),
scope (current frame / all frames of the layer).

### 3. Flatten Colors

`Edit → FX → Flatten Colors` (`编辑 → FX → 扁平化`).

Removes the two things that make pixel art look "muddy":

- **Semi-transparent pixels** (0 < alpha < 100%) become **fully transparent**.
- **Similar colors** are merged into one, so the artwork ends up with few flat
  colors and no visible gradients. The tolerance controls how far apart two
  colors may be and still count as "the same".

The color histogram is collected across all processed frames before clustering, so
the same input color always maps to the same output color in every frame — the
flattening stays consistent over an animation.

A summary is shown afterwards, e.g. `Flattened: 118 colors → 24, cleared 312
semi-transparent pixel(s)`.

**Black threshold** is a separate tolerance measured from pure black: any color
whose **every channel** is at or below the value is snapped to `#000000` before
the normal merge runs. That is how dark noise, off-black outlines and near-black
shadows collapse into one true black instead of a cluster of slightly different
dark greys. `0` disables it. It is per channel, so `16` catches everything up to
`(16,16,16)` — easier to reason about than a Euclidean radius for this case. The
regular merge tolerance still uses Euclidean RGB distance.

Not supported in Indexed color mode (convert with `Sprite → Color Mode → RGB`
first).

### 4. Perfect Pixel (Grid Restore)

`Edit → FX → Perfect Pixel` (`编辑 → FX → 完美像素`).

For artwork that came out of an upscaler or an image generator: it detects the
underlying pixel grid and resamples exactly one colour per cell, turning soft or
noisy "fake pixel art" edges back into crisp pixel blocks.

| Option | Meaning |
|---|---|
| Sampling | **Center sample** (default), **Majority cluster** (two-means per cell), or **Median** |
| Grid size | **Manual** (default — type the column/row count), or **Auto detect** |

**Manual grid size is honoured exactly:** the output sprite has exactly the
columns/rows you typed (each cell keeps at least 1 px). Earlier builds derived
the line count from a walking step, so a sub-2-px cell degenerated into one
line per pixel and the result came out as the image size instead.
| Merge similar colors | Tolerance for merging near-duplicate colours *after* sampling; `0` disables it |
| Output | **New sprite** at the true pixel size, or **new layer** that keeps the canvas size |

Algorithm reference: [Perfect Pixel](https://github.com/theamusing/perfectPixel)
by theAmusing (MIT) — see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) for the
full attribution and license text. Grid size is estimated from gradient profiles,
each grid line is then snapped to the strongest nearby edge, and one sample is
taken per cell. This is an
independent Lua implementation for Aseprite, with three deliberate differences:

- Only the gradient estimator is ported; the upstream FFT estimator is not.
- The peak threshold uses a high percentile of the profile instead of its maximum,
  so a transparent margin (whose hard "empty → artwork" edge can dwarf every real
  grid line) does not hide the grid. Upstream would fail on such sprites.
- Sampling is alpha-aware and skips fully transparent pixels, so sprites with
  transparent backgrounds restore cleanly instead of picking up muddy edges.
  A cell with no opaque pixel is written out as fully transparent.

Each cell is sampled independently, so cells sharing one true colour still differ
by a few units — that is why the merge step exists (upstream expects a separate
quantisation pass; here `Flatten Colors` can do it too).

### 5. Redraw Contour

`Edit → FX → Redraw Contour` (`编辑 → FX → 重绘轮廓`).

Detects **thin dark contour lines** — pure black, grey-black, blue-black, anything
whose luminance is under the threshold — and redraws them all as one colour at
exactly one width. Thick dark shapes are recognised as fill and left untouched.

| Option | Meaning |
|---|---|
| Dark threshold | Luminance at or below this counts as dark (0–255). `60` covers grey-blacks and blue-blacks |
| Max contour width | Dark regions whose stroke width is at most this (1–32, default 5) are contours and get redrawn. Anything thicker is treated as a filled dark shape and skipped completely |
| Contour width | Target thickness in px (1–8, default 2) |
| Contour colour | One flat colour for every redrawn contour |

How it works: the dark mask's connected regions are measured with a distance
transform (stroke width = `2 × deepest interior distance − 1`), so a 1-px line
reads as 1, a 4-px line as 4. Regions within `max contour width` are thinned to a
1-px centreline, grown back to the target width and painted. Pixels of the old
line that fall outside the new one are filled with the neighbouring artwork
colour, or dropped to transparency, whichever is nearer.

That width test is what keeps large dark blocks safe: a black silhouette, dark
clothing or a heavy shadow is far thicker than the contour limit, so it is not
touched at all — only genuinely line-like dark strokes are rewritten.

Notes:

- A contour that touches a thick dark shape becomes one connected region and is
  therefore judged by the thicker part, so it is skipped. Raise *Max contour
  width* if the shape and its outline are fused and you want them redrawn.
- Detection is by colour: small dark details under the threshold (pupils, dots)
  are treated as contours as well.

### 6. Denoise

`Edit → FX → Denoise` (`编辑 → FX → 去噪点`).

Removes speckle and import anti-aliasing while touching everything else as
little as possible. **Hard guarantees:**

- **Never fills transparent pixels** — empty areas stay empty;
- **Never increases opacity** — a pixel can only lose alpha or keep it (soft
  shadows survive);
- **Fully undoable** — the whole operation is one undo step (`Ctrl+Z`);
- **Detail-safe** — pixels touching three or more different colours are never
  touched (no more snapped "strange lines" through detailed areas).

| Option | Meaning |
|---|---|
| Max noise size | Largest noise group considered, in px (1–16, default 4). 1 ≈ single pixels, 2 ≈ pairs, 3–4 ≈ small anti-aliasing blocks |
| Colour similarity threshold | RGB distance that still counts as "the same colour" (default 24) |

How it works: pixels are grouped into **colour-connected components** (adjacent
pixels within the tolerance belong together), and each component is judged as a
whole — not pixel by pixel:

- the colours surrounding the component are collected and clustered; components
  touching **3+ distinct colours** are detail and skipped — except a **tiny**
  one (≤ max_width² pixels): a single anti-aliasing step on a gradient
  staircase sits between 3–4 shades, so for those the **most-distant pair** of
  surrounding colours (e.g. black and cream) is used as the two sides of the
  transition;
- the component must be **thin**: at most `max_width + 1` px thick. Length is
  not limited — a long gradient ramp along an edge is exactly what this
  removes — and the pass repeats (bounded) until the image is stable so the
  whole ramp collapses onto its two end colours;
- with **one** surrounding colour → the whole component is recoloured to it
  (isolated pixels, pairs, and small blobs inside flat areas);
- with **two** surrounding colours → the component's colour must be a **blend**
  of them (the signature of anti-aliasing residue) and the whole component is
  resolved to the nearer side, hard-edging the boundary. A deliberate mid-tone
  line longer than the size limit is protected by the pixel-count cap; a short
  one will be resolved to one side;
- an **edge-orphan pass** erases anti-aliasing fringe pixels on the silhouette:
  an opaque pixel that touches transparency and has **no same-coloured opaque
  neighbour** matches nothing around it, so it is residue (the 1-px halo left
  by flattening art on a white background). Solid outline pixels, same-coloured
  1-px details and same-coloured rim-light chains are safe because they match a
  neighbour. Iterated (bounded) so a 2-px halo is cleaned too;
- a separate **semi-transparent pass** runs first: semi pixels are erased when
  their neighbourhood is at least as transparent as not, recoloured with their
  own alpha kept when the neighbourhood is unanimous, and left alone otherwise
  (soft shadows keep their alpha).

### 7. Despeckle

`Edit → FX → Despeckle` (`编辑 → FX → 降噪`).

A deliberately simple, fully predictable denoise: one rule, one pass.

**Rule:** a pixel is "single" when **all eight** of its neighbours (orthogonal
and diagonal) are different from it. Such a pixel takes the neighbouring colour
that occurs **most often**; when several colours share the highest count, the
**darkest** one wins (ties in darkness go to the more opaque one, then to the
smaller RGB sum, so the result is always deterministic).

- a pixel with even one same-coloured neighbour is left alone;
- pixels on the canvas border are skipped (incomplete neighbourhood);
- the chosen colour is taken from the neighbours as-is — no averaging, no new
  colours;
- opacity never increases, transparent areas are never filled;
- a selection clips the result, and the whole run is one undo step.

| Option | Meaning |
|---|---|
| Colour similarity threshold | RGBA distance that still counts as "the same colour" (default 24; `0` = strictly identical) |
| Scope | Current frame / all frames of the layer |

### 8. Pixelate

`Edit → FX → Pixelate` (`编辑 → FX → 像素化`).

Downscales a large illustration into pixel art, reverse-engineered from six
reference pairs (1152×808 → 345×240). Everything is derived from the source
image — no target palette is needed.

| Option | Meaning |
|---|---|
| Output width / height | Target size (default ≈ source ÷ 3.34) |
| Contour luminance threshold | A cell containing a source pixel darker than this *and* bordering a different colour becomes black (default 50) |
| Detail merge radius | Merges palette entries found by cell vote (default 46) |
| Block merge radius / colour count | Merges the most frequent source colours (default 24 / 14) |

Pipeline, one pass each:

1. **Cell grid** — `sx = srcW/outW`, `sy = srcH/outH`, far edge uses `ceil`.
2. **Near-white band** — `min(r,g,b) ≥ 252` → pure white; `≥ 240` → the second
   white the reference art uses. This collapses the dozens of near-white
   anti-aliasing shades onto two.
3. **Palette mining from the source**, two legs:
   - `VOTE[c]` — for each cell the most frequent exact colour gets one vote.
     Real regions win hundreds of votes even on a handful of source pixels;
     anti-aliasing dust wins none.
   - `HIST[c]` — plain exact pixel count.
   Greedy selection over the whole colour set (ties by ascending colour key), so
   a leg always fills its quota, then the two legs are unioned.
4. **Per cell** — the *mode* of the palette labels inside the cell.
5. **Black contour** — the black index is resolved explicitly, never assumed to
   be the last palette entry.

**Accuracy against the reference pairs** (exact RGB over all 82 800 pixels):

| pair | exact | ≤8/channel |
|---|---|---|
| a | 88.09 % | 91.29 % |
| b | 88.24 % | 89.11 % |
| c | 82.60 % | 87.12 % |

**This does not reach the 90 % target.** Two limits were measured, not assumed:

- **c cannot reach 90 % by this approach at all.** Even giving the pipeline
  *c's own target palette* (which a plugin cannot know) caps out at 84.61 %; the
  reference art for c contains drawn dark shades and a second white that do not
  exist in its source image, plus outline shapes produced by hand. The
  achievable ceiling with a source-derived palette is ~89 %.
- **a and b peak at 88.1 / 88.2 %** with the palette mined from the source. The
  remaining gap is the reference's hand-authored palette: its colours have a
  median source support of 4–11 pixels, so they cannot be distinguished from
  anti-aliasing dust by frequency alone.

Visually the result is close (shapes, contour and tonal steps all match); the
numbers above are the honest measure.

## License

CC0 — Public Domain.
