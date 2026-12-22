# Device permissions — implementation plan (v2)

Date: 22 Dec 2026 · App: BagSense `mobile_app_v1` · Status: **draft for review, no code changed yet**
Target release: app 1.3.0+9

> v2 change: adds the reference flow from the Drexel / Qualtrics survey screenshot
> (explain → real Android dialog → verify the result → only then allow Next).
> Sections 1.1, 3, 4.2, 4.3, 4.6, 6, 7, 8 and 9 were updated for this.
> Replaces `2026-12-22_permissions_plan_v1.md`.

## 1. Goal

Make the permissions in the app real instead of simulated:

1. **Nearby devices** (Bluetooth scan + connect) — needed before BLE scanning.
2. **Location** (while using the app) — needed for the GPS "last seen" checkpoint.
3. **Camera** — needed for the AI Review camera (M2 auto-fill).

On a real Android phone the OS must ask (or refuse) — the app must follow whatever the user answers, and stay usable if they say no.

## 1.1 Reference flow we are following (Drexel / Qualtrics survey)

The screenshot the user shared shows how a real site handles the Android permission:

1. A pre-prompt explainer page ("Allow location access") before anything is asked.
2. The real prompts: Chrome's "Allow location?" → the **Android system dialog** —
   two map thumbnails **Precise / Approximate** and the three buttons
   **While using the app / Only this time / Don't allow**.
