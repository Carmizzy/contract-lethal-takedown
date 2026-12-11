# Contract Menus Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking.

**Goal:** Deliver a runnable v0.01 Start Menu -> Main Menu with reconstructed environments and Xbox controls.

**Architecture:** A Node3D scene owns the exterior, interior, and moving camera. A separate state controller drives input and a terminal UI rendered onto the workstation screen. Locally authored assets and reduced-resolution rendering establish the pixel style.

**Tech Stack:** Godot 4.7.2, GDScript, local procedural geometry/textures/audio; no external dependencies.

**Spec:** ../specs/2026-10-07-contract-menus-design.md

## Global Constraints

- Project destination: `Contract-v0.01` within the current B-Maps workspace; preserve existing stage images.
- Use a 1280x720 logical canvas, 16:9, with letterboxing at other aspect ratios.
- Build only Start Menu -> Main Menu; no fight or pause implementation.
- Options: Single-player, Multiplayer, Characters, Options, Credits, Exit.
- First five options display Coming soon; Exit closes to desktop.
- Xbox Start advances only from the start screen. D-pad/left stick navigate, A selects, B dismisses.
- Keyboard arrows/WASD, Enter/Space, mouse supplement controller input. Escape only dismisses Coming soon.
- One second of locally synthesized generic typing audio when the terminal activates.
- Only Exit or Alt+F4 quits; ignore window X requests.

## Review Focus

- Repeated Start during travel cannot start another transition (Task 1).
- Held/noisy stick input navigates predictably without uncontrollable repeats (Task 3).
- Coming soon dismissal preserves selection and prevents accidental activation (Task 3).
- Resize to non-16:9 keeps terminal text readable and the image letterboxed (Task 4).
- Window X and Alt+F4 remain distinguishable on Windows (Task 3/4).

### Task 1: Project and state flow

**Files:** Create `Contract-v0.01/project.godot`, `scenes/main.tscn`, `scripts/menu_flow.gd`, `tests/menu_flow_test.gd`.

**Interfaces:** `MenuFlow` exposes enum `State { START, TRANSITION, MAIN, COMING_SOON }`, `state`, `selected_index`, signal `state_changed(state)`, and methods `advance()`, `finish_transition()`, `navigate(direction: int)`, `select_current()`, `dismiss()`. Selection emits `exit_requested` for index 5.

- [ ] Write state tests: initial START; advance twice stays TRANSITION; finish becomes MAIN; navigation wraps 0 -> 5 -> 0; selecting indices 0..4 enters COMING_SOON; dismiss restores MAIN and selection; selecting index 5 emits exit_requested.
- [ ] Run `Godot.exe --headless --path <project> --script res://tests/menu_flow_test.gd`; confirm failure before implementation.
- [ ] Implement MenuFlow and bootstrap scene; configure the logical canvas, stretch/aspect rules, compatibility renderer, and automatic close handling disabled.
- [ ] Run the state tests; require exit code 0 and explicit PASS output.

### Task 2: Reconstructed world and camera

**Files:** Create `scripts/world_builder.gd`, `scripts/main.gd`, `scripts/pixel_assets.gd`, `scripts/typing_audio.gd`.

**Interfaces:** `WorldBuilder.build(parent: Node3D) -> Dictionary` returns `camera`, `start_transform`, `door_transform`, `terminal_transform`, and `screen_mesh`. `PixelAssets` supplies locally authored texture/material helpers. `TypingAudio.create_stream() -> AudioStreamWAV` supplies exactly one second of PCM audio. Main consumes MenuFlow's state_changed signal.

- [ ] Build exterior: forest silhouettes, moon, tower, fencing, vehicles, crates, communications mast, floodlights, command-center facade.
- [ ] Build interior: workstation, monitor, keyboard, chair, evidence crates, surveillance screens, wall map, cables, window view of exterior.
- [ ] Author pixel textures and title graphics locally; use nearest filtering and reduced-resolution world rendering with readable interface text.
- [ ] Animate camera from exterior through entrance to workstation on TRANSITION; call finish_transition once on completion.
- [ ] Generate one-second typing stream and play once at terminal activation.
- [ ] Run headless import and a bounded scene startup; require no parse/runtime errors. Inspect exterior and interior captures for reference composition and verify camera travel in runtime.

### Task 3: Terminal and controls

**Files:** Create `scripts/terminal_ui.gd`, `scripts/menu_input.gd`, `tests/input_test.gd`; update `scripts/main.gd` and `project.godot`.

**Interfaces:** `TerminalUI.set_selection(index: int)`, `show_placeholder(option: String)`, `hide_placeholder()` consume flow state. MenuInput delivers navigation/confirm/dismiss/start actions to MenuFlow, with stick deadzone 0.5, initial repeat delay 0.35 seconds and repeat interval 0.12 seconds. UI mouse signals use the same flow methods.

- [ ] Write input tests for a held stick, deadzone noise, modal dismissal, and Start outside START; confirm expected navigation count and preserved selection.
- [ ] Build computer-screen UI with exact option names, red highlight, title, version, and Coming soon display.
- [ ] Map Xbox, keyboard, and mouse to the same state flow; prevent navigation/selection during travel or placeholder display.
- [ ] Ignore window close notification; quit only through exit_requested or explicit Alt+F4 key input.
- [ ] Run state/input tests and runtime-check all six options, dismissal, repeat behavior, and close handling. Record physical-controller checks separately if no controller is available.

### Task 4: Visual verification and handoff

**Files:** Create `Contract-v0.01/README.md`; save verification captures/results under `Contract-v0.01/verification/`.

- [ ] Run Godot headless editor import, state/input tests, and scene startup once against the final project.
- [ ] Inspect start and terminal views at 1280x720; verify title, prompt, options, highlight, and version placement.
- [ ] Resize runtime to a non-16:9 aspect ratio and verify letterboxing; check transition duration and one-second typing playback.
- [ ] Check window X is ignored, Escape does not quit, and Alt+F4/Exit close; disclose any checks unavailable through this environment.
- [ ] Document launch instructions, controls, scope, asset provenance, and actual verification results. Do not claim unperformed visual or physical-controller verification.

## Execution and repository notes

Recommend native execution: four closely connected tasks share a small state interface and remain easy to inspect together. A fresh reviewer checks the final implementation. This workspace currently has no Git repository, so do not initialize one or create commits solely for this plan; retain the design and plan as ordinary files.
