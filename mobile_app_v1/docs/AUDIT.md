# AUDIT — BagSense app (`mobile_app_v1`) vs the Part B brief

Date: 22 Dec 2026 · App version under audit: 1.2.0+8 · Auditor: Hermes
Scope: whole Flutter project (`lib/`, `android/`, `test/`, `pubspec.yaml`) + `docs/`.

**AGENTS.md is not present in the repository** (searched `BICS 4321/` and above).
The user's Part B brief (Phase 0 – Phase 6) is therefore used as the specification,
together with the FigCraft v5 design (`04_UI/figcraft/bagsense_mobile_v5_white.figcraft`)
and `APP_SPEC.docx` for anything the brief does not mention.

Severity: **S1** blocker (feature missing / fake) · **S2** high (requirement only partly met) ·
**S3** medium (inconsistency / wrong wiring) · **S4** low (polish).

## 1. Screens — exists / partial / missing

| # | Screen (file) | Status | Gap |
|---|---|---|---|
| 0 | Splash (`splash_screen.dart`) | exists | none |
| 0a | Permissions (`permissions_screen.dart`) | **partial (S1)** | fake state only; BT card toggles a demo flag; 2 cards; no real dialog; no camera/notification permission |
| 0b | Welcome (`welcome_screen.dart`) | exists | none |
| 0c | System permission (`system_permission_screen.dart`) | **partial (S1)** | imitation Android dialog; buttons only set a bool; not driven by real status |
| 0d | Bluetooth off (`bluetooth_off_screen.dart`) | **partial (S1)** | opened from demo flag `_btOff`, not the real adapter; "BUKA TETAPAN" pushes 0c instead of opening settings; "CUBA SEMULA" just clears the flag |
| 1 | Connect (`connect_tab.dart`) | **partial (S2)** | no Disconnect button; no list switcher; connected card tap opens the (fake) Wi-Fi screen; checklist lives on a pushed screen, not in the Beg tab |
| 1b | Searching (`searching_screen.dart`) | **partial (S2)** | no timeout state; retry just calls connectBag again; device name text is a constant ternary |
| 2 | Checklist (`checklist_screen.dart`) | exists | reads AppState directly; separate route rather than the Beg tab |
| 2a | Pocket map (`pocket_map_screen.dart`) | exists | reads AppState directly |
| 2b | Tag / item detail (`item_detail_screen.dart`) | **partial (S2)** | no Edit button; delete via hidden text link only |
| 2c | Change location (`change_location_screen.dart`) | exists | |
| 2d | Location saved (`location_saved_screen.dart`) | exists | |
| 2e | History (`history_screen.dart`) | **partial (S3)** | export copies CSV to clipboard only (no file); no JSON |
| 2f | Last seen (`last_seen_screen.dart`) | **partial (S1)** | uses hard-coded KICT checkpoint; no "unavailable" state; "OPEN MAPS" opens the internal map screen |
| 2g | Location map (`location_map_screen.dart`) | **partial (S2)** | "open in Google Maps" only copies the link; no external app launch |
| 2h | Find in bag (`search_tab.dart`) | **partial (S2)** | only find + rescan; tab entry for pocket map / last seen / history missing |
| 3 | Missing item (`missing_screen.dart`) | **partial (S2)** | takes ONE itemName; other missing items are not listed |
| 4 | Connect connected (`connect_tab.dart`) | **partial (S2)** | see row 1 |
| 5a | Packing lists (`lists_tab.dart`) | exists | no "All items" entry / search |
| 5b | List detail (`list_detail_screen.dart`) | exists | |
| 5c | Register tag (`register_tag_screen.dart`) | exists | reachable only via a text link on 5b; EPC not tied to registry CSV |
| 5d | Foreign tag (`foreign_tag_screen.dart`) | **partial (S2)** | fixed demo EPC; not triggered from a scan result; reachable only from 5c |
| 5e | AI Review (`ai_review_screen.dart`) | **partial (S2)** | single "Add item" flow starts from the demo photo card → AI screen; no camera/gallery/manual chooser; low-confidence/bad-JSON UX not covered |
| 5f | Item form (`item_form_screen.dart`) | **partial (S2)** | create only (no edit mode); EPC field is free text / '—' |
| 5g | Bulk review (`bulk_review_screen.dart`) | exists | works as a fixed demo sample (kept per brief) |
| 5h | Item saved (`item_saved_screen.dart`) | exists | |
| 6 | Loading / scanning round (`loading_screen.dart`) | exists | no timeout branch |
| 6a | Sync Wi-Fi (`sync_wifi_screen.dart`) | **partial → remove (S2)** | purely simulated; button just goes to Settings; brief says remove unless it works |
| 7 | Settings (`settings_tab.dart`) | **partial (S2)** | missing: simulator/hardware switch, demo scenarios, CSV/JSON export, delete my data, privacy note, notifications toggle wiring, battery; BLE section taps into the Wi-Fi screen; UUID/MTU not in a Diagnostics sub-screen |
| T1–T4 | Tour (`widgets/tour_overlay.dart` + hooks) | exists | |
| — | All items + search | **missing (S1)** | not present |
| — | BagSense Assistant (chatbot) | **missing (S1)** | not present |
| — | Diagnostics sub-screen | **missing (S2)** | not present |
| — | Notification for missing items | **missing (S1)** | no plugin, no POST_NOTIFICATIONS |

