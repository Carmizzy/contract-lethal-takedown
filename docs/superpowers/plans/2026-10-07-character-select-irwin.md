# Character Select and Irwin Steve Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans for native execution, or superpowers:subagent-driven-development if the user selects that method. Track steps with checkboxes.

**Goal:** Integrate Single-player -> Character Select and deliver Irwin's reusable movement/combat scene, ready for the later playable stage.

**Architecture:** Extend the existing menu state controller with selection and confirmation states. A session object retains fighter identity; a separate CharacterBody2D scene owns movement, combat, hit/hurt areas, and presentation. Fighter commands and move definitions are independent of the future stage.

**Tech Stack:** Existing Godot 4.7.2 project, GDScript, local textures/sprite preparation and authored effects. No runtime dependencies.

**Spec:** ../specs/2026-10-07-character-select-irwin-design.md

## Global Constraints

- Work inside `Contract-v0.01`; preserve existing B-Maps artwork and previous menus.
- 1280x720 logical canvas, 16:9 letterboxing, established pixel style.
- Single-player opens Character Select; Irwin is selectable and three diamond slots are locked.
- Xbox D-pad/left stick navigate, A confirms, B goes back; keyboard/mouse equivalents work.
- Selection persists as `irwin_steve`; confirmation shows playable stage Coming soon.
- No user-facing playable stage or fight-pause menu in this step.
- Implement the supplied movement, defense/grab, and full named combat repertoire as reusable components.
- Combat numerical values and timing are configurable prototype data, not finalized balance.
- Keep existing Exit/Alt+F4 semantics and placeholder behavior for the other main options.
- Record asset provenance and distinguish limited-frame previews from production animation.

## Review Focus

- Held or noisy inputs across modal/back transitions do not change selection unexpectedly (Tasks 1/6).
- Simultaneous buttons recognize combined moves rather than firing a single move first (Tasks 3/4).
- Facing-relative directions and airborne/crouching variants resolve consistently (Tasks 3/4).
- Interrupted attacks, projectiles, armor, and grab targets cannot leave permanent lockout or stale references (Tasks 4/5).
- Character preview and mouse targeting remain readable/correct after resizing (Tasks 2/6).

### Task 1: Selection state and session

**Files:** Modify `scripts/menu_flow.gd`, `scripts/main.gd`, and existing menu tests. Create `scripts/game_session.gd`, `tests/character_select_test.gd`.

**Interfaces:** Session exposes `selected_character_id: StringName`. MenuFlow adds CHARACTER_SELECT and CHARACTER_NOTICE states, `character_index: int`, `navigate_character(direction: Vector2i)`, `confirm_character()`, and `back()`. Existing signals remain compatible; expose `character_selection_changed(index: int)` and `character_confirmed(id: StringName)`.

- [ ] Write a failing selection test: Single-player enters CHARACTER_SELECT; other main placeholders remain; grid navigation reaches four slots; locked confirmation never sets session identity; Irwin confirmation sets `irwin_steve`; notice dismissal returns to selection; B returns to MAIN with index 0; repeated confirm cannot duplicate actions.
- [ ] Run headless test with an explicit workspace log path; require a genuine behavior failure before implementing.
- [ ] Implement selection/session state and adapt previous tests that assumed Single-player was a placeholder.
- [ ] Run selection and existing state tests; require PASS and exit 0.

### Task 2: Selection screen and Irwin assets

**Files:** Create `scripts/character_select_ui.gd`, `assets/irwin/`, `assets/irwin/provenance.md`, and an asset manifest. Modify `scripts/main.gd`; create `tests/character_ui_test.gd`.

**Interfaces:** UI exposes `set_selection(index: int)`, `show_notice(text: String)`, `hide_notice()`, and slot hover/click/back signals. Manifest identifies portrait/stance frames, frame sizes, reference source, preparation method, and animation limitations.

- [ ] Prepare a usable Irwin portrait and stance from the inspected character reference, keeping source art readable and separated from sheet labels; use transparent authored/reconstructed assets where necessary. Never treat the entire concept sheet as an animation atlas.
- [ ] Build the blue tactical-map background, four diamond slots, cyan 1P highlight, three unnamed locked silhouettes, Irwin dossier, and confirm/back prompts.
- [ ] Connect keyboard, two-axis stick/D-pad, mouse, selection/session signals, and notice/back behavior. Use full-canvas UI hit regions independent of workstation ray projection.
- [ ] Verify hit regions for each diamond and back control; notices block underlying clicks; render and inspect normal/locked/confirmed views at both logical and resized dimensions.

### Task 3: Move catalog and buffered commands

**Files:** Create `fighters/irwin/move_catalog.gd`, `fighters/irwin/command_buffer.gd`, `fighters/irwin/fighter_input.gd`, and `tests/irwin_commands_test.gd`.

**Interfaces:** `MoveCatalog.resolve(buttons: int, direction: Vector2i, airborne: bool, facing: int, sequence: StringName) -> Dictionary` returns a named move definition or an empty dictionary. Definitions contain stable ID, display name, movement/animation/effect tags, startup/active/recovery duration, damage, knockback, resource cost, and hitbox size/offset. CommandBuffer exposes `push(direction: Vector2i, buttons: int, time: float)`, `consume(now: float, facing: int) -> Dictionary`, and `clear()`. FighterInput emits a common command dictionary for both controller and test input.

