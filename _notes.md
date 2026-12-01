New command: **Pixelate** (编辑 → FX → 像素化) — downscales a large illustration into pixel art, reverse-engineered from six reference pairs (1152×808 → 345×240).

**The pipeline** (everything derived from the source image, no target palette needed):

1. **Cell grid** — sx = srcW/outW, sy = srcH/outH, far edge uses ceil
2. **Near-white band** — min(r,g,b) ≥ 252 → pure white; ≥ 240 → the second white the reference art uses
3. **Palette mining from the source, two legs** — VOTE (per-cell dominant colour, so real regions win hundreds of votes while anti-aliasing dust wins none) and HIST (exact pixel count); greedy selection over the whole colour set, then unioned
4. **Per cell** — the mode of the palette labels inside the cell
5. **Black contour** — where a cell contains a dark source pixel and borders a different colour; the black index is resolved explicitly, never assumed to be the last entry

Options: output size (default ≈ source ÷ 3.34), contour luminance threshold, detail merge radius, block merge radius and count.

**Measured accuracy** (exact RGB over all 82 800 pixels):

| pair | exact | ≤8/channel |
|---|---|---|
| a | 88.09 % | 91.29 % |
| b | 88.24 % | 89.11 % |
| c | 82.60 % | 87.12 % |

**Honest note — the 90 % target was not reached.** Two limits were measured rather than assumed:

- **c cannot reach 90 % with this approach.** Even supplying c's own target palette (impossible in a plugin) caps at 84.61 %: c's reference contains drawn dark shades and a second white that do not occur in its source, plus hand-drawn outline shapes.
- **a and b peak at 88.1 / 88.2 %.** The reference palettes are hand-authored; their colours have a median source support of only 4–11 pixels, so they are statistically indistinguishable from anti-aliasing.

Visually the results are close (shapes, contour, tonal steps all match). Bumping the detail merge radius trades colour fidelity for smoother blocks; the defaults are the measured optimum.

**Install:** double-click the attached .aseprite-extension, or copy the files into %APPDATA%\Aseprite\extensions\aseprite-better\ and restart Aseprite.
