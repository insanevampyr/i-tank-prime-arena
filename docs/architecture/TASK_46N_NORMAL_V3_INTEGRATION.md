# Task 46N — NORMAL compact v3 integration

Status: implementation completed; final acceptance evidence is recorded below. The earlier blocked-only report is superseded by the owner's explicit shared-writer-guard authorization. No legacy character was converted or read. No production Web artifact was exported or deployed.

## 1. Scope and writer-guard prerequisite

`CharacterSaveStorage.compact_writer_guard()` is an explicit opt-in construction path. Its root must be the absolute, canonical application userdata `compact_v3_characters/(normal|dev_normal)/<64 lowercase hex>` location, optionally ending in `/ownership`. Empty, escaped, other-namespace, malformed and unapproved paths fail closed. Existing link/file components reject. Legacy default construction and existing disposable-root restrictions are unchanged. Reopening an invalid compact guard remains invalid; the compact service checks its exact root and never reopens an empty root using the legacy default.

The transaction owner and temporary-request owner now admit this same narrowly validated root in addition to their existing disposable locations. No ownership/gate/request authorization was removed. The additional temporary-request predicate was necessary because its old disposable-only admission fence otherwise rejected an admitted production-shaped aggregate. The shared coordinator, capture gate and v3 codec remain unchanged.

## 2. Identity, creation and normal-scene integration

The immutable instance identity is `(namespace, authored profile ID, epoch)`. The fixed authored identity remains `prod_vaelis_thorn` for NORMAL; the unique epoch distinguishes independently persistent characters. The locator is SHA-256 of the complete epoch. Display suffixes are labels, never identity or storage authority.

`test_arena.tscn` now uses the small selected-character subclass of the existing compact controller, which itself reuses the original Arena controller, session and coordinator. It bootstraps an unpersisted Guard only to initialize existing UI; START cannot run a character before explicit admission. NEW CHARACTER requires confirmation and uses the verified Vaelis preset. It creates a new epoch and never treats a historical or unavailable character as fresh.

LOAD / RESUME RUN lists multiple instances. Selection metadata is untrusted; load independently cold-validates exact snapshot bytes and namespace/profile/epoch before admission. Selecting a list row does not change the admitted SAVE target. NEW RUN has a separate explicit confirmation, retains character epoch and permanent evidence, and uses original new-run source authorization to allocate the new run ID. Unfinished NORMAL runs retain their admitted multiplier. Completed-circuit new runs reuse the original service's completed-run authorization, without fabricating unfinished-run permission.

The creation dialog offers the existing XP ×10 policy selection only when DEV tools are visible. The choice is captured before asynchronous admission and locked by the original run policy. Turning tools off cannot change the namespace or policy. NORMAL ×10 does not authorize DEV Refresh or the historical-only EXPC grant. The normal creation action does not create new legacy DEV characters.

Two integration edge cases were corrected within the existing APIs: final browser circuit acknowledgement no longer attempts an extra NEXT WAVE, and an initial Windows write failure after actor adoption keeps the new unacknowledged character available for exact retry rather than restoring a retired actor. Failure before adoption preserves the previous runtime. The previous character's acknowledged stored state is never rewritten by selecting, creating, canceling or retrying another instance.

## 3. Storage, catalog and helper

Windows storage is the current application's userdata directory plus `compact_v3_characters/<namespace>/<sha256(epoch)>`. Each instance keeps the existing exact head/current/replica protocol and writer guard. The adapter independently checks the root against decoded epoch on load and publish. Reopen and NEW RUN retain that root.

Edge uses `itank-arena-compact-v3-<namespace-with-hyphens>-<sha256(epoch)>`, database version 1, independently from legacy and disposable databases. GDScript and JS check the selected instance binding. Existing atomic IndexedDB publication, Web Locks, CAS, exact bytes/readback, cold verification and replica recovery are retained. Production fault/test-store endpoints are disabled.

