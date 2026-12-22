# PROGRESS — BagSense app rework (Part B phases)

Started: 22 Dec 2026 · Base version: 1.2.0+8 → released as 1.3.0+9 · Spec: user's Part B brief (no AGENTS.md in repo; see AUDIT.md)

| Phase | Scope | Status |
|---|---|---|
| 0 | Audit → `docs/AUDIT.md` | done (22 Dec) |
| 0.5 | Permissions per user decisions | done (22 Dec) |
| 1 | Foundation + data (repository, CSV seed, l10n/theme/widgets) | done (22 Dec) |
| 2 | Navigation + core flow (tabs, connect/scan/missing/last seen, foreign tag) | done (22 Dec) |
| 3 | Item management + AI registration | done (22 Dec) |
| 4 | Alerts, location, settings | done (22 Dec) |
| 5 | BagSense Assistant (chatbot) — needs proxy v3 deployed | done (22 Dec) |
| 6 | Quality + release | done (22 Dec) — released 1.3.0+9, tag `app-v1.3.0` |

Version 1.3.0+9. `releases/bagsense-1.3.0-partB.apk` (53,637,806 B, sha256 0ad2c8aa…cefc) is the
release asset; the phone checklist below still applies to this build. The earlier test build was
`bagsense-1.2.0-partB-test.apk` (1.2.0+8) and was removed after 1.3.0 was published (the user
asked for the new APK on the release page).

## Log

- **Phase 0 (22 Dec):** read the whole project (38 Dart files, 8.8k lines), manifest, gradle, tests,
  registry CSV, AI proxy script. Wrote `docs/AUDIT.md`: 32 screens mapped (all present),
  11 S1 blockers, 14 S2, etc. AGENTS.md missing → brief is the spec. No code changed.
- **Phase 0.5:** `lib/services/permission_service.dart` (`AppPerm`, `PermStatus`, real
  `PermissionService` on Android, simulated elsewhere/tests), `lib/widgets/permission_gate.dart`
  (`ensurePermission` → block only the feature, explain why, CUBA LAGI / BUKA TETAPAN).
  0a explains Nearby devices + Location before the Android dialog, no camera card, NANTI SAHAJA
  kept, TERUSKAN always enabled. 0c shows real statuses only. 0d follows the real adapter.
  Camera asked on tapping take photo; notifications asked when alerts are turned on.
  Location via geolocator, Approximate → warning. Recheck after every dialog and on app resume.
  Tests: `test/permissions_test.dart` (granted / denied / permanently denied / approximate /
  revoked) with `FakePermissionService` / `FakeLocationService` in `test/fakes.dart`.
- **Phase 1:** `lib/data/bag_repository.dart` (single repository for Item, PackingList,
  InventoryRound, ScanReading, LastSeenLocation) + `lib/data/registry_seed.dart` (CSV seed) +
  `lib/models/scan_reading.dart`. Every screen reads from `AppState`/repository. A missing tag
  clears its RSSI. Tests: `test/repository_test.dart` (one round → all counts/statuses update).
- **Phase 2:** `home_shell.dart` with 4 tabs (Beg = connection + checklist, Senarai, Cari =
  find / pocket map / last seen / history hub, Tetapan); highlighted tab matches pushed screens;
  connected state = bag name, Scan now, Disconnect, list switcher; Scan-for-bag only when
  disconnected; scan flow: scanning → result → missing (several) → timeout → retry → reconnect;
  foreign tag: register or ignore. Tests: `test/flow_test.dart`.
- **Phase 3:** `all_items_screen.dart` (search), item detail, edit, delete with confirmation;
  ONE "Add item" entry (`add_item_chooser.dart`): camera / gallery / manual → AI review → pocket
  and tag → saved; image resized to max 1024 px, JPEG 80; up to 3 names + 1 category from the
  six allowed; handles camera denied, offline, timeout, bad JSON, low confidence, duplicate tag.
  Tests: `test/ai_autofill_test.dart`, `test/flow_test.dart`.
- **Phase 4:** local notification when a required item is missing after a scan (zip-close
  simulated); last-seen checkpoint from phone GPS with accuracy, "unavailable" state, open in
  Google Maps; notification permission requested when alerts are switched on; Settings: language,
  simulator/hardware switch, demo scenarios, CSV/JSON export, delete my data, diagnostics, about.
  Tests: `test/settings_test.dart`.
- **Phase 5:** `lib/services/assistant_service.dart` (tools run on the phone:
  getMissingItems, findItem, getPackingList, getLastSeen, getRecentScans; write tools
  addToList / movePocket only produce a confirmation card; delete refused), `assistant_relay.dart`
  (POST `action: "chat"`, 302 follow), `screens/assistant_screen.dart` (first-use AI notice,
  suggested questions, BM/EN, data cards, CONFIRM / CANCEL), entry button on the Beg tab.
  No coordinates are ever sent to the model; offline → deterministic phone answer; unknown
  question → fallback (model not called, so it cannot invent data). Relay side:
  `Week11_14Dec-20Dec/Output/AI_Proxy/2026-12-22_proxy_deepseek_apps_script_v3.gs` (deploy to
  the SAME Web App URL; see the README in that folder). Tests: `test/assistant_test.dart` (17).
