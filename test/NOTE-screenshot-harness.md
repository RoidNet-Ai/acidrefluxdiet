# Store screenshot harness

`test/store_screenshots_test.dart` draws twelve frames (six screens, English and Arabic) at 1290x2796 for the store listing.

The fonts are bundled in `test/fonts/`, so it runs on any machine with the pinned Flutter SDK. It used to read DejaVu from `/usr/share/fonts/truetype/dejavu/`, which meant it only ran on the machine that wrote it.

Two things are still open, and both are deliberate rather than forgotten:

- **It is skipped unless `STORE_SHOTS` is set**, so CI never runs it and nothing catches it rotting.
- **It writes PNGs instead of comparing goldens**, so a frame that turns into empty boxes still exits green.

DejaVu stands in for Roboto, which the test engine does not ship. Its metrics differ from the device font, so these frames are close to what a phone draws but not pixel-identical.

The fix for both is one change: capture each frame with `matchesGoldenFile` instead of writing a file, record the baselines once with the pinned SDK, and open every frame before committing it.