Discovery uses Windows head metadata and actual Edge `indexedDB.databases()` plus read-only head inspection; no separate progression catalog or second authority was introduced. A missing/damaged head appears unavailable. A vanished database is not recreated by discovery. Enumeration failures are explicit. Ticketed discovery callbacks cannot repopulate a canceled listing; selection retry captures the original descriptor, and cancellation cannot admit a late response. A genuinely indefinitely blocked catalog request has no new timeout/recovery framework in this pass; refresh cancels its ticket.

The native helper is source-built and packaged at `native/windows/safe_head_replace.exe` with `helper.json`. The adapter verifies its exact application-relative path and SHA-256; the UI checks its app-name manifest. The C helper retains old disposable allowlists and adds only the compiled application userdata compact root, namespace and full 64-hex instance key. Existing NTFS/same-volume/final-path/reparse/hardlink/replacement checks remain. No shell runtime dependency or remove-then-move fallback was added.

Production helper manifest:

```json
{
  "version": 1,
  "app_name": "ITank Prime Arena",
  "sha256": "b8b7c5854d004105064eb8cb8284e07ea947be3e2b5e2caf0d018a2c50d04646",
  "source_sha256": "c6ca4cab16966bd397479cf6c3096ce12c83adc957f3f429039694758981f251"
}
```

The isolated Windows app is `Arena46N-Isolated-5s0ji63p`, compiled with its own distinct helper allowlist. Its helper is not the production binary. Sentinel diagnostics ran against the packaged production binary only in existing disposable sentinel roots. No actual `ITank Prime Arena` userdata character was inspected or published.

## 4. Legacy preservation and explicit unsupported features

The new `legacy_arena.tscn` inherits the same visual scene and explicitly restores the unchanged original controller. LEGACY CHARACTERS / TEST FIXTURES is a deliberate safe-boundary action. Existing production legacy storage, V2/V4/V5 readers, reward/purchase/credit rules, legacy DEV access and TEST fixtures remain unchanged. No automatic enumeration, migration, merging or conversion of owner legacy data occurs on compact startup.

Portable compact backups are **unavailable** and labelled `Portable backups unavailable for compact v3`. Legacy file/grant controls are removed from the compact route, not repurposed to accept unsupported v3 files. Existing legacy backup controls remain in the legacy scene. There is no compact delete, rename, import or custom-stat creator.

## 5. Exact changed-file manifest

Modified production/integration files:

- `scenes/test_arena.tscn`
- `scripts/rewards/character_save_storage.gd`
- `scripts/rewards/disposable_v3_creation.gd`
- `scripts/rewards/minimal_character_transactions.gd`
- `scripts/rewards/minimal_v3_browser_storage.gd`
- `scripts/rewards/minimal_v3_browser_store.js`
- `scripts/rewards/minimal_v3_windows_storage.gd`
- `scripts/rewards/temporary_character_requests.gd`
- `scripts/ui/disposable_v3_arena.gd`
- `tools/windows/build_safe_head_replace.py`
- `tools/windows/safe_head_replace.c`

Added files (including required UID files and packaged artifact):

- `scenes/legacy_arena.tscn`
- `scripts/rewards/compact_v3_character_catalog.gd`
- `scripts/rewards/compact_v3_character_catalog.gd.uid`
- `scripts/ui/compact_v3_character_selection.gd`
- `scripts/ui/compact_v3_character_selection.gd.uid`
- `native/windows/safe_head_replace.exe`
- `native/windows/helper.json`
- `tests/compact_v3_normal_probe.gd`
- `tests/compact_v3_normal_probe.gd.uid`
- `tests/test_compact_v3_writer_guard.gd`
- `tests/test_compact_v3_writer_guard.gd.uid`
- `tests/test_compact_v3_instance_admission.gd`
- `tests/test_compact_v3_instance_admission.gd.uid`
- `tests/test_compact_v3_windows_route.gd`
- `tests/test_compact_v3_windows_route.gd.uid`
- `tests/browser/compact_v3_normal_release.gd`
- `tests/browser/compact_v3_normal_release.gd.uid`
- `tests/browser/test_compact_v3_normal_edge.js`
- `tests/browser/compact_v3_normal_acceptance.js`
- `docs/architecture/TASK_46N_NORMAL_V3_INTEGRATION.md`