- **Phase 6:** `test/small_screen_test.dart` lays out every screen at 360×800 with 1.3× text;
  5 rows (checklist, item detail, location saved, last seen, find) now wrap instead of
  overflowing. Low-contrast `inkMuted` text switched to `ink2` (battery line, Settings chips,
  input hint). Mixed-language scan: only l10n strings + the `›` glyph remain in widgets.
  `flutter analyze` clean; `flutter test` 93 passing. Version 1.3.0+9 built and released as
  `app-v1.3.0` (asset `bagsense-1.3.0-partB.apk`).

## Decisions taken by the user for Phase 0.5 (override the earlier plan v2)

- 0a explains Nearby devices + Location before the dialog; **no camera card**.
- Keep "NANTI SAJA"; "TERUSKAN" always enabled; block only the feature that needs the
  missing permission, explain why, offer CUBA LAGI / BUKA TETAPAN.
- 0c shows the real permission results only (no imitation dialog).
- Android = real permissions; Windows/web/tests = simulation. Simulator mode (also on
  Android) does not require Nearby devices.
- Location via geolocator; Approximate → warn last-seen may be off by > 1 km.
- Camera asked when the user taps take photo; denied → gallery & manual still work.
- Notifications (Android 13+) asked when the user turns on missing-item alerts.
- 0d follows the real adapter state.
- Recheck after every dialog and on app resume; never assume granted.
- Do not bump the version or release until the user confirms the phone test.

## AUDIT.md items — status

| Item | Status |
|---|---|
| 0a/0c/0d fake permission state, imitation dialog, demo BT flag | fixed (Phase 0.5) |
| Hard-coded last-seen (KICT point) | fixed — geolocator + repository checkpoints; unavailable state |
| Last seen "OPEN MAPS" opened internal screen | fixed — opens Google Maps (`mapsUri`) |
| No repository / CSV seed / ScanReading | fixed (Phase 1) |
| Tab structure (Beg = connect + checklist, Cari = hub) | fixed (Phase 2) |
| All items + search, edit, delete with confirmation | fixed (Phase 3) |
| Camera / gallery / manual chooser | fixed (Phase 3) |
| Missing-item notification + POST_NOTIFICATIONS | fixed (Phase 4) |
| Settings gaps | fixed (Phase 4) |
| BagSense Assistant missing + relay has no chat action | fixed (Phase 5 + proxy v3) |
| 360×800 / 1.3× overflow, contrast | fixed (Phase 6); 48 dp: BSSwitch is 40×24 in a padded row — rated low, left as is |
| `diag.batteryValue` "78% · simulasi" hard-coded demo value | not fixed — mock BLE has no battery characteristic; label says "simulated" (S3) |
| CSV header in English | not fixed — data file format, intentional (S4) |

## Real-phone checklist (Android 13+, after installing the test APK)

1. Fresh install → 0a: tap TERUSKAN → Android "Nearby devices" dialog → allow → "Location"
   dialog (choose Precise) → 0c shows the REAL results.
2. Repeat and deny Location permanently → 0a shows denied-permanently, BUKA TETAPAN opens the
   Android app settings page.
3. Set Location to Approximate only (Settings → Apps → BagSense → Permissions) → scan with a
   missing item → 2f shows the "approximate — can be off by more than 1 km" warning.
4. Revoke a permission in Android settings, return to the app (resume) → 0c / 0a status updates.
5. 5e AI review → tap camera → first-time Camera dialog; deny → gallery and manual entry still work.
6. Settings → turn on missing-item alerts → Android 13+ notification permission dialog → scan
   with a missing item (zip-close simulated) → notification appears.
7. Turn Bluetooth off on the phone (hardware mode) → 0d appears from the real adapter state;
   BUKA TETAPAN opens system Bluetooth settings; turn it on → CUBA SEMULA reconnects.
8. Settings → APP MODE → Hardware: asks for Nearby devices; back to Simulator: works even with
   Nearby devices denied.
9. Assistant (needs proxy v3 deployed): "Apa yang hilang?" online → reply mentions Wallet and
   Notebook and the scan age; "Where is Umbrella?" → fallback; "Move Wallet to pocket B" →
   confirmation card; CANCEL changes nothing; CONFIRM moves it. Airplane mode → offline answer.
10. Large font (Android font size largest) → no clipped cards.

## Notes

- Proxy v3 must be deployed (replace Code.gs, new deployment version) for natural-language
  phrasing; without it the Assistant still answers from phone data and says it is offline.
