# Task 47B — Five-wave Mana recovery regression

## Decision

**GO: the three reported Mana-equality failures are corrected by a test-only patch.** No production mechanic, authoritative state handling, save format or persistence code changed. Full actor equality remains enforced. No owner playtesting, browser acceptance, export or deployment is claimed.

## Root cause and reproduction

Read `TASK_47A_SPADOODLE_COLLISION_FIX.md` and reproduced all three failures against the current dirty working tree in an isolated Godot project. `before.json` contains the three full failure messages.

`_test_safe_downtime_preserves_authoritative_actor_state()` records `player_state.to_dictionary()`, manually sets every enemy HPC to zero, and calls `session.advance_by(1)` to let the session discover victory. The manual helper does not itself enter downtime. The session is still active during this final microsecond.

Call path:

1. `ArenaCombatSession.advance_by()` enables eligible active-wave recovery.
2. `simulation.advance_to()` reaches the one-microsecond timestamp.
3. `CombatSimulation._advance_clock_to()` applies `ArenaManaRecovery.step()` using event-time effective WIS.
4. At WIS 10 and current Mana below maximum, exactly **10 integer fraction units** accrue. No whole Mana is granted. Actor revision increases once because its authoritative fraction changed.
5. `_update_encounter_outcome()` observes the synthetic enemy defeats, enters downtime and disables further recovery.
6. Inactive-session advancement returns without advancing the combat clock. NEXT WAVE does not accrue recovery time.

The original comparison used the pre-tick actor for all three checkpoints. Thus one legitimate mutation produced three failures; continued downtime and NEXT WAVE were not independently adding recovery.

## Applicable rules

The owner-approved Arena #45D override, recorded in `docs/architecture/TASK_45D_CHARACTER_CORRECTIONS.md` under **Arena Mana recovery**, specifies:

- MR/Min = effective WIS / 2 during eligible active-wave simulation time only.
- Fraction units have denominator 120,000,000; each active microsecond adds effective WIS units.
- Only whole Mana is awarded; maximum saturation discards excess fractions.
- READY, downtime, menus, stopped simulation and wall-clock time cannot accrue recovery.
- Fractional progress survives legitimate checkpoints without a new recovery grant.

The actual `arena_mana_recovery.gd::step()` implements this exact integer arithmetic. Prime V3's printed MR/H charts remain unchanged; this is the explicit Arena override, not a newly inferred tabletop rule. No advancement purchase, level-up or save operation occurs in this fixture's final microsecond.

## Exact files changed

1. `tests/test_five_wave_encounter_framework.gd`
   - Assert that the fixture has effective WIS 10 and initially empty progression.
   - Predict **only** `progression.mana_recovery_units = 10` and one actor revision increment before advancing the final active microsecond.
   - Assert exactly one microsecond of simulation elapsed.
   - Retain all three complete actor-dictionary comparisons, along with existing frozen-clock/event tests.
   - Add `_test_final_active_microsecond_mana_boundary()`: start one Mana below maximum with 119,999,990 units; one active microsecond completes exactly one Mana, clears the fraction and increments revision once. Full actor equality, frozen clock and no new events prove that 300 seconds of requested downtime and explicit NEXT WAVE add nothing further.
2. `docs/architecture/TASK_47B_FIVE_WAVE_MANA_REGRESSION.md` — this report.

The prior #46N `legacy_arena.tscn` fixture-path edit in the same test file is preserved. No dictionary keys are excluded from equality; no after-the-fact runtime snapshot is substituted as the expected result. Twelve additional explicit assertions cover the fixture assumptions and boundary behavior.

## Verification

Godot 4.7.2, native headless, disposable project/application data only:

| Check | Result |
|---|---|
| Original five-wave suite against entry working tree | 3 failures reproduced |
| Corrected five-wave suite, including boundary case and original replay/two-client checks | PASS, zero failures |
| Arena #45D Mana recovery, including checkpoint/reload and simulated-client recovery convergence | 104 assertions PASS |
| Permanent WIS advancement | 2,056 assertions PASS |
| Historical event-time WIS/Mana replay | 73 assertions PASS |
| #47A Spadoodle retirement/navigation | 37 assertions PASS |
| Persistent wave transitions / original replay / simulated clients, at 1152×1152 | PASS |
| Godot isolated import and final runtime parsing | PASS |
| `git diff --check` | PASS |

### Other failures and harness corrections disclosed

The first combined verification attempt exposed an error in the new expected dictionary construction: `CombatActorState.to_dictionary()` omits empty progression. The test now explicitly checks that initial state and predicts the newly introduced progression dictionary. That attempt is not counted as a successful run.

The isolated project initially lacked the WIS suite's source-only frozen catalog `docs/audits/TASK_37C_VERIFIED_SOURCE_CATALOG.json`, producing a script error and only partial assertions. The catalog was copied from repository source into the disposable project; the complete WIS run then passed 2,056 assertions. Production data/validators were not modified. The final combined run has no script errors.

At the temporary runner's 1280×900 viewport, the persistent-wave suite's unrelated spear-marker test expects fixed 24 pixels/foot: expected `(96,96)`, rendered `(106.6667,106.6667)`. The responsive layout scales the presentation at that viewport. Its original assertion and production layout remain untouched. Running the same entire unmodified suite at 1152×1152, where the asserted 24-pixel scale applies, passes. This presentation/test viewport limitation remains disclosed; it is not a Mana regression and no blanket all-viewports-green claim is made.

No full regression or actual Edge run was performed for this surgical test correction.

## Evidence and preservation

Evidence: `C:/Users/mxz/AppData/Local/Temp/arena47b-w51i766q/`:

- `before.json`, `before.log`: the current-tree three-failure reproduction.
- `verify-final.log`: passing five-wave, Mana, advancement, historical replay and #47A results; the separately disclosed 1280×900 marker expectation failure.
- `wave.log`: full persistent-wave suite PASS at 1152×1152.
- `baseline.json`: entry hashes.

All tracked entry hashes were compared after implementation: only `tests/test_five_wave_encounter_framework.gd` changed. All existing production changes, including #46N and #47A, remain byte-identical to task entry. `project.godot` remains at SHA-256 `8398f110f77d7712eb19c283eb9f745c7123feab9557187778da412639ba5692`.

No owner characters, real backups, browser storage or protected data were accessed. No persistence/source/configuration changes, staging, commits, pushes, resets, cleanup or deployment occurred. Branch `main`, HEAD `20003f8b7bca601e02d155b8430481e07c0f3845`; index empty and prior working changes preserved.

**GO for accepting the #47B test correction.** No designer ruling or production-state change is required. The unrelated scaled-marker assertion and the owner's unconfirmed zero-HPC collision case from #47A remain separate follow-up concerns. STOP after this report.