The following 38 existing test/diagnostic files have only literal fixture-path replacements from `res://scenes/test_arena.tscn` to `res://scenes/legacy_arena.tscn`. A byte comparison after newline normalization proved that exact replacement accounts for every change in these files. Assertions and original source oracles are unchanged. New NORMAL acceptance explicitly loads the real `test_arena.tscn`.

- `tests/browser/playable_persistence_acceptance.gd`
- `tests/browser/verify_playable_web_export.gd`
- `tests/manual_character_backup.gd`
- `tests/playable_persistence_process_probe.gd`
- `tests/test_build_identification.gd`
- `tests/test_character_equipment_foundation.gd`
- `tests/test_character_persistence_session.gd`
- `tests/test_combat_readiness_hud.gd`
- `tests/test_combat_usability.gd`
- `tests/test_common_spadoodle_wave.gd`
- `tests/test_five_wave_encounter_framework.gd`
- `tests/test_floating_combat_text.gd`
- `tests/test_goblin_wall_navigation_seed_controls.gd`
- `tests/test_hold_to_attack.gd`
- `tests/test_mouse_hold_arrow_movement.gd`
- `tests/test_movement_congestion_presentation.gd`
- `tests/test_nine_location_targeting.gd`
- `tests/test_playable_browser_persistence.gd`
- `tests/test_playable_character_selection.gd`
- `tests/test_playable_different_size_combat.gd`
- `tests/test_playable_vaelis_persistence.gd`
- `tests/test_playtest_quality.gd`
- `tests/test_presentation_event_consumption.gd`
- `tests/test_seed_focus_target_hud.gd`
- `tests/test_task31l_lag_and_labels.gd`
- `tests/test_task_35i_wave_five_test_mode.gd`
- `tests/test_task_35j_persistent_waves_and_spear_marker.gd`
- `tests/test_task_36a_rewards_and_loot.gd`
- `tests/test_task_36b_character_advancement.gd`
- `tests/test_task_36c_inventory_equipment_consumables.gd`
- `tests/test_task_36f_rewards_usability.gd`
- `tests/test_task_36g_fix2_weapon_handling.gd`
- `tests/test_task_36g_xp_and_potions.gd`
- `tests/test_task_36i_ui_cleanup.gd`
- `tests/test_vaelis_force_magic.gd`
- `tests/test_wave_performance_hpc.gd`
- `tests/test_wave_three_skelly_hades.gd`
- `tests/test_web_hud_facing.gd`

No changes to `arena_combat_controller.gd`, `character_persistence_coordinator.gd`, combat simulation, snapshot codecs, historical source validators, character definitions, advancement rules or save formats were required.

## 6. Verification results

| Check | Actual result |
|---|---|
| Compact writer guard | 21 assertions PASS |
| Two-instance admission and NEW RUN root | 14 assertions PASS |
| Windows route, CAS, failed write/retry, exact repair | 20 assertions PASS |
| Legacy character selection | PASS, no assertion total emitted |
| Legacy playable Vaelis persistence | PASS, no assertion total emitted |
| Historical RESUME / NEW RUN selection | 139 assertions PASS |
| Existing v3 coordinator/source-state equivalence | 306 assertions PASS, earlier retained result from this task |
| Existing temporary request-context regression | 140 assertions PASS, earlier retained result from this task |
| Packaged native helper sentinel diagnostics | 348 assertions PASS |
| Windows actual rendered NORMAL, 1280×900 | 276/276 checks PASS |
| Windows actual rendered NORMAL, 1664×935 | 276/276 checks PASS |
| Actual Edge release-WASM, 1280×900 | 271 playable + 20 browser/storage checks PASS |
| Actual Edge release-WASM, 1664×935 | 271 playable + 20 browser/storage checks PASS |