- [ ] Write failing table tests for all seven directional/ground-air attack groups (five moves each), five specials, two commands, Digeri-Doom, and Outback Fury.
- [ ] Implement exact names from the three attack sheets. Store prototype numerical values centrally with clear labels.
- [ ] Buffer directional sequences and short simultaneous-button windows; prioritize combined moves, killer/special commands, then normal attacks. Bound history length/time and consume a recognized command once.
- [ ] Verify mirrored facing, expired sequences, neutral/no input, simultaneous X+Y and A+B, held buttons, trigger edges, double taps, and command consumption. Require full table PASS.

### Task 4: Fighter movement, combat lifecycle, and defense

**Files:** Create `fighters/irwin/irwin.tscn`, `fighters/irwin/irwin.gd`, `fighters/irwin/fighter_visual.gd`, `fighters/irwin/combat_controller.gd`, and `tests/irwin_fighter_test.gd`.

**Interfaces:** Irwin exposes `apply_command(command: Dictionary)`, `receive_hit(hit: Dictionary) -> Dictionary`, `reset_fighter()`, and configurable movement parameters. CombatController exposes `start_move(definition: Dictionary) -> bool`, `tick(delta: float)`, `interrupt()`, `try_guard(hit: Dictionary) -> Dictionary`, and signals for active attack/effect/recovery. Visual presentation consumes facing and state/move IDs without owning combat behavior.

- [ ] Write failing simulation tests for idle/walk/crouch/jump, forward/back dash, super jump/slide, attack lockout and recovery, knockdown/recovery, and reset.
- [ ] Implement CharacterBody2D movement with facing-relative input and collision hooks; use automated floor fixtures solely in tests, not a playable stage.
- [ ] Implement attack phases and animation/state tags for the complete catalog; centralize provisional timings and physics values.
- [ ] Implement standing/low/air back-held block, timed fresh-back parry with one-section cost, LT armor costing two sections and absorbing one hit, hitstun and knockdown. Cap resources and reject attacks that cannot pay their cost.
- [ ] Verify insufficient resources, simultaneous hit/block timing, interrupted attacks, attack completion, repeated hit delivery, death/disabled safety if health reaches zero, and reset restoring a safe state.

### Task 5: Hit delivery, throws, projectiles, and effects

**Files:** Create `fighters/irwin/hitbox.gd`, `fighters/irwin/projectile.gd`, `fighters/irwin/grab_controller.gd`, authored effect presentation, and `tests/irwin_interactions_test.gd`.

**Interfaces:** Targets implement `receive_hit(hit: Dictionary) -> Dictionary` and grab eligibility callbacks. Hitbox tracks already-hit targets per attack and clears on deactivation. Projectile exposes `configure(owner: Node2D, move: Dictionary, facing: int)`, bounded lifetime, return behavior, and collision delivery. GrabController exposes `attempt(target: Node2D) -> bool`, `throw_target(direction: Vector2i)`, `escape()`, and `release()` with target/owner lifetime checks.

- [ ] Write failing target-fixture tests for one hit per activation, damage/knockback, missing/freed targets, no-target grabs, escape, directional throws, airborne grab eligibility, projectile expiry/return, and cleanup on interruption.
- [ ] Connect melee areas and projectile/effect spawning to active combat phases. Implement throwing/returning knives, short-lived flame and soundwave areas, and named special movement effects.
- [ ] Implement RT grab and escape, left/right Shoulder Throw, down Ground Pound, up Air Toss, and eligible airborne Air Grab. Release both parties safely on reset, invalidation, or interruption.
- [ ] Verify no friendly self-hit, duplicate-hit suppression, one-hit armor, resource costs for Outback Fury/Digeri-Doom, and transient-node cleanup. Require interaction-suite PASS.

### Task 6: Integration review and handoff

**Files:** Update README and verification results; add character-select captures and fighter integration guide under `verification/` and `fighters/irwin/README.md`.

- [ ] Run headless import and all existing/new suites against the final project. Check logs for script/runtime errors rather than relying on the process exit code alone.
- [ ] GPU-render Character Select and representative fighter poses; verify modal/back behavior, locked slots, readable dossier, and 1000x800 aspect/mouse targeting.
- [ ] Dispatch one fresh read-only final reviewer under the chosen native method; fix material findings once with regression tests observed RED -> GREEN and rerun affected/full suites.
- [ ] Document the later stage's integration contract: spawn Irwin scene, supply world collisions/targets/camera, bind fighter input only during fights, and use session identity. List limited animations and unperformed physical-controller/OS checks.
- [ ] Preserve project, plan, ledger, test outputs, and captures; no Git initialization or external publishing.

## Execution recommendation

Recommend native execution in this chat, followed by one independent final review. The six tasks share the menu/session and fighter command contracts; implementing them together keeps those interfaces consistent. No subagent implementation is required. Reference images do not define final frame data, so balance and animation polish remain explicitly provisional even when the full named move catalog is implemented.
