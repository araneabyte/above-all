# Batch 4 — Stabilization checkpoint

Date: 2026-12-02. Candidate app 0.8.2, Android code 13, clean combat ruleset flight-0.8.2. Parent 13ddcba. Source fixes committed; release not approved.

## Source fixes

- Validate nested migrated crew state and pending defeat snapshot before accepting primary/backup. Malformed primary can recover prior valid backup; corrupt journals preserved. Add test for nested stage corruption.
- Do not charge for an upgrade above effective firepower cap, including XP contribution. Preserve old wallet/ownership and distinguish prior collection-scale bests from older kill-score bests. Recover known collection-score checkpoints without submitting obsolete replays to the current worker.
- Freeze companion instance IDs at flight start. Prevent another flight/crew menu while final settlement or crash recovery has failed. Validate unique continuation receipt sequence; wait for both reward and close before resuming mock continuation. Isolate continued records. No real ads enabled.
- Isolate foundation fixture from owner's actual profile. Worker checks both stdout and stderr for script errors. Preserve clean deterministic combat behavior and ruleset.
- Align application/export version and policy compatibility code; exclude mock provider from APK. Update stale staging documentation.

## Consolidated gate

From the repository: `git pull --ff-only origin main`, then `python3 tools/validate_release.py --android`. The runner records exact SHA, Godot version, source contract (preload paths, app code, version, ruleset), import, all twelve smoke suites with timeouts, extended seeded flight/Assist/eight-raid simulations, and one APK export only after success. Logs and manifest in build/validation/. `--static-only` is structural checks only; `bash tools/test_all.sh` runs smoke-only. No installation or live deployment by the runner. Do not infer device validation from export.

## Required physical acceptance (not executed)

| Gate | Expected evidence |
| --- | --- |
| Fresh offline Android | Install without sign-in; airplane mode; normal flight, collect rewards, hatch, evolve, quest and restart |
| Existing save upgrade | Preserve coins, inventory, instances, owned characters and legacy scores; no uninstall or data clear |
| Controls and rendering | Portrait/safe areas, drag, release, focus pause/resume, compact HUD, sprite fallback |
| Combat | All eight boss trials, Fracture aggregate damage and all descendants, late waves, boost/meteor overlaps and fairness |
| Stability | No parser/runtime errors, leaks, crashes, runaway entity growth, duplicate settlement; lower-end frame pacing |
| Crash/recovery | Interrupted writes, pending defeat checkpoint, replay privacy and backup fallback |
| Online staging | Disposable SQL and Edge/worker verification, energy ledger concurrency, old ruleset drain, Keystore and receipt isolation |

On one authorized test device after successful export: adb devices -l; adb install -r build/above-all-debug.apk. If signing mismatch, do not uninstall the existing app or clear data; use matching signing or a separate test device.

## Limits

Godot/ADB/PostgreSQL executables not available in assistant container, network download unavailable, AppDateManager has no Above All project. No current runtime/SQL/device result or APK. The earlier 11/11 pass predates Batches 1–3. Historical timing/drop probabilities and balance are still provisional; actual gameplay feedback is necessary before changing tuning. Native ads SDK, signed production keys, final ad policies, server publishing/receipt verification and production migration remain separate launch blockers. All live ads stay disabled. Do not treat this checkpoint as release-ready.

## Owner validation — 2026-12-02, 12:19 PHT

Tested commit `902747084a461138e0aab0daf7548882cf6f10d2` on macOS with Godot 4.7.2.stable.official.ed1daf0bf. Static contract and import PASS; all 12/12 smoke suites PASS (including AIME). Extended flight, Assist and raid simulations PASS. Ranked sample: score 602, coins 602, energy 5, wave 34, bosses 5, ticks 7918, defeated true, verified true. Flight comparison: three seeds, 10,800 ticks per policy, baseline score 650, candidate 757 (+16.46%), six candidate bosses, peak 52, verified true. Assist seeds 42/77 each 3600 ticks, scores 231/242, consistent true. Eight raid samples replay-consistent; seven victories (410 damage each), Iron Orbit impact defeat (368 damage). This is not proof of full balance or visual parity.

