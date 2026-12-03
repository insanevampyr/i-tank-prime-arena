# Task 47C — Responsive spear-marker test correction

## Decision

**GO.** The renderer follows the approved responsive world scale. The test's fixed 24 pixels/foot expectation was obsolete. Only the directly affected test and this report changed; no production correction was necessary.

## Audit and reproduction

Reviewed the spear-marker test, `ArenaResponsiveLayout.calculate_battlefield_presentation()`, its application to the controller, `_refresh_world_item_markers()`, `_microfeet_to_pixels()` and the #47B report.

The approved world extent is 48 × 27 feet. The responsive scale is:

`min(viewport_width / 48, viewport_height / 27)` pixels per foot.

Layout supplies this scale to the controller/player. The marker projects its original authoritative integer microfeet through feet to presentation pixels. Marker `position` is the local world-presentation coordinate returned by the existing test accessor; no extra screen offset or alternate coordinate system belongs in that assertion.

The original test instead multiplied by constant `24.0`. The failure was reproduced against task-entry source at 1280×900: expected `(96,96)`, actual `(106.6667,106.6667)`. The actual scale is 26.6666666667 pixels/foot. At 1152×1152, scale is exactly 24, explaining its previous pass.

## Exact changes

1. `tests/test_task_35j_persistent_waves_and_spear_marker.gd`
   - Derive expected pixels/foot independently from the approved layout calculator and the scene's actual viewport size.
   - Add exact equality checking that the renderer/player is using that expected scale.
   - Calculate expected marker position from the original authoritative landing microfeet using that scale.
   - Retain exact Vector2 equality; no tolerance, replacement coordinate, normalization or ignored component.
   - Preserve all existing marker count/redraw, retrieval/reset, state/RNG invariance, wave-transition, original replay and simulated-client assertions.
2. `docs/architecture/TASK_47C_SPEAR_MARKER_TEST.md` — this report.

The existing #46N legacy-scene fixture-path edit in this test remains intact. No new format, test hook, production accessor or rendering behavior was introduced.

## Actual verification

Godot 4.7.2 native headless; isolated project and disposable test data. The **entire affected suite** was run independently at each requested viewport:

| Viewport | Applied pixels/foot | Full affected suite |
|---|---:|---|
| 1152x1152 | 24.000000000000 | PASS |
| 1280x900 | 26.666666666667 | PASS |
| 1664x935 | 34.629629629630 | PASS |

Every run verifies exact marker anchoring from the original landing coordinate and exact unchanged authoritative simulation/RNG across redraws. The suite includes the existing persistent circuit, invalid transitions, retirement, replay and simulated two-client convergence coverage. These suites do not emit assertion totals; none is invented here.

Related checks at 1280×900:

- `test_five_wave_encounter_framework.gd`: PASS, preserving the #47B final-active-microsecond and downtime/NEXT WAVE checks.
- `test_spadoodle_retirement_navigation.gd`: 37 assertions PASS.
- Isolated Godot import and current runtime parsing: PASS.
- Changed-file trailing-whitespace check: PASS.

No failed assertions remain in these final runs. Full regression, actual Edge, owner playtesting, exports and deployment were not performed or claimed.

## Preservation

Entry hashes were checked after completion: only the named test changed among existing tracked files. All production source, #46N integration, #47A combat changes and #47B test correction are byte-identical to task entry. `project.godot` remains at SHA-256 `8398f110f77d7712eb19c283eb9f745c7123feab9557187778da412639ba5692`.

No owner saves, backups, browser storage, protected documents/directories, Roadmap or Combat Specification were accessed or modified. No Git mutations, cleanup, export or deployment occurred. The earlier uncommitted work remains in place. The task-entry manifest was obtained through read-only Git file enumeration; no staging/commit/reset operation was used.

Evidence directory: `C:/Users/mxz/AppData/Local/Temp/arena47c-wdt7okk9/`. Files: `before.json/log`, the three viewport JSON/log pairs, `related.log`, `import.log`, `baseline.json`.

**GO for accepting the test-only correction.** No production rendering defect was found. Stop after #47C; unrelated owner gameplay acceptance remains separate.
