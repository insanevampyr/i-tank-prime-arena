# Task 46M — Production character selection and compact v3 integration audit

## Decision

**GO for one bounded, test-first integration pass after the identity/storage/deployment choices below are approved. NO-GO for simply enabling the existing disposable route in NORMAL.** The save mechanics do not need another redesign. Unique character-instance selection and production-safe routing are missing; they cannot be replaced by relabelling the single-slot LOAD button.

Audit only. This document is the sole added/modified file. Findings below come from current source inspection unless explicitly identified as prior test evidence or a proposal. No saves, backups, owner directories or browser databases were inspected.

## Checkpoint and workspace

Audited checkout: `C:/Users/mxz/Desktop/Projects/ITank Prime/Video Game/ITank Arena/i-tank-prime-arena` (the active main checkout, not the old worktree path supplied in the environment).

- Branch: `main`.
- HEAD: `20003f8b7bca601e02d155b8430481e07c0f3845`.
- Local `origin/main` tracking ref matches HEAD. The owner's push confirmation is accepted; no fetch or network push verification was performed.
- Entry status: ` M project.godot`; untracked `assets/Rare Human Warrior (Boss).doc`, `character saves/`, `tests/__pycache__/`, `tmp/`. Names only were obtained from Git; protected contents were not enumerated/read.
- Index empty. No staged changes.
- `project.godot` has only the existing section-order change shown by its diff: `[physics]` moved below `[editor_plugins]`, with the same values. It remains untouched, SHA-256 `8398f110f77d7712eb19c283eb9f745c7123feab9557187778da412639ba5692`.
- Exit adds only `?? docs/architecture/TASK_46M_PRODUCTION_V3_INTEGRATION_AUDIT.md` to that entry status.

## 1. Current player-facing and persistence paths

| Boundary | Current source/functions | Finding |
|---|---|---|
| Launch | `project.godot` → `scenes/test_arena.tscn` → `scripts/ui/arena_combat_controller.gd::_ready()` | The controller immediately calls `_prepare_encounter_fixture()`. Default player selection is Guard; this is an authored fixture selector, not a multi-character browser. |
| Definition selection | Controller `_on_character_selector_pressed()`, `_prepare_encounter_candidate()`; `playable_character_admission.gd::audit()/profile_identity()/prepare_starter()` | Only Vaelis has the complete verified permanent starter. Guard admission explicitly fails `guard_permanent_starter_unverified`. NEW CHARACTER should initially mean another instance of the verified Vaelis preset, not a free-form creator or a fresh Guard. |
| Existing legacy profiles | Admission `profile_identity()`; controller `_admit_existing_profile()` / `_open_legacy_profile()` | Fixed `prod_vaelis_thorn` / namespace `normal`, and `dev_vaelis_thorn` / namespace `dev_normal`. Open Legacy DEV is existing-only. The retired DEV encounter selector must not be restored as character selection. |
| Desktop legacy load/save | `playable_character_persistence.gd::open()/open_verified_history()/publish_prepared()`; `character_persistence_coordinator.gd::commit()/reconcile()`; `character_save_storage.gd` | Generation-backed V2/V4/V5 files under `user://character_documents/<profile>`. This must remain separate from compact data. |
| Web legacy load/save | Controller `_use_browser_character_persistence()` / browser operation polling; `playable_browser_persistence.gd::open_browser()/confirm_creation()/publish_prepared()/reconcile()`; `character_browser_storage.gd` and `character_browser_store.js` | Existing production DB is `itank-prime-arena.character-profiles`, version 1. Its envelope parser accepts V2/V4/V5, not compact v3. Do not put v3 bytes into its generations or upgrade it merely to enable the new route. |
| Run choice | Controller `_offer_loaded_run_choice()`, `_resume_loaded_run()`, `_loaded_run_choice_is_current()` and abandon confirmation | Good presentation/confirmation pattern, but head rechecking is wired to legacy services/storage. Cannot invoke it unchanged for compact records. |
| Legacy manual files | `scripts/ui/character_backup_actions.gd`, `character_backup_files.gd`; `character_backup_task.gd`, `character_backup_reader.gd`, `character_backup_contract.gd`, `character_backup_restoration.gd` | SAVE CHARACTER generates the legacy archive; SAVE FILE downloads/writes it; SELECT SAVE FILE previews; confirmed restore rechecks destination history. Backup contract version 1 accepts character envelope 2/4/5 only. This is not compact snapshot file support. |
| Compact codec | `minimal_character_snapshot_v3.gd::validate()/encode()/decode()/validate_extension()` | One current snapshot, essential facts and bounded journal. Reconstructs exact essential IDs, validates original contract/receipts, chronology, items, policies and checkpoint. No general lifetime equipment transcript. |
| Compact gameplay owner | Existing coordinator `admit_minimal_snapshot_v3()`, temporary requests, prepare/new-run/fixed-credit/publish APIs → `minimal_character_transactions.gd` | Reuses original gameplay services and authorization. Admission is currently fenced to OS-cache `minimal46c2_…`; runtime hardcodes the verified Vaelis definition. It is not a generic character-creation engine. |
| Compact Windows | `minimal_v3_windows_storage.gd::load_current()/publish()/recover()` + `tools/windows/safe_head_replace.c` | Exact head/current/replica checks and native replacement exist, but roots and executable locations are explicitly test-only. |
| Compact Edge | `minimal_v3_browser_storage.gd`, `minimal_v3_browser_store.js` | Exact head CAS, Web Locks, atomic head/current/replica row, cold readback and exact repair exist. DB names are restricted to `itank-arena-disposable-v3-46j-…`; no enumeration operation exists. |
| Disposable playable route | `scenes/disposable_v3_arena.tscn`, `scripts/ui/disposable_v3_arena.gd`, `disposable_v3_creation.gd` | Good source for capture-safe actual player creation, scene binding, temporary command handles, async transition freeze, status/retry and NEW RUN. Slot is chosen through development arguments/query; both profile targets remain fixed authored IDs. |

