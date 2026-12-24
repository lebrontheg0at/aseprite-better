**Fix:** the Alt toggle/hide-bottom-layer command previously set `Layer.isVisible` on the real sprite. Since visibility is written into the file, hiding and then saving/exporting produced a sprite missing the bottom layer.

**Now pure-preview:** the first press duplicates the sprite, hides the bottom layer *only on the copy*, and activates it. Exports of the preview show the hidden state. A second press closes the preview and returns to the source. The source sprite's pixels, layers and saved file are untouched throughout.

Implementation note: `flatten()` is deliberately not used — Aseprite merges hidden layers into the flatten result, which would bake the bottom layer back in (verified: red pixels went 256 → 192 instead of 0). Leaving the copy layered makes its export honour `isVisible`.

Verified headlessly: source red stays 256 px and visible across open/close; preview export has 0 red px and the blue layer intact; second press closes the preview and reactivates the source.

**Install:** double-click the attached .aseprite-extension, or copy the files into %APPDATA%\Aseprite\extensions\aseprite-better\ and restart Aseprite.