## 2. Dead / misleading controls

| Screen | Control | Problem | Sev |
|---|---|---|---|
| 7 Settings | "BLE contract" section tap | opens `SyncWifiScreen` (wrong screen) | S2 |
| 6a Wi-Fi | "CONNECT" button | `goTab(context, 3)` — just returns to Settings, nothing happens | S2 |
| 1 Connect (connected) | Status card tap | opens the fake Wi-Fi screen | S3 |
| 0a | BT card tap | toggles the demo `_btOff` flag; does not ask Android | S1 |
| 0c | Tepat / Anggaran chips, 3 buttons | cosmetic local setState; only toggles `gpsGranted` | S1 |
| 0d | BUKA TETAPAN | pushes the 0c imitation dialog instead of OS settings | S1 |
| 0d | CUBA SEMULA | `setBtOff(false)` + pop, does not re-check the adapter | S1 |
| 2g | OPEN IN GOOGLE MAPS | copies link to clipboard only | S3 |
| 1b Searching | CUBA SEMULA | re-runs connect; no real timeout path | S3 |

## 3. Hard-coded values

| Where | Value | Sev |
|---|---|---|
| `app_state.dart` `_seedData` | 6 demo items, 3 lists, RSSI map, history, 09:41 timestamps | S2 (should come from repository seeded by registry CSV) |
| `app_state.dart` `_onRound` | checkpoint `3.25264, 101.73728`, "Depan KICT, IIUM · Gombak", 15 m, 15 s, 1.2 km | S1 |
| `app_state.dart` | `foreignEpc`, `foreignReads = 3`, `foreignRssi = -58`, `foreignSeen 09:44` | S2 |
| `app_state.dart` | `_wifiNetwork = 'KICT-Guest'` | S3 (feature removed) |
| `app_state.dart` | `nextEpc`/mock service missing-name set `{Wallet, Notebook}` and RSSI map | S2 |
| `connect_tab.dart`, `searching_screen.dart` | `'BagSense-68CC'` literal; `'paired'` literal (not localised) | S3 |
| `sync_wifi_screen.dart` | pending `12`, last sync `18:30` | S3 (screen removed) |
| `settings_tab.dart` | version date `DateTime(2026, 12, 4)`, test line "MTU 517, 203 EPC, 0 drop" (l10n) | S3 |
| `l10n.dart settings.ble*` | BLE UUIDs + MTU 517 inside Settings text (should move to Diagnostics) | S2 |
| `ai_review_screen.dart` / `bulk_review_screen.dart` | demo suggestion ("Power bank") and demo bulk rows | S3 |
| `history_screen.dart` | CSV header is a fixed English string | S4 |
| `item.dart` / register | placeholder EPC `'—'` | S3 |

## 4. Mismatches with the brief (AGENTS.md absent — brief used as spec)

| Brief requirement | Current state | Sev |
|---|---|---|
| Phase 0.5 permissions (real dialogs, real status, resume recheck, geolocator, notifications, camera on demand) | all simulated | S1 |
| Phase 1 single repository/state layer; seed from registry CSV; ScanReading model | AppState holds all data; seeds hard-coded; no registry CSV in assets; no `ScanReading` | S1 |
| Phase 2 tabs: Beg = connection + checklist; Cari = find + pocket map + last seen + history | Beg = connection only; Cari = find only | S1 |
| Phase 2 connected state: bag name, Scan now, Disconnect, list switcher; "Scan for bag" only when disconnected | only a Scan button whose meaning changes | S2 |
| Phase 2 scan flow: multiple missing, timeout, retry, reconnect | single missing item; no timeout UI; reconnect only by repeating SCAN | S2 |
| Phase 2 foreign tag flow register/ignore from scan | demo-only, reached from 5c | S2 |
| Phase 3 all items + search, edit, delete w/ confirm | missing; no edit | S1 |
| Phase 3 one Add item entry (camera / gallery / manual → AI review → pocket & tag → saved) | starts at 5e; no chooser; no pocket step after AI | S2 |
| Phase 3 AI: max 1024 px JPEG 80 (done in picker), 3 names + 1 of 6 categories, failure cases | need to confirm service + tests for camera denied / offline / timeout / bad JSON / low confidence / duplicate tag | S2 |
| Phase 4 local notification on missing item; POST_NOTIFICATIONS | absent | S1 |
| Phase 4 last-seen GPS + accuracy + unavailable + open Google Maps | hard-coded, clipboard only | S1 |
| Phase 4 Settings: simulator/hardware switch, demo scenarios, CSV/JSON export, delete data, privacy text, Diagnostics sub-screen, simulated battery label; remove Wi-Fi screen | absent / wrong wiring | S2 |
| Phase 5 BagSense Assistant (tools, confirmation card, BM/EN, relay `chat` action, offline fallback, first-use notice) | absent; relay has no `chat` action | S1 |
| Phase 6 360×800 overflow, large text, contrast, 48 dp targets, mixed language | not checked | S2 |

