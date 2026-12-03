# Task 47A — Spadoodle navigation and retained-enemy collision

## Status and scope

Implemented only demonstrated shared-engine defects. **GO for focused native gameplay acceptance; NO-GO for claiming the owner's complete invisible-corpse incident resolved or a wholly green regression checkpoint.** Zero-HPC corpses already permit player passage in the reproduced engine cases. Retired positive-HPC occupancy and stale failed-route backoff were independently reproduced and corrected. The owner's exact session/state is unavailable; no owner data was inspected to guess its cause.

## Files changed

- `scripts/combat/arena_combat_session.gd`: live occupancy/reservation exclusion and failed-route invalidation.
- `scripts/combat/combat_simulation.gd`: reject defeated/retired voluntary planar and spatial movement before mutation.
- `tests/test_spadoodle_retirement_navigation.gd`: focused source-backed fixtures and rejection/replay tests.
- `tests/test_spadoodle_retirement_navigation.gd.uid`: generated Godot UID.
- `docs/architecture/TASK_47A_SPADOODLE_COLLISION_FIX.md`: this report.

No existing tests were rewritten. All #46N changes were preserved.

## Audit and reproduction

### 1. Failed path survives removal of its blocker

`_ensure_current_goblin_path()` accepts either its full navigation signature or a within-round deferral condition. The latter checked origin, small target movement and round, but did **not** check changed blockers. Consequently the signature changed after an actor died, but the deferral still returned `cached_no_legal_path`.

Disposable corridor: original radius 0.5 foot, bounds `(2,2)-(4,16)` feet; player `(3,4)`, seed-2 Spadoodles `(3,10)` and `(3,7)`. The living second actor genuinely closes the corridor. A real path search fails. Setting that disposable blocker's HPC to zero opens the path geometrically, yet the original code still refuses the route in the same round. The fixture changes HPC explicitly to isolate defeat-state handling; it is not a claim to have replayed the owner's actual killing attack.

Before patch: `cached_no_legal_path`. After patch: successful route immediately; the last enemy advances and declares its original claw attacks. A full exact living-blocker/reservation dictionary now participates in the existing deferral decision. Unchanged blockers still retain the original round-based throttle and minor-target-motion allowance. No navigation rate, geometry or new AI tactic was introduced. This is ephemeral navigation cache data, absent from the authoritative snapshot/save format.

### 2. Retired historical actors can still occupy space

All three session occupancy projections filtered HPC <= 0, but did not filter `simulation.is_actor_retired()`. Retirement deliberately retains complete actor records and can retain positive historical HPC. Those records were excluded from target selection but still blocked movement. Staging and attack-destination reservation projection had the same mismatch.

A legal original `retire_wave_combatants()` call on the disposable positive-HPC blocker reproduced all three occupancy failures and blocked the player's path onto its position. The patch excludes retired actors from planar, spatial, elevation-specific occupancy and reservation projection. Ground-enemy behavior/movement releases their navigation intent. Historical actor definitions/state/events are retained, not deleted or rewritten.

This is a demonstrated engine gap; normal completed-wave enemies ordinarily already have zero HPC. The diagnostic does **not** establish that a positive-HPC retirement caused the owner's reported corpse collision. The owner may also have encountered action/movement-budget restrictions or a different case; no speculative change to those rules was made.

### 3. Defeated movement API remains writable

`apply_authoritative_position()` and `apply_authoritative_spatial_position()` did not reject defeated or retired actors. The original planar API accepted a zero-HPC Spadoodle move and changed its revision/event history. Both voluntary entry points now reject before movement-budget/condition refresh, expenditure or event mutation. Existing attack/selection guards already reject non-live actors and remain unchanged. Source-specific forced-displacement mechanics were not redesigned.

### What was already correct

Zero-HPC actors are already absent from live session occupancy and reservations. The player could walk onto their former position before and after this patch. The existing Task31J corpse-passage test also passes. Dynamic enemy visuals do not create authoritative per-enemy physics bodies; player movement uses the session geometry resolver. No guessed remove-collision-shape fix was added.

## Tests and actual results

All runs used Godot 4.7.2 and isolated OS-TEMP projects/synthetic application userdata. No browser or owner-storage access was performed.

