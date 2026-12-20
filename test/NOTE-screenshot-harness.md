# Store screenshot harness

`test/store_screenshots_test.dart` draws twelve frames: six screens, English and Arabic, at 1290x2796, for the store listing.

It runs as an ordinary test. Every frame is written twice - the 1290x2796 PNG into `build/store_shots/<lang>/<n>.png` for the store, and a golden in `test/goldens/<lang>/<n>.png` that `flutter test` compares on every run, so a frame that rots into empty boxes fails instead of passing.

The fonts are bundled in `test/fonts/`, so it runs on any machine with the pinned Flutter SDK. It used to read DejaVu from `/usr/share/fonts/truetype/dejavu/` and the icon font from the SDK cache, which meant it only ran on the machine that wrote it.

Two things worth knowing before changing a frame:

- **The log dates are fixed**, not `DateTime.now()`. They are drawn into the frames, so a moving clock would fail the goldens every midnight.
- **DejaVu stands in for Roboto**, which the test engine does not ship. Its metrics differ from the device font, so these frames are close to what a phone draws but not pixel-identical.

The goldens are captured at logical size (430x932), so they guard layout rather than store resolution. The written PNG is the store-resolution artifact.

To re-record deliberately: `flutter test --update-goldens`, then open every frame in `test/goldens/` and look at it before committing.