## 2. Real definition binding versus fixture labels

The compact runtime uses an actual Vaelis source definition, loadout, progression policy, original profile hydration and original ArenaCombatSession. `minimal_character_transactions.gd::_open_runtime()` sets up the recovered wave and real movement callbacks; the scene-player factory readies the visible player before the movement/gate binding. NEW RUN obtains original authorization, allocates the new run once, creates a new visible player and retains the same character epoch.

This is implemented behavior, not a placeholder for a new combat engine. It can be reused. However, the production adoption path must not call the old `_present_loaded_session()` after gate binding: it configures/restores the external movement model again. Reuse the safe `_make_test_player()` / `_adopt_test_runtime()` sequence instead, with production labels.

`Vaelis Thorn` is the supported authored preset. `Eligible DEV`, `DISPOSABLE V3`, test-slot text and the inherited `Verified Combat Fixture` title are presentation labels, not additional character classes or permission checks. Production selection should say, for example, `Vaelis Thorn — <instance suffix>` and show namespace/policy separately. A shortened suffix is display-only; full identity must be used internally. DEV visibility and XP selection must never select another instance.

## 3. Important identity limitation and smallest compatible solution

**Verified:** `PlayableCharacterAdmission.profile_identity()` computes a fixed profile ID from definition plus namespace. `minimal_character_snapshot_v3.gd::_shape()` requires that exact ID; its current character, lineage, receipts and ownership also bind it. Changing only a UI label, directory, or `current.character_id` to a UUID is not legitimate unique-profile support. The latter rejects validation. Do not weaken `_shape()` or rewrite historical receipts to make it work.

**Verified:** v3 already has a required epoch, and `validate_extension()` requires identical epoch/source/lineage across commits. Lifetime evidence bindings include epoch. NEW RUN preserves epoch. Current creation derives a fresh epoch from original newly allocated run/request facts; original run allocation uses cryptographic randomness. This is suitable existing information for character-instance separation, subject to the tests below.

**Recommended owner decision:** define the selectable compact character instance as the full tuple `(namespace, authored profile ID, immutable epoch)`. Keep `current.character_id` as the existing authored profile/receipt binding; do not pretend it is now globally unique. The storage locator and immutable selected descriptor must bind the full tuple, source and rules. Two new NORMAL characters then retain different epochs and separate physical records even though both use the same Vaelis preset. No body-format change is proposed.

This is a new application-level selection policy, not a claim it is already implemented. Cold read must reject a substituted epoch at a valid locator, not merely validate some character with the same authored profile. Save, retry, callback, lock and readback must remain attached to the captured descriptor. Do not make an epoch from a display name or regenerate it on reload/NEW RUN.

**Stop condition:** if the owner requires unique values inside `current.character_id` itself, or an existing source rule prevents separate epoch instances of the same preset, the current unchanged codec is insufficient. Stop for explicit identity/version approval rather than silently changing v3 semantics. This audit does not authorize such a revision.

