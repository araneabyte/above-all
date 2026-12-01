# v0.7.0 presentation and asset workflow

Original dark-sky fantasy visual direction (provisional): navy panels, pale blue type, gold primary action, character preview, scrollable flight crew, separate settings, illustrated collection rows, results report, combat HUD, four-phase prototype sprite animation and bounded effect rings. The procedural vectors are not final hand-painted anime assets. No third-party or EverWing asset used.

## Asset handoff
- Author original transparent square 128–1024px RGBA PNGs with matching pivots, scale and silhouette; recommended 512px source, 4 frames per sprite. IDs match Catalog character IDs; shared fallback IDs pet, enemy, boss. Place 00.png–03.png in an approved source folder.
- Run `python3 tools/import_sprites.py fairy /path/to/frames`; use --replace only to replace that ID deliberately. Tool checks PNG signature/header/dimensions, not full pixel quality; review actual images, alpha, alignment and provenance. Godot loads optional frames by ID and falls back to procedural original vectors. Distinct per-family pets, per-boss art, full animation states and finished soundtrack still needed.
- No final illustrations generated in this milestone. Art direction and numbers are provisional pending owner visual approval.

## Validation
Run bash tools/test_all.sh once; nine suites, including presentation scene state, cache, effects and three-seed experimental bot comparison. Experimental bot does not change player combat or the existing ruleset; compare actual results before changing balance. Counts and timing are synthetic smoke indicators, not mobile FPS benchmarks.
Open GUI: /Applications/Godot.app/Contents/MacOS/Godot --path game. Check home scroll, collection, settings, Online, drag, pause, effects, defeat and retry manually. Check layout on 360×640 and device aspect ratios. Debug APK command: bash tools/build_android.sh (matching templates, SDK/JDK and debug keystore required). Output build/above-all-debug.apk; checksum printed if shasum installed. No APK built or signed, no hosted backend changed. Secure sessions, ad provider and final art remain open.