- After the user confirms the phone test, nothing else is required for Part B; any phone-test
  fix would go into a follow-up version (1.3.1+10).

## 1.3.1+10 — two bug fixes + assistant scope (23 Dec 2026)

- Onboarding is now a real 3-page slider (`welcome_screen.dart`: PageView + PageController,
  dots follow `onPageChanged`, NEXT on pages 1–2, GET STARTED on page 3, SKIP everywhere):
  How to use → AI & privacy → Permissions summary (Bluetooth + GPS). New strings BM + EN.
  Onboarding is shown only on first launch: `AppPrefs` (shared_preferences; memory for tests)
  stores `onboarding_done_v1`; `completeOnboarding()` persists it; `main()` loads prefs first.
- Device selection: `AppState.selectedDevice` is the ONE variable for the tapped bag.
  `connectBag({String? deviceId})` → `BleService.connect({String? deviceId})`;
  `BegTab` passes the tapped row's name → `SearchingScreen(deviceId:)`; the real BLE service
  keeps a name→device map and connects to the tapped device; the simulator connects to it too.
  Scan-any (nothing selected) connects whatever the scan finds and shows that name.
  Searching title / connected card / bag status all read `selectedDevice`.
- Assistant (F7): new tools getPocketContents / getCounts + active-list intent; offline
  glossary EN+BM (RSSI/dBm, pocket map vs GPS, GPS accuracy limits, simulator mode, how to add
  an item) answered locally without the model; out-of-scope reply + 3 tappable example chips;
  context-aware bottom chips ("Where is <first missing>?" first); GOT IT for the AI-service
  notice persisted (`assistant_notice_seen_v1`).
- Tests: 116 passing (new `onboarding_test.dart`, `device_selection_test.dart`,
  `assistant_f7_test.dart`); `flutter analyze` clean. Released as 1.3.1+10, tag `app-v1.3.1`.

## 1.4.0+11 — F9 suggestions, startup flow fix, per-bag data (23 Dec 2026)

- F9: new `lib/services/suggestion_service.dart` (pure, local-only): ranks item names by
  frequency across rounds/lists/log, recent 30 days count double, same weekday/time-of-day
  boost, excludes items already in the target list and dismissed ones, max 5; cold start
  (< 5 history records) → default catalogue (Wallet, Keys, Phone, Charger, Water bottle,
  Notebook). `AddItemChooser` shows "Suggested for you" chips with a small × above
  camera/gallery/manual; tapping pre-fills name + category into the item form (EPC step);
  dismissals persisted (`dismissed_suggestions_v1`). Label: "Based on items you often carry"
  / "Popular starter items". Nothing leaves the phone.
- Startup (main.dart RootGate): splash ALWAYS (>= 1.5 s timer, tap cannot skip) → onboarding
  slider only if onboarding flag false or Settings → "Show intro again" → permissions screen
  only AFTER onboarding and only if a required permission is missing (Location always;
  Nearby only in real-BLE mode) → Home. Onboarding page 3 GET STARTED requests permissions,
  so a granted result skips the permissions screen. Screen 0c no longer in the startup path.
- Permissions screen: real labels GRANTED / NEEDED / DENIED / NOT NEEDED (simulator) —
  "ACTIVE" removed before grant; OPEN SETTINGS when permanently denied; privacy line replaced
  by the consistent EN+BM proxy text; NOT NOW → Home (features ask again when used).
- P1/P2: `BagRepository` keeps one `_BagData` per bagId (items, lists, rounds, checkpoints,
  pocket history, log, hasRound, lastSync) and `selectBag()` switches all getters; models
  carry `bagId`. `AppState.selectedBagId = selectedDevice ?? 'BagSense-68CC'`; connectBag /
  _onDevice call `repo.selectBag`. Existing seed data = default bag 68CC (Daily, 6 items,
  Wallet + Notebook missing); BagSense-9A99 = Trip list, 5 items (Passport, Wallet, Phone,
  Water bottle, Charger), only Charger missing, own log / pocket map / last-seen checkpoint.
- P3/P4: "NEARBY BAGS" heading + refresh icon + pull-to-refresh (`state.refreshNearby()`:
  simulator re-evaluates seeded bags after 600 ms; BLE short scan 5 s); rows show green dot
  "In range" / grey dot "last 5 min ago"; refresh never auto-connects or changes selection.
  Long-press row → Rename (label shown with the id in small text) / Forget, persisted in
  AppPrefs (`bag_label_v1_<id>`, `forgotten_bags_v1`).
- Tests: 146 passing — new `suggestion_test.dart`, `bag_scope_test.dart`,
  `startup_flow_test.dart`; older tests updated for the new startup order and labels.
  `flutter analyze` clean. Released as 1.4.0+11, tag `app-v1.4.0`. Screenshots: docs/screenshots/{before_bag, before_bag_connected,
  after_bag_nearby, after_bag_68cc, after_bag_9a99}.png.