Windows tests used native Godot debug with the real renderer, packaged isolated helper and filesystem. Edge used an actual headless isolated Edge process with release WASM and real IndexedDB/Web Locks, not a mock browser. The 20 browser checks include independent rows, two-tab ownership rejection, wrong-epoch publication rejection, stale-head rejection, exact retry, cold page reload, failed actual LOAD/CANCEL preserving the prior session, incomplete catalog entry and unavailable enumeration. The playable checks include real input/control dispatch, failed-save retry, full-circuit completion, confirmed NEW RUN, multiple selected instances and a genuine funded END purchase on NORMAL ×10. Full registered regression was not rerun.

Final private harness PCK SHA-256 at both viewports: `2ae228d346c90dd5e46c5d80001d65b9204dd5788d23d4f5a9a5ed176ff763dd`. This identifies only the disposable acceptance harness, not a production release.


The actual gameplay-control fixtures use genuine original attacks, defense, damage, rewards, loot, equipment commands, consumable use, END purchase and run APIs. Wounded/repositioned NPC fixtures and a catalog-backed potion isolate persistence; this is not a difficulty/balance acceptance. The saved full body includes resources, RNG, equipment, original progression and essential irreversible evidence. A/B/C comparisons use the entire acknowledged body, not balances alone.

The new Windows initial-publication failure fixture subclasses only the test controller to inject the existing disk-full fault immediately after actor admission. It proves truthful NOT SAVED, a live new actor/epoch, unchanged genesis across exact retry, and unchanged previously saved B. Genesis is the immutable admitted current record; it does not use a routine `_pending` entry, and the test checks its exact character bytes/state rather than inventing that requirement.

Earlier failed runs are retained as diagnostics, not counted as acceptance: legacy tests initially used the newly changed normal scene; temporary runners initially lacked the expected project version/viewport; one new test incorrectly expected an `xp_multiplier` field on award rows instead of validating their original run binding; synthetic dialog control input exposed a creation-dialog layout/wiring problem; a peer-tab test initially left the Godot page backgrounded during reload; and the new native injection initially lost PackedScene-exported NodePaths when replacing its script. These were corrected at their actual test/UI boundaries, without weakening strict source comparison or changing gameplay/save semantics. The initial-publication lifecycle fix above is a production correction, separately tested.

An intentional malformed-head Windows rejection emits Godot's JSON parse diagnostic; that negative test passes by rejecting the damaged head. No release-WASM runtime script errors were accepted. Some temporary harness imports emit fallback UID/resource warnings; these are not represented as a production build certification.

## 7. Timings and evidence boundaries

| Platform / viewport width | Samples | p50 ms | p95 ms | Maximum ms |
|---|---:|---:|---:|---:|
| Windows 1280 | 53 | 1.911 | 6.251 | 8.577 |
| Edge 1280 | 51 | 514.300 | 647.900 | 790.100 |
| Windows 1664 | 53 | 1.542 | 4.576 | 4.814 |
| Edge 1664 | 51 | 606.900 | 774.100 | 990.100 |

These are **post-control-dispatch polling waits**, not complete end-to-end save latency. Native synchronous encoding/publication can already have occurred inside the control callback. No complete-save performance SLA, release-native benchmark or memory improvement is claimed. Normal bodies in this fixture reached about 69 KB; they retain one current state, bounded journal and essential facts, not complete historical character generations. No 1,005-item storage matrix was repeated; the prior coordinator proof characterization is separate native evidence.

All evidence is in the dedicated OS-TEMP root:

`C:/Users/mxz/AppData/Local/Temp/arena46n-integration-5s0ji63p/`

Windows used its isolated app-name userdata. Edge used a new disposable profile and random private loopback origin, actual Godot 4.7.2 single-threaded release WASM and Edge 158.0.4370.33. Test export/import affected only the TEMP project. The production `builds/web` export and localhost:8000 owner tab were not changed or accessed. Browser CDP screenshots and Windows renderer captures are in the same evidence root. These are automated isolated tests, not owner-browser acceptance.

## 8. Remaining limitations and owner manual checklist