Android export FAILED: matching 4.7.2.stable android_debug.apk and android_release.apk templates missing from Godot export_templates directory; ADB connection refusal also reported. No new APK produced. Install matching templates via Editor > Manage Export Templates. Since the exact code already passed the full runtime gate, retry only `bash tools/build_android.sh` on the same code (documentation-only descendants are equivalent); verify output before installation. Physical Android QA, staging backend and real ads remain unverified/disabled. Owner manifest: build/validation/902747084a46-20261202T041954Z/manifest.json. No source changes needed for this checkpoint.

## Android debug export success — 2026-12-02
Owner terminal log confirms successful stash of local project settings, fast-forward to d4932f8, Godot 4.7.2 Android export, debug signing and export verification completion. APK path: build/above-all-debug.apk. Reported SHA-256: 9ee570e5c69b20c0a0483cae7fc6db3318774a70d8ddefc72b539558f6b0dfde. Missing project icon emitted an error message but did not block export; final icon/artwork pending. Runtime gate previously passed 12/12 at 9027470; subsequent code change enabled ETC2/ASTC import only. No independent APK inspection, installation, physical QA or production deployment confirmed. Preserve the local Git stash until its contents are reviewed. Next: device installation and offline gameplay/save acceptance.

## Android startup recovery — 2026-12-02, 13:58 PHT
Owner built 5fe8d34 with Godot 4.7.2; export and debug signing completed. APK SHA-256: 969c768f2ee4fd6c607e0fbb3dc363186f17dfaadd6318d0731e58d5beb48663. First installation was blocked by ADB offline; reconnect succeeded, install -r returned Success, direct cold launch returned Status: ok (1081 ms). Subsequent owner screenshot at 13:58 shows Above All home screen behind Android's first-use fullscreen notice and pid 4635, surviving the prior ~7-second crash window. Startup recovery and initial menu render pass on emulator; sustained music/scene transitions, actual gameplay, offline saves and physical hardware still require acceptance. The 12/12 headless suites were run on 9027470, before the Android config and audio guard changes; do not describe them as a fresh run on 5fe8d34. No release approval. Added non-destructive local launch gate `bash tools/check_android_startup.sh emulator-5554` for 30-second foreground/PID validation and scoped evidence. It does not build, install, clear saves or touch TSKR.

## Android sustained startup — 2026-12-02
Owner executed f1ffefb checker on emulator-5554 using the existing 5fe8d34 APK. Cold launch Status ok (1824 ms); initial and final PID both 4923 after 30 seconds. mFocusedApp is Above All, mCurrentFocus is Android ImmersiveModeConfirmation (consistent with owner's earlier screenshot). Process stability passes; original strict focus gate returned FAIL because the Android fullscreen notice owned the window. This is a checker false negative for process survival, not an observed crash. Updated checker with bounded ADB readiness retry and separate process and focus checks; allow only that named system overlay with matching focused app, label unobstructed gameplay pending. No game code or APK changes. Corrected checker not yet executed on owner device. Evidence folder build/android-startup.J0RBr8. Manual gameplay/audio transitions, offline save and physical QA remain pending.

## v0.8.3 consolidated owner validation — 2026-12-02
Exact tested SHA 7301a3f5155197f22a7c7b5f628ace3a19cd60c6, Godot 4.7.2.stable.official.ed1daf0bf, version 0.8.3/code 14/ruleset flight-0.8.3. Static contract and import PASS, all 12 smoke suites PASS, extended flight/Assist/raid simulations PASS, Android debug export/signing PASS. Ranked sample score 139, wave 12, bosses 1, ticks 3365, verification true (previous 0.8.2 sample score 602, wave 34, bosses 5, ticks 7918); difficulty is materially higher in this sample, human balance not established. Extended three-seed comparison baseline score 470/10565 ticks, candidate 613/10800 ticks, six bosses, peak 48, verified true. Assist seeds 42/77 scores 201/209, damage 715 each, consistent true. All eight raid replays consistent; seven victories, Iron Orbit impact defeat (368/410 damage). APK build/above-all-debug.apk SHA-256 9160506ccaf2f57a74f22fc8d4d1428ba69368dd2b7582024a837c7943ba8cef. Owner manifest build/validation/7301a3f51551-20261202T064042Z/manifest.json. Missing app icon and ADB refusal during export were non-blocking. Post-build adb install FAILED: emulator-5554 not found; new APK not installed/launched yet. Reconnect or start intended test emulator and install existing APK without rebuilding. Human rush, boss victory, audio and FPS acceptance, physical-device QA and staging backend remain pending. No production deployment or release approval.