## 5. Severity ranking (count)

- **S1 blockers (11):** permissions fake (0a/0c/0d), hard-coded last-seen, no repository/CSV seed, tab structure, all-items screen, notifications, Settings gaps, chatbot missing, missing-multi items, camera/gallery/manual chooser.
- **S2 high (14):** connected state controls, scan timeout/reconnect, foreign tag flow, edit item, AI failure handling, diagnostics, BLE text placement, Wi-Fi screen to remove, paired literal, etc.
- **S3 medium:** export to clipboard only, map launch, hard-coded test-line values, demo values, '—' EPC.
- **S4 low:** CSV header language, minor copy.

## 6. Files each later phase will touch

**Phase 0.5 (permissions)**
- new: `lib/services/permission_service.dart`, `lib/services/location_service.dart`, `test/permissions_test.dart`
- edit: `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/state/app_state.dart`, `lib/main.dart`, `lib/screens/permissions_screen.dart`, `system_permission_screen.dart`, `bluetooth_off_screen.dart`, `connect_tab.dart`, `searching_screen.dart`, `ai_review_screen.dart`, `last_seen_screen.dart`, `location_map_screen.dart`, `settings_tab.dart`, `lib/l10n.dart`, `test/widget_test.dart`
- docs: `docs/2026-12-22_permissions_plan_v2.md` (append the applied decisions + phone checklist)

**Phase 1 (data layer)**
- new: `lib/data/bag_repository.dart`, `lib/data/registry_seed.dart`, `assets/data/registry_tag_barang_v1.csv`, `lib/models/scan_reading.dart`, `test/repository_test.dart`
- edit: `lib/state/app_state.dart`, `lib/models/inventory_round.dart`, `lib/services/mock_ble_service.dart`, `lib/screens/{checklist,pocket_map,lists_tab,list_detail,history_screen,search_tab,missing_screen}.dart`, `pubspec.yaml` (assets)

**Phase 2 (navigation & core flow)**
- new: `lib/screens/beg_tab.dart` (connect + checklist), `lib/screens/find_hub_screen.dart`, `lib/screens/checkpoints_screen.dart`, `test/flow_test.dart`
- edit: `lib/screens/home_shell.dart`, `lib/widgets/nav_bar.dart`, `connect_tab.dart`, `checklist_screen.dart`, `missing_screen.dart`, `foreign_tag_screen.dart`, `searching_screen.dart`, `loading_screen.dart`, `lib/state/app_state.dart`, `lib/l10n.dart`

**Phase 3 (items & AI)**
- new: `lib/screens/all_items_screen.dart`, `lib/screens/add_item_chooser.dart`, `test/ai_flow_test.dart`
- edit: `lib/screens/item_detail_screen.dart`, `item_form_screen.dart`, `ai_review_screen.dart`, `bulk_review_screen.dart`, `lib/services/ai_autofill_service.dart`, `lib/state/app_state.dart`, `lib/l10n.dart`

**Phase 4 (alerts, location, settings)**
- new: `lib/services/notification_service.dart`, `lib/screens/diagnostics_screen.dart`, `lib/services/export_service.dart`, `test/settings_test.dart`
- edit: `lib/state/app_state.dart`, `lib/main.dart`, `lib/screens/settings_tab.dart`, `last_seen_screen.dart`, `location_map_screen.dart`, `beg_tab.dart`, `lib/l10n.dart`, `pubspec.yaml`, `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`
- delete: `lib/screens/sync_wifi_screen.dart`

**Phase 5 (assistant)**
- new: `lib/services/assistant_service.dart`, `lib/services/assistant_relay.dart`, `lib/screens/assistant_screen.dart`, `test/assistant_test.dart`, `Week11_14Dec-20Dec/Output/AI_Proxy/2026-12-22_proxy_deepseek_apps_script_v3.gs` (+ README section)
- edit: `lib/screens/beg_tab.dart`, `lib/l10n.dart`, `pubspec.yaml` (if needed)

**Phase 6 (quality & release)**
- new: `test/small_screen_test.dart`, `docs/PROGRESS.md` (final), `docs/RELEASE_CHECKLIST.md`
- edit: any screen with overflow / contrast / touch-target fixes; `pubspec.yaml` (version bump)