| Verification | Result |
|---|---|
| Initial new regression, before patch | 16 assertions, 7 failures: stale released path; defeated move accepted/state changed; three retired occupancy projections; retired-position player passage |
| Final new regression | **37 assertions PASS** |
| Common Spadoodle wave | PASS |
| Goblin wall navigation | PASS |
| Goblin wall navigation / seed controls | PASS |
| Movement congestion / corpse passage | PASS |
| Independent initiative / pursuit labels | PASS |
| Existing wall contact and collision damage | **321 assertions PASS** |
| Real NORMAL compact playable-control route, native 1280×900 | **276 checks PASS** |
| Real disposable v3 playable-control route, native 1280×900, NORMAL and eligible DEV | **204 checks PASS** |
| Five-wave encounter framework | **3 failures, exactly reproduced before patch** |
| Godot import in isolated project; current runtime parsing | PASS |
| `git diff --check` | PASS; pre-existing line-ending advisory for #46N transaction file remains |

The new suite covers living-vs-living blocking, dead-enemy passage fixtures, retired/dead reservation exclusion, immutable rejected movement, target/attack rejection, last-enemy pursuit and original claw attacks, deterministic complete state/RNG/event equality, and three Spadoodles pursuing a moved player around the existing center wall without illegal living overlap. Existing Goblin/Spadoodle suites cover frame partitioning, replay and simulated two-client convergence; their original assertions were unchanged. The wall suite verifies that collision evidence/damage behavior remains intact.

The native playable probes execute original control paths for creation, combat, equipment/consumption, save/retry, reload, NEXT WAVE and confirmed NEW RUN in synthetic storage. Their wounded/repositioned NPC fixtures test playable integration, not normal combat difficulty or owner acceptance. Separate shared-engine navigation fixtures test actual pursuit.

### Failures disclosed and kept out of scope

The five-wave framework fails these three whole-actor equality assertions:

1. Entering downtime preserves the complete actor.
2. Arbitrary downtime preserves the complete actor.
3. Explicit NEXT WAVE preserves the complete actor.

A separate disposable baseline project restored only the two combat files to their pre-#47A HEAD versions. It reproduced **exactly the same three failure strings**, including the change to the existing `progression.mana_recovery_units` remainder after the fixture's advancement. No resource-recovery, timing, expectation or save rule was changed to suppress it. NEXT WAVE is separately exercised successfully in both native playable-control runs.

The temporary runner initially requested nonexistent `test_static_wall_collision_damage.gd`. That selection error is not counted as a passing suite; the actual `test_knockback_wall_contact.gd` suite was then run and passed all 321 assertions. The added moving-pursuit test initially used Array's `all()` on a PackedStringArray; it was corrected to an explicit Array conversion and the final 37-assertion run passes. No production behavior was altered to accommodate either harness error.

## Preservation and evidence

Evidence directory: `C:/Users/mxz/AppData/Local/Temp/arena47a-ryyxoocw/`.

Important files: `before.log`, `new-verified.log`, `regression.log`, `wall.log`, `normal.json/log`, `disposable.json/log`, `baseline-five-wave.json/log`, `current-five-wave.json/log`, `preservation.json`.

The entry baseline hashes were compared again: **only the two named combat files changed among pre-existing tracked files**. Therefore all uncommitted #46N source/test changes, codecs, coordinator, character selection, storage, backups and native helper were preserved byte-for-byte. No save-contract or simulation-schema change is required. `project.godot` remains at SHA-256 `8398f110f77d7712eb19c283eb9f745c7123feab9557187778da412639ba5692`.

Protected owner documents/directories and browser storage were not read or modified. No production export/deployment, Git staging/commit/push/reset/cleanup, Roadmap/Combat Specification edit or owner playtesting occurred. Full regression and actual Edge release-WASM acceptance were not run for #47A; native results are not presented as browser results.

## Remaining acceptance

Use newly created test characters only. In Wave 2, move around the center wall, defeat a blocking Spadoodle while another is pursuing, walk through the dead actor's former position, and verify the last survivor continues attacking. Repeat in NORMAL and disposable v3, then NEXT WAVE. Living actors and static walls must continue blocking.

If the owner still cannot cross a zero-HPC enemy position, record the blocked movement reason, player action/condition/MR state and current/retired actor IDs before further changes. The precise owner case remains unverified; blanket removal of collision or action restrictions is not justified by current evidence.

**GO for focused gameplay acceptance of these corrections. NO-GO for declaring the entire reported zero-HPC collision incident conclusively fixed, or declaring all relevant regressions green while the independent three baseline five-wave failures remain.**

## Final Git status

Branch `main`, HEAD `20003f8b7bca601e02d155b8430481e07c0f3845`; index empty. All earlier dirty/untracked work remains.

```text
 M project.godot
 M scenes/test_arena.tscn
 M scripts/combat/arena_combat_session.gd
 M scripts/combat/combat_simulation.gd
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
?? docs/architecture/TASK_47A_SPADOODLE_COLLISION_FIX.md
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
?? tests/test_spadoodle_retirement_navigation.gd
?? tests/test_spadoodle_retirement_navigation.gd.uid
?? tmp/
```