## 4. Minimal normal-game experience

One Character menu/selection dialog in the current NORMAL scene, no separate DEV game mode:

1. **NEW CHARACTER:** one verified Vaelis preset initially; explicit creation confirmation; allocate a fresh instance and genuinely empty destination. No automatic creation from LOAD failure. Keep gameplay unavailable until the first compact head is independently read back.
2. **LOAD CHARACTER:** list compact instances with distinguishable identity, namespace, level/checkpoint summary and availability. Listing summaries are hints, not admission authority. Select one, cold-validate its current exact head/replica, pin the full identity, then offer run choice. Do not fully hydrate every character on every menu open.
3. **RESUME RUN:** use that selected compact checkpoint as-is. No new award, resource refill or policy default applied on resume.
4. **NEW RUN:** existing confirmed coordinator operation, retaining permanent progression/items and epoch. Bind its original new run ID and allowed policy. Existing NORMAL/DEV reward and Refresh authorization remains unchanged; an instance/overlay/XP switch is never authorization to become DEV.
5. **SAVE:** coordinator-owned checkpoint of the admitted instance. Label checkpoint eligibility honestly; no fabricated arbitrary mid-combat checkpoint. Disable switching/creation while pending or uncertain. Preserve exact bytes for retry; do not acknowledge a file operation before readback.

Start-up must present this choice before automatically admitting/creating a NORMAL persistent character. TEST fixture selection remains available through its current explicit path, with no rewards. Compact and legacy routes must have explicit dispatch before the ordinary legacy factory can run. A load/cancel/error leaves the previous admitted instance intact; no implicit profile fallback.

## 5. Coexistence, discovery and storage promotion

### Legacy preservation

Leave `user://character_documents`, the existing Web DB, legacy profile IDs, file readers and receipts unchanged. Keep the existing legacy entry points visibly labelled as legacy. Known fixed legacy identities can appear in a separate section/action; do not scan owner storage during implementation tests. Unsupported records show `Legacy — unavailable for compact v3 loading`; this does not claim corruption or delete their original route.

No automatic conversion or promotion of disposable slots. No fabrication of missing historical irreversible-use IDs. The previously reported 233-generation v3 conversion limitation remains relevant; it is not a reason to mark an existing owner character fresh.

### Discovery and new storage

Production roots must be separate from both legacy and test roots. Proposed Windows root: `user://compact_v3_characters/<namespace>/<instance-key>/` (exact resolved path approval required). Browser: separate application-owned compact DB namespace, with no production legacy DB upgrade. Prefer one database per compact instance to preserve the existing transport's fixed authored-profile row and per-database lock boundaries, plus a small advisory listing catalog. No complete history archives or second wallet.

Existing JS uses `characters` keyed by `profile`, and `pair()` requires the head profile to equal that key. Putting two same-preset characters in the same existing DB would overwrite/contend on the same key; it is not supported unchanged. A per-instance database avoids silently changing that binding. The catalog is only discovery metadata, never progression authority. Register creation intent before publication, list incomplete intent truthfully, and validate the actual selected head for availability/acknowledgement. Catalog failure must not trigger overwrite or fresh creation. Do not claim a cross-database transaction exists; creation acknowledgement comes from the character store. Missing/corrupt catalog handling must be tested and must not silently lose the only discovery path to acknowledged data.

The proposed catalog is a small integration aid, not a new save architecture. Its exact implementation is missing today. If reliable discovery requires more than a bounded catalog/list operation, stop rather than introduce a large indexing/recovery framework.

### Windows helper: real launch blocker

`minimal_v3_windows_storage.gd` requires a flat OS-cache `minimal46i1_…` directory and a hash-verified TEMP `arena46i1_…/safe_head_replace.exe`. The C helper independently enforces the LocalAppData test prefix. The aggregate also rejects non-test roots. Merely passing a production path or copying the EXE does not work.

Promote these boundaries together using exact app-owned root allowlists and a packaged, source-built helper at an approved application path. Keep disposable fences, first-publication handling, same-volume native replacement, exact readback and uncertain-outcome behavior. Never use Godot remove/rename as a fallback. The reviewed primitive does not establish hardware power-loss durability. Source/build tooling is present, but binary packaging/discovery and actual installed-release verification are missing. A TEMP executable is not a production dependency.