3. A **verification step** ("Step 2 of 5 — You should have been prompted (and accepted)
   to allow location access. Even if you didn't see the prompts, location may have
   still worked. Tap Next to see your location results.").
4. Annotation: **"Students must choose from the Allow options"** — the flow guides the
   user to pick Allow and does not treat a silent "no" as success.
5. The browser layer is web-only; on a native Android app the equivalent is:
   in-app explainer → Android dialog → in-app verification.

What we take from it (R1–R5):

| # | Rule from the reference | How BagSense does it |
|---|---|---|
| R1 | Explain first, in-app, before the OS dialog | Screen **0a** ("Izin akses") stays the explainer — "why needed" cards before any prompt |
| R2 | The OS dialog is the real Android one (Precise/Approximate · While using / Only this time / Don't allow) | We do **not** draw our own dialog on Android; we trigger `permission_handler` and Android shows exactly that dialog. Screen **0c** already draws the same layout for the FigCraft demo |
| R3 | Never assume the answer — re-query the status after the dialog ("even if you didn't see the prompts…") | After every request **and** on app resume, call `status()` again and drive the UI from the real value |
| R4 | Next is locked until an Allow option is chosen | Continue/Next disabled while any required permission is missing; show "must choose Allow" instructions, retry button, or Open settings |
| R5 | Precise vs Approximate matters | Approximate = *limited* grant (location still works, less accurate); show pill AKTIF · ANGGARAN + tip to choose Precise for a better checkpoint |

## 2. What exists today

| Thing | Current state | File |
|---|---|---|
| Manifest | `BLUETOOTH_SCAN` (neverForLocation), `BLUETOOTH_CONNECT`, `ACCESS_FINE_LOCATION`, old `BLUETOOTH`/`BLUETOOTH_ADMIN` ≤ API 30, `INTERNET`. **No `CAMERA`, no `ACCESS_COARSE_LOCATION`.** | `android/app/src/main/AndroidManifest.xml` |
| Packages | `flutter_blue_plus 2.3.15`, `image_picker 1.2.4`, `http 1.7.0`. **No `permission_handler`, no `geolocator`.** | `pubspec.yaml` |
| Permission state | 2 demo booleans in `AppState`: `_gpsGranted`, `_btOff`. Nothing asks Android. | `lib/state/app_state.dart` (lines 81–100, 354–360) |
| Screen 0a | 2 cards (BT, GPS) + "ALLOW ALL" / "NOT NOW"; BT card toggles the demo flag; `gpsGranted` is not even set | `lib/screens/permissions_screen.dart` |
| Screen 0c | Replica of the Android location dialog (Precise/Approx, While using / Only this time / Deny). Its note already says "Dialog ini dipaparkan oleh Android. App tunjuk skrin 0a dahulu…" — the explainer-then-dialog idea is already there, just not wired to Android | `lib/screens/system_permission_screen.dart`, `l10n.dart` `sys.*` |
| Screen 0d | Shown only because demo `_btOff` is true | `lib/screens/connect_tab.dart` `_scan()` |
| Camera | `ImagePicker().pickImage(source: camera)` runs with no permission check | `lib/screens/ai_review_screen.dart` line 88 |
| Last seen checkpoint | Always demo coords `3.25264, 101.73728` ("KICT") | `lib/state/app_state.dart` `_onRound()` lines 649–665 |
| BLE switch | `MockBleService` default; real BLE with `--dart-define=BLE_MOCK=false` | `lib/services/ble_service_factory.dart` |

## 3. Which Android permission backs each feature

| App card | Android permission | When asked | Result states | If denied |
|---|---|---|---|---|
| Nearby devices (BT) | Android 12+: `BLUETOOTH_SCAN` + `BLUETOOTH_CONNECT`. Android ≤11: `ACCESS_FINE_LOCATION` | 0a "ALLOW ALL", re-check before every scan | granted / denied / permanentlyDenied | 0a stays, pill PERLU; after 2nd deny → "Open settings". SCAN re-asks in context |
| Location (GPS) | `ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION` (add COARSE) | 0a, re-checked at 0c and when saving a checkpoint | granted (precise) / **limited (approximate)** / denied / permanentlyDenied | Pill PERLU; checkpoint keeps the last known coords, note "no GPS". App keeps working. Approximate = continue with a tip |
| Camera | `CAMERA` (new) | 0a camera card, plus guard right before the 5e camera button | granted / denied / permanentlyDenied | Inline note in 5e "Camera permission needed" + Open settings; gallery still works |

## 4. Design

### 4.1 Permission layer (new)

`lib/services/permission_service.dart`

- `enum AppPerm { nearbyDevices, location, camera }`
- `enum PermStatus { notAsked, granted, limited, denied, permanentlyDenied }`
- `abstract class PermissionService`: `status(AppPerm)`, `request(AppPerm)`, `refresh()`, `openSettings()`, `bluetoothAdapterOn()`, `turnOnBluetooth()`.
- `RealPermissionService` — `permission_handler` (`Permission.bluetoothScan`, `Permission.bluetoothConnect`, `Permission.locationWhenInUse`, `Permission.camera`) + `FlutterBluePlus.adapterState` / `FlutterBluePlus.turnOn()`. On Android 12+ an Approximate-only location grant is mapped to `limited` (checked on device in step 3 of section 6).
- `SimulatedPermissionService` — keeps today's demo behaviour so Windows/web, widget tests and the FigCraft walkthrough still work.

**Which one runs:** Android → real. Windows / web / `flutter test` → simulated. Optional override `--dart-define=PERMS_MOCK=true|false`. `BLE_MOCK` stays independent.

### 4.2 State

`AppState` remains the single source the screens read:

- add `cameraGranted`, `nearbyGranted`, `locationStatus` (notAsked / granted / limited / denied / permanentlyDenied), `btAdapterOn` (replaces the meaning of `_btOff`);
- constructor takes optional `PermissionService` (same pattern as `service: BleService`);
- `refreshPermissions()` called on app resume (`WidgetsBindingObserver`) — rule R3, so a change made in Android Settings (or "Only this time" expiring after the app is killed) shows up immediately;
- `requestMissing()` → asks each missing permission in order, re-queries after each, returns the final statuses (never assumes).

### 4.3 Screen by screen (onboarding in real mode)

```
0 Splash
  → 0a Izin akses   (explainer + live status + triggers the real Android dialogs)        [R1, R2]
  → 0b Selamat datang (unchanged)
  → 0c Izin sistem   (verification / result step: re-queried, Next locked until Allow)   [R3, R4]
  → Home shell
```

| Screen | Change |
|---|---|
| 0 Splash | no visual change; `refreshPermissions()` after first frame. |
| 0a Izin akses | 3 cards: Nearby devices, Location, **Camera (new card)**. Pills = live status: AKTIF / AKTIF · ANGGARAN / PERLU. Primary button: "ALLOW ALL" → triggers the real dialog for each missing permission one by one (Nearby → Location → Camera), re-queries after each. Denied once → "ALLOW AGAIN"; permanently denied → "OPEN SETTINGS". New note under the cards (mirrors "Students must choose from the Allow options"): *"Pada dialog Android, pilih 'While using the app' atau 'Only this time' kemudian Allow."* / *"On the Android dialog pick 'While using the app' or 'Only this time' then Allow."* No "NOT NOW" in real mode (see D5). |
| 0b Selamat datang | none. |
| 0c Izin sistem | **Becomes the verification step (R3/R4)** while keeping the FigCraft card look. Top = the dialog picture card (same as today: Precise/Anggaran · While using …) so the user recognises what Android asked; below it = **result rows** from the real status just re-queried — Nearby devices · Location · Camera, each ✓ AKTIF / ✓ AKTIF · ANGGARAN / ✗ PERLU. All OK → primary "TERUSKAN" enabled → onboarding done. Anything missing → alert card ("Anda perlu pilih Allow…" BM / "You need to choose Allow…" EN) + "CUBA LAGI" (re-request) or "BUKA TETAPAN" (if permanently denied); "TERUSKAN" disabled. Approximate only → tip "Pilih Tepat untuk checkpoint lokasi yang lebih jitu", still allowed to continue. In **simulated mode** 0c stays exactly as today (Precise/Approx chips + 3 demo buttons). |
| 0d Bluetooth mati | opened from real `adapterState == off` instead of the demo flag; "turn on" calls `FlutterBluePlus.turnOn()` on Android (fallback: app settings), then "TRY AGAIN" re-checks. |
| Connect / Searching | before scanning: `ensure nearby granted && adapter on`; denied → in-context prompt (0a-style card / small sheet "Allow Nearby devices"); blocked → Open settings; adapter off → 0d. One helper called from `connect_tab._scan()` and `searching_screen._start()`. |
| Missing / Checklist checkpoint | present→missing: if location granted (or limited) → real position via `geolocator` (lat/lng, accuracy, timestamp; 5 s time limit, last-known fallback). Simulated mode keeps the demo KICT checkpoint. Denied → checkpoint keeps last known + l10n note "no GPS". |
| 5e AI Review | camera button: `ensure camera` → granted: open picker; denied: inline note + Open settings. Gallery unaffected (Android 13+ photo picker needs no permission). |
| Settings → Kebenaran & data | pushes 0a; pills show live status. No layout change. |
| 6a Sync Wi-Fi | out of scope (still simulated). |

### 4.4 Manifest / config changes

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
```

iOS `Info.plist` keys (only if an iOS build is needed later): `NSBluetoothAlwaysUsageDescription`, `NSLocationWhenInUseUsageDescription`, `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`.

### 4.5 Dependencies

| Package | Version (pub.dev today) | Why | Note |
|---|---|---|---|
| `permission_handler` | ^13.1.1 | request + status + open settings | `permission_handler_android 14.2.1`; no gradle change needed on current Flutter |
| `geolocator` | ^14.2.0 | real coordinates for the checkpoint (D3) | `geolocator_android 5.3.1`; uses the same location permissions |

### 4.6 l10n strings (BM | EN), ~18 keys

`perm.camera`, `perm.camera.sub`, `perm.approxActive` ("AKTIF · ANGGARAN"), `perm.mustAllow`, `perm.allowAgain`, `perm.openSettings`, `perm.continue` ("TERUSKAN" / "CONTINUE"), `perm.blocked`, `sys.verifyTitle`, `sys.verifySub`, `sys.alertTitle`, `sys.alertBody`, `sys.approxTip`, `sys.retry`, `sys.checking`, `ai.cameraDenied`, `lastSeen.noGps`, `bt.turnOn`.

## 5. Files touched

New:
- `lib/services/permission_service.dart` (+ factory inside the same file or `permission_service_factory.dart`)
- `lib/services/location_service.dart` (geolocator wrapper + fake)
- `test/permissions_test.dart`

Modified:
- `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`
- `lib/state/app_state.dart`, `lib/main.dart`
- `lib/screens/permissions_screen.dart`, `system_permission_screen.dart`, `bluetooth_off_screen.dart`, `connect_tab.dart`, `searching_screen.dart`, `ai_review_screen.dart`
- `lib/l10n.dart`
- `test/widget_test.dart` (fakes injected; the 17 existing tests must stay green)

## 6. Testing

Automated (`flutter test`, `flutter analyze`):
- `PermStatus` mapping → 0a pills: granted → AKTIF, limited → AKTIF · ANGGARAN, denied/notAsked → PERLU.
- 0a "ALLOW ALL" asks in order (nearby → location → camera), re-queries after each, reports failure if the fake returns denied.
- Gating: 0c CONTINUE disabled while any permission missing; enabled when all granted; limited counts as OK with tip.
- Permanently denied → button shows OPEN SETTINGS (fake records the call).
- Resume refresh: fake changes status while "paused" → UI updates on resume.
- Scan guard: nearby denied → scan not started; adapter off → 0d.
- 5e camera denied → note shown, `ImagePicker` not called (picker hook injected).
- Existing 17 tests + new tests pass; analyze clean.

Manual on a real Android phone (Android 12+, plus Android 10/11 if available):
1. Fresh install → 0a ALLOW ALL → real Android dialogs in order (Nearby → Location → Camera). The location dialog shows Precise/Approximate + While using / Only this time / Don't allow (same as the reference screenshot). All allow → 0a pills AKTIF → 0c all ✓ → TERUSKAN.
2. Location → "Don't allow" → 0a shows PERLU → 0c shows alert, TERUSKAN stays disabled; "CUBA LAGI" re-asks.
3. Location → choose "Approximate" → pill AKTIF · ANGGARAN + tip; checkpoint accuracy coarser but flow continues.
4. Deny twice → button becomes OPEN SETTINGS → grant in Settings → return to the app → resume refresh flips pills/0c without restarting.
5. "Only this time": grant, kill app, reopen → status re-queried (no stale AKTIF).
6. Camera from 5e: allow / deny / deny twice; gallery still works.
7. Bluetooth off in OS → SCAN → 0d → turn on → scan proceeds.
8. Checkpoint: tag present→missing → real lat/lng shown on 2f/2g vs phone map; deny location → no crash, note shown.
9. Simulated build (`--dart-define=PERMS_MOCK=true`) behaves exactly like today's demo (0c replica, demo toggles).

## 7. Risks and how we handle them

| Risk | Handling |
|---|---|
| Android stops showing the dialog after ~2 denies | `permanentlyDenied` → OPEN SETTINGS button instead of a dead button |
| "Only this time" expires after the app is killed / user revokes in Settings | re-query status at every launch and on resume (R3); never cache "granted" forever |
| Approximate ("limited") only exists on Android 12+ and via different APIs | detect at startup, unit-test the mapping with fakes, verify on device (step 3 above) |
| Strict gating blocks the demo / annoys users | gating only in real mode; simulated mode keeps "NOT NOW" (D5) |
| Redesigned 0c no longer matches FigCraft 0c frame | keep the dialog-card look on top, add result rows below; simulated mode 0c unchanged. Optional: update FigCraft later |
| Plugin vs flutter_blue_plus permission handling | single source of truth = our `PermissionService`; `startScan` only after our guard; map its exceptions to 0a/0d |
| Windows/web/tests have no platform channel | simulated service by default outside Android; fakes in tests |
| Camera currently works without any permission (system camera app) → adding `CAMERA` changes behaviour | guard before `ImagePicker`; gallery path stays permission-free; test on device |
| `neverForLocation` on BLUETOOTH_SCAN together with GPS permission | kept — the flag only says scan results are not used for location; GPS usage is separate |
| Raw platform exceptions shown to user | catch all, l10n note, never crash |
| Rebuild effort | one extra release cycle (build ~6 min) + reinstall on phone; 1.3.0+9 installs over 1.2.0 |

## 8. Decisions needed from you

| # | Question | Recommended |
|---|---|---|
| D1 | Camera: add a 3rd card "Kamera" on 0a (deviation from FigCraft 0a which has 2 cards)? | **Yes** — you asked for camera to be in the permission page |
| D2 | When is real permission active? (a) Android always real, simulated on Windows/web/tests; (b) only with `--dart-define=PERMS_MOCK=false` | **(a)** — APK asks for real, preview keeps the demo. `PERMS_MOCK` override kept |
| D3 | Real GPS now via `geolocator` (real lat/lng/accuracy when granted) or permission only (keep KICT demo coords)? | **(a)** include geolocator |
| D4 | 0c "Izin sistem" in real mode: (a) becomes the verification/result step like the reference "Step 2 of 5" (dialog card on top + real result rows, CONTINUE locked until Allow); (b) keep it as a pure replica and add a separate verification screen | **(a)** — follows the reference, no extra screen |
| D5 | Strict gating in real onboarding: no "NOT NOW", CONTINUE disabled until all 3 permissions granted (limited/Approximate counts as OK with a tip). Simulated mode keeps "NOT NOW" | **Yes** — matches "Students must choose from the Allow options" |
| D6 | After implementation: bump 1.3.0+9, build APK, new GitHub release (English notes) | Yes |

## 9. Effort estimate

| Step | Estimate |
|---|---|
| Permission service + AppState + resume refresh + 0a (3 cards, real requests) | 2.5–3.5 h |
| 0c verification step (result rows, gating, retry / open settings) | 1–1.5 h |
| 0d + scan guards (connect/searching) | 0.5–1 h |
| Camera guard in 5e | 0.5–1 h |
| Real GPS checkpoint (geolocator) | 1–2 h |
| l10n strings + widget/unit tests | 1.5–2 h |
| On-device manual check + APK build + release | 1–1.5 h |

Total: roughly 1 to 1.5 working days.

## 10. Out of scope (for now)

- Wi-Fi sync (6a) real permissions — needs `NEARBY_WIFI_DEVICES`, different feature (M4+).
- Notifications, background location, `FOREGROUND_SERVICE`.
- iOS store build.
- Re-drawing FigCraft 0a/0c frames (we only note the 3rd camera card and the new 0c content).

## 11. Applied in Phase 0.5 (22 Dec 2026) — decisions replaced v2's D1–D6

- **0a**: two cards only (Nearby devices, Location) — *no camera card*. Explains why,
  then "BENARKAN SEMUA" triggers the real Android dialogs; "NANTI SAHAJA" kept and
  "TERUSKAN" is never blocked. Pills show real status (ACTIVE / APPROXIMATE / NEEDED).
  Permanently denied → primary button becomes OPEN SETTINGS.
- **0c**: real permission results only (Nearby devices · Location · Camera ·
  Notifications) with ALLOW per missing row, OPEN SETTINGS when blocked, CONTINUE
  always enabled. No imitation dialog.
- **Real vs simulated**: Android → real (`permission_handler`); Windows/web/tests →
  simulated. `--dart-define=PERMS_MOCK=true` forces simulated. Simulator (mock BLE)
  mode does not require Nearby devices; tapping the BT card in simulator toggles a
  simulated adapter for the 0d demo.
- **Features blocked, not onboarding**: a missing permission only blocks the feature
  that needs it, with an explanation dialog + CUBA LAGI / BUKA TETAPAN
  (`lib/widgets/permission_gate.dart::ensurePermission`): scan guard (connect_tab,
  searching_screen), camera guard (ai_review `_runAi`). Location missing → checkpoint
  is not invented, `state.locationUnavailable` is set, screens show "Location
  unavailable". Camera missing → gallery and manual entry still work.
- **Location**: `geolocator` fix (8 s time limit, last known fallback). Checkpoint stores
  the real lat/lng + accuracy; Approximate grant or accuracy > 1 km sets
  `LastSeenLocation.approximate` → warning banner on 2f/2g
  ("Approximate location — can be off by more than 1 km").
- **Notifications** (Android 13+ `POST_NOTIFICATIONS`): requested when the user turns on
  missing-item alerts (`AppState.setLeftBehindAlert(true)`).
- **0d** follows the real Bluetooth adapter (`FlutterBluePlus.adapterState`), its
  button calls `FlutterBluePlus.turnOn()`, TRY AGAIN re-reads the adapter.
- **Re-check**: after every request and on app resume (`WidgetsBindingObserver` in
  `main.dart`) `refreshPermissions()` re-queries everything; nothing is cached as granted.

### Done when (satisfied)

`flutter analyze` clean; `flutter test` 36 passed — `test/permissions_test.dart` covers
granted, denied, permanently denied, approximate, revoked (resume refresh), request
re-query, scanner guard, adapter off (0d), camera guard; `test/widget_test.dart`
(onboarding) updated to the new 0c.

### Real-phone checklist (Phase 0.5)

1. Fresh install → 0a → BENARKAN SEMUA → Android dialogs: Nearby devices then Location
   (Precise/Approximate maps; While using the app / Only this time / Don't allow) →
   complete 0b → 0c shows ACTIVE for what was granted.
2. Location dialog → Don't allow → 0a shows NEEDED → 0c row shows ALLOW → try again.
3. Location → Approximate → 0a pill APPROXIMATE; 0c shows the approx warning note;
   after a scan a missing item's checkpoint shows the "can be off by > 1 km" banner.
4. Deny twice → buttons become OPEN SETTINGS → allow in Settings → return to app →
   pills flip to ACTIVE without restarting (resume refresh).
5. Only this time → kill app → reopen → 0c status reflects the expiry.
6. 5e camera button with camera denied → "Camera permission needed" dialog; gallery
   and manual form still work.
7. Bluetooth off in Android settings → SCAN → 0d → OPEN SETTINGS → enable → TRY AGAIN.
8. Notifications: turn on missing-item alerts (Settings toggle, Phase 4 UI) → Android 13
   asks for notification permission.
9. Simulator build (`--dart-define=PERMS_MOCK=true`) behaves like the demo (no dialogs,
   Nearby card tap toggles the simulated adapter).