- No production Web build/export/deployment was requested or performed. The existing owner-served build does not acquire these source changes until a separately authorized export.
- Portable v3 backups/import/restore remain explicitly unsupported. Real valuable progression should not be treated as backed up by these controls.
- Windows stale writer locks fail closed; there is no automatic lock deletion/recovery added here. Neither sentinel crash tests nor this integration establish hardware power-loss guarantees.
- Edge discovery requires `indexedDB.databases()` and persistence requires the original secure-context/crypto/Web Locks capabilities. Browser quota, eviction, unavailable storage and origin changes remain real deployment risks.
- No owner character, historical save or production browser database was used. Historical-to-v3 conversion is excluded, especially when original irreversible facts are unavailable.
- Full registered regression, production Windows release packaging/installer acceptance, production Web export and owner manual acceptance were not performed. The helper is now packaged in the source tree; any future Windows installer/export must carry its adjacent exe/manifest and preserve the exact app name/path.

Owner checklist using **new test characters only**:

- Open the normal scene; create A and B with NEW CHARACTER, and select/load them independently.
- Start combat with the panel closed; move/attack; open inventory; equip/handle/use a disposable item.
- Earn/save on A, select B, then reload A and confirm independent progression, items and checkpoint.
- Confirm DEV tools and XP ×10 choices do not change identity; the admitted policy stays LOCKED.
- RESUME, NEXT WAVE, and explicitly confirmed NEW RUN preserve permanent progression.
- Verify saving/error/retry status and the unavailable-backup label at both supported desktop sizes.
- Use the explicit LEGACY / TEST action only deliberately; no legacy profile is automatically converted.

## 9. Git and preservation

Branch `main`, HEAD `20003f8b7bca601e02d155b8430481e07c0f3845`. Index empty. No Git mutations were performed. Task manifest: 49 modified tracked files plus 20 added files (69 task files including this report); `project.godot` is an additional pre-existing modification, untouched by this task. The pre-existing #46M audit is not a #46N modification.

`project.godot` SHA-256 remains `8398f110f77d7712eb19c283eb9f745c7123feab9557187778da412639ba5692`. The baseline comparison confirms unchanged combat, codecs, original coordinator/validators, Roadmap and Combat Specification. Protected directories and boss document were not opened, copied or changed; their pre-existing untracked status is preserved. Owner browser data and backups were not accessed. Only status names, not protected contents, were inspected.

Exact final worktree status:

```text
 M project.godot
 M scenes/test_arena.tscn
 M scripts/rewards/character_save_storage.gd
 M scripts/rewards/disposable_v3_creation.gd
 M scripts/rewards/minimal_character_transactions.gd
 M scripts/rewards/minimal_v3_browser_storage.gd
 M scripts/rewards/minimal_v3_browser_store.js
 M scripts/rewards/minimal_v3_windows_storage.gd
 M scripts/rewards/temporary_character_requests.gd
 M scripts/ui/disposable_v3_arena.gd
 M tests/browser/playable_persistence_acceptance.gd
 M tests/browser/verify_playable_web_export.gd
 M tests/manual_character_backup.gd
 M tests/playable_persistence_process_probe.gd
 M tests/test_build_identification.gd
 M tests/test_character_equipment_foundation.gd
 M tests/test_character_persistence_session.gd
 M tests/test_combat_readiness_hud.gd
 M tests/test_combat_usability.gd
 M tests/test_common_spadoodle_wave.gd
 M tests/test_five_wave_encounter_framework.gd
 M tests/test_floating_combat_text.gd
 M tests/test_goblin_wall_navigation_seed_controls.gd
 M tests/test_hold_to_attack.gd
 M tests/test_mouse_hold_arrow_movement.gd
 M tests/test_movement_congestion_presentation.gd
 M tests/test_nine_location_targeting.gd
 M tests/test_playable_browser_persistence.gd
 M tests/test_playable_character_selection.gd
 M tests/test_playable_different_size_combat.gd
 M tests/test_playable_vaelis_persistence.gd
 M tests/test_playtest_quality.gd
 M tests/test_presentation_event_consumption.gd
 M tests/test_seed_focus_target_hud.gd
 M tests/test_task31l_lag_and_labels.gd
 M tests/test_task_35i_wave_five_test_mode.gd
 M tests/test_task_35j_persistent_waves_and_spear_marker.gd
 M tests/test_task_36a_rewards_and_loot.gd
 M tests/test_task_36b_character_advancement.gd
 M tests/test_task_36c_inventory_equipment_consumables.gd
 M tests/test_task_36f_rewards_usability.gd
 M tests/test_task_36g_fix2_weapon_handling.gd
 M tests/test_task_36g_xp_and_potions.gd
 M tests/test_task_36i_ui_cleanup.gd
 M tests/test_vaelis_force_magic.gd
 M tests/test_wave_performance_hpc.gd
 M tests/test_wave_three_skelly_hades.gd
 M tests/test_web_hud_facing.gd
 M tools/windows/build_safe_head_replace.py
 M tools/windows/safe_head_replace.c
?? "assets/Rare Human Warrior (Boss).doc"
?? "character saves/"
?? docs/architecture/TASK_46M_PRODUCTION_V3_INTEGRATION_AUDIT.md
?? docs/architecture/TASK_46N_NORMAL_V3_INTEGRATION.md
?? native/
?? scenes/legacy_arena.tscn
?? scripts/rewards/compact_v3_character_catalog.gd
?? scripts/rewards/compact_v3_character_catalog.gd.uid
?? scripts/ui/compact_v3_character_selection.gd
?? scripts/ui/compact_v3_character_selection.gd.uid
?? tests/__pycache__/
?? tests/browser/compact_v3_normal_acceptance.js
?? tests/browser/compact_v3_normal_release.gd
?? tests/browser/compact_v3_normal_release.gd.uid
?? tests/browser/test_compact_v3_normal_edge.js
?? tests/compact_v3_normal_probe.gd
?? tests/compact_v3_normal_probe.gd.uid
?? tests/test_compact_v3_instance_admission.gd
?? tests/test_compact_v3_instance_admission.gd.uid
?? tests/test_compact_v3_windows_route.gd
?? tests/test_compact_v3_windows_route.gd.uid
?? tests/test_compact_v3_writer_guard.gd
?? tests/test_compact_v3_writer_guard.gd.uid
?? tmp/
```


## 10. Owner launch instructions and decision

From PowerShell, launch the real NORMAL scene from this working tree (no disposable-route flag):

```powershell
& 'C:\Users\mxz\Desktop\GoDot\Godot_v4.7.2-stable_win64_console.exe' --path 'C:\Users\mxz\Desktop\Projects\ITank Prime\Video Game\ITank Arena\i-tank-prime-arena' 'res://scenes/test_arena.tscn'
```

Use NEW CHARACTER to create a new independent Vaelis instance. Use CHARACTERS / SAVE to choose another instance, LOAD / RESUME RUN, SAVE CHECKPOINT at downtime, RETRY SAME SAVE or confirmed NEW RUN. New compact data resides separately from legacy data. Do not use owner legacy characters as test fixtures.

Visual review found one remaining presentation limitation: the inherited responsive HUD can rewrite its instruction text to say `R resets` in Edge after layout. The compact controller rejects implicit reset and directs the user to confirmed NEW RUN; this is a misleading hint, not an enabled reset or persistence bypass. It is documented for owner review without adding another source change during finalization. Existing test-fixture NPC labels can also crowd the wounded/repositioned fixture's player labels; the new selection panel itself fits both tested viewports and closes for combat.

**GO for limited owner manual testing of newly created compact characters in the source-native NORMAL game.** Automated Windows/Edge acceptance passed; portable backups remain unavailable. **NO-GO for assuming the existing owner-served Edge build contains these changes**: no production export/deployment was made. Production browser acceptance requires a separately authorized fresh export. No legacy conversion, activation for existing characters or subsequent implementation is authorized by this report.