### Browser: real launch blocker

Both GDScript and JS independently require disposable names. Add explicit application-owned production configuration, never arbitrary DB names from URLs/imported documents. Keep test-only fault controls unavailable on the production route. Preserve Web Lock/CAS, transaction abort handling, head/replica validation and readback. Browser storage unavailability, origin changes, quota and eviction must be explicit; the selection UI must not call them a missing/new character.

## 6. Readiness versus later enhancements

| Item | Classification |
|---|---|
| Unique instance binding and at least two independently selectable NORMAL characters | Launch blocker; absent today |
| Source actor/movement factory/gate sequence | Implemented; reuse without redesign |
| New production root/DB policy, discovery, exact selected-epoch checks | Launch blocker |
| Helper distribution and approved native roots | Windows launch blocker |
| NORMAL scene admission/save/reload dispatch and pending-selection locking | Launch blocker |
| Exact same-head repair, source duplicate prevention, atomic readback | Existing verified disposable implementations; production-path regression still required |
| Missing/conflicting head, both copies damaged, stale lock | Must remain explicit failure, not older-state fallback; automatic stale-lock recovery is not required for this pass |
| Defeat/retry UI | Must clearly permit safe reload/recovery or explain blocked state; do not use legacy retry code on compact data |
| Portable v3 SAVE FILE/export/import/occupied restore | Not implemented in the production file controls; defer only if explicitly labelled unavailable. Do not claim older compact V6/W portable prototypes are v3 support |
| Arbitrary character builder, additional verified presets, rename/delete, custom art | Future enhancements, not required |
| Legacy conversion, archive repair, networking, anti-tamper research, further save redesign | Excluded |

For a limited production integration, automatic checkpoint SAVE/load can ship first only with an explicit `Portable backups unavailable for this format` state and owner agreement. If portable backups are mandatory before exposing characters to real progression, that becomes a launch requirement, not something to hide behind a working SAVE button.

Fresh current-source characters do not qualify for the historical one-time EXPC grant (`character_expc_credit.gd` checks a fixed profile, namespace and historical baseline). Do not expose it simply because a new instance has a DEV namespace. Existing fixed-credit validation and legacy maintenance behavior must remain unchanged.

## 7. ONE proposed bounded implementation pass

**Implement a selected-instance NORMAL bootstrap, catalog and production routing using the existing v3 owner; leave release activation gated until its focused acceptance passes.** No new codec, wallet or coordinator.

Exact proposed production file scope (not edits authorized by this audit):

- `scenes/test_arena.tscn`: attach the selected-instance bootstrap to the existing NORMAL scene without editing `project.godot`.
- New `scripts/ui/compact_v3_character_selection.gd` (+ UID): small preset NEW/LOAD list and immutable selection/admission request; inherit/reuse the existing Arena controls. Do not duplicate combat methods.
- New `scripts/rewards/compact_v3_character_catalog.gd` (+ UID), and a narrowly scoped browser catalog bridge if needed: instance discovery, registered creation intent, locator/identity binding. No progression state authority.
- `scripts/ui/disposable_v3_arena.gd`: make the existing source-safe player/adoption/status/transition integration reusable through explicit trusted route configuration; retain disposable defaults and #46K-1 visibility/input behavior. No wholesale controller rewrite.
- `scripts/ui/arena_combat_controller.gd`: minimal bootstrap/run-choice and backup-availability dispatch hooks where inheritance cannot safely reuse the current path; legacy behavior remains the default outside selected compact admission.
- `scripts/rewards/disposable_v3_creation.gd`: only the minimum reusable fresh source genesis/location configuration, preserving original authorization and no legacy publication. No arbitrary custom-stat input.
- `scripts/rewards/minimal_character_transactions.gd`: explicit approved production context/root and selected-instance binding; preserve the same owner, chronology, issued handles and acknowledgement logic.
- `scripts/rewards/minimal_v3_windows_storage.gd`: explicit production root/helper configuration and expected instance binding, retaining the existing protocol/replacement/readback behavior.
- `scripts/rewards/minimal_v3_browser_storage.gd` and `minimal_v3_browser_store.js`: approved per-instance production namespace, matching selected-instance/cold-load checks and discovery integration; no legacy DB upgrade.
- `tools/windows/safe_head_replace.c` and `build_safe_head_replace.py`: approved exact production-root mode and packaged artifact output/verification. No shell dependency, engine patch or remove-then-move fallback.

Reuse **unchanged**: `minimal_character_snapshot_v3.gd` and old codecs; `character_persistence_coordinator.gd` authority/delegation APIs; `character_capture_gate.gd`; `temporary_character_requests.gd`; original progression/receipt/credit/item validators and simulation; legacy storage/readers/backups. If any of these must change semantically, stop and report the specific incompatibility. A trivial existing-wrapper parameter forward should be separately identified rather than disguised as unchanged.

Work in test-first checkpoints within this single pass: (1) two-instance identity/substitution tests, (2) explicit storage promotion/discovery/helper tests, (3) normal scene menu/admission/run/save hookup, (4) actual Windows/Edge controls. Do not schedule another speculative architecture phase or enable a partial route just because the first stage passes.

## 8. Focused tests and owner acceptance

Use disposable app-owned test roots and isolated Edge release-WASM only:

- Create A and B from the same preset and namespace; different immutable epochs/locators; unchanged verified initial source grants; empty destination CAS. Distinguish real profile from display name.
- List/select A, play/purchase/consume, save/readback, select B, prove all A/B XP, inventory, checkpoint, RNG and policy isolation. Substitute valid B bytes at A's locator: reject before admission/mutation. Wrong namespace/source/epoch and duplicate creation IDs reject.
- Selection is captured before async work. Double-click, cancel, stale response, source/head change, competing tab and pending/uncertain save cannot switch the target or publish into another instance. Exact retry uses the same bytes and locator.
- Exit/restart/resume; NEXT WAVE; confirmed NEW RUN keeps epoch/permanent evidence, generates the original new run ID, and retains authorized per-run XP. DEV overlay and NORMAL ×10 do not grant DEV Refresh or historical EXPC credit permission.
- Full source-state/event/RNG comparison and existing five-attribute/END-WIS chronology tests; journal eviction and irreversible item/credit replay protection. No generic history archive growth.
- Native packaged helper available/missing/wrong hash, installed production-shaped root, first/replace/locked writes, unknown acknowledgement, exact replica repair, missing/conflicting head, both copies damaged. No older recovery fallback or stale-lock deletion.
- Browser first creation/catalog intent, interrupted registration/publication, incomplete/corrupt catalog and reload, unavailability/quota, atomic CAS, lost response, competing tabs and same-preset separate database locks. Legacy DB untouched.
- Main-scene character menu, WASD/attacks, inventory, save/error status at 1280×900 and 1664×935. Legacy reader/selection and TEST no-reward controls remain unchanged. Portable compact file controls clearly unavailable if deferred.

Reuse the unchanged strict #46J and source oracles. Prior reports record #46J 213 actual Edge checks and #46K-1 204 controls at each Windows/Edge resolution; these are **previous reported evidence**, not tests run by this audit or proof of production multi-character readiness. No new regression, benchmark, export or browser session was run here.

Owner manual acceptance after the implementation: create two clearly distinguishable characters; earn/save on A; load B and confirm isolation; restart/load/resume A; NEXT WAVE and confirmed NEW RUN; inspect policy lock; exercise a save failure/retry; verify legacy entries remain separate; verify unsupported portable file operations are honestly labelled. Never test by editing owner storage.

## 9. Decisions and hard stops

Approve before implementation:

1. **Instance identity:** use the existing namespace/profile/epoch tuple while keeping the fixed authored `character_id`, and offer only the verified Vaelis preset initially. If unique `current.character_id` values are required, stop for a narrowly approved compatibility/version change.
2. **Production locations/helper:** separate new compact roots/DBs and package the reviewed helper rather than depend on TEMP. Neither old data nor disposable slots are automatically adopted.
3. **First-pass backup scope:** automatic compact SAVE/load with explicit portable-backup unavailability, or require portable backup support before any production activation. This recommendation prefers the smaller explicit-unavailable first pass.

Hard stops: inability to bind selected instance through source authorization; required codec/receipt mutation; ambiguous actor checkpoint; a used/missing head treated as virgin; helper promotion weakening path safety; discovery failure hiding acknowledged data; any recovery choosing an older character; pending callbacks switching identity; need to modify existing owner data. Preserve working legacy paths and report the exact blocker instead of broadening scope.

**GO for the single bounded integration pass above once these choices are approved. NO-GO for enabling the unchanged disposable implementation in production: unique instance selection/discovery, production storage fences/helper deployment and normal-scene lifecycle dispatch are still missing.**
