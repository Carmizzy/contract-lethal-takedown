# 16-bit Overhaul Implementation Plan

> For agentic workers: use superpowers:executing-plans task by task. User has explicitly authorized autonomous execution; no new approval gate or agent delegation is needed.

**Goal:** Replace all live presentation with original pixel art and readable animated fighters, retaining the playable prototype.

**Architecture:** Shared pixel text and raster helpers create cached native-size frames and scenery. Existing menu/session/combat controllers retain their contracts. Main's 3D camera projection becomes a 2D terminal rectangle with a tweened opening.

**Tech Stack:** Godot 4.7.2 GDScript, Image/ImageTexture and CanvasItem rendering, nearest filtering, existing local scripts and assets.

**Spec:** ../specs/2026-10-08-16-bit-overhaul.md

## Global constraints

1280x720 logical canvas with keep-aspect scaling. Scenery uses a 320x180 pixel grid. Physics and input remain in existing world units. Meter starts at 1, caps at 3, preserves values per round. First to three wins. Preserve the existing controller profile and original references. No new paid assets or dependencies.

## Review focus

Fast attack frames must visibly differ from idle; interrupted attacks must return to appropriate defense/hit pose. Mirrored poses must share floor anchors. New terminal mouse positions must remain correct under letterboxing. Controls remains usable while paused. Stage previews must depict the actual pixel stage rather than the old detailed concept.

### Task 1: Animated pixel fighter

Files: new fighters/irwin/pixel_frames.gd, replace fighter_visual.gd, modify irwin.gd defense cues, new tests/pixel_animation_test.gd and pixel capture fixture.
Interface: pixel_frames.frame(family:String, index:int)->Texture2D; fighter_visual.animation_sample()->Dictionary of family/frame. Frames are cached and generated with a 96x96 raster rig. Existing catalog selects knife/kick/elbow/knee/projectile/didgeridoo families. Startup, active and recovery select distinct quantized keyframes.

- [x] Write and observe a failing test for distinct live Stab, Front Kick and recovery frames.
- [x] Implement raster helpers, rig, timing selection and defense cues.
- [x] Verify animation test and existing fighter/meter/physics tests.

### Task 2: Pixel scenery and terminal

Files: new scripts/retro_scenery.gd and retro_theme.gd, modify main.gd and motel_fight.gd. Retire live world_builder/motel_world usage without deleting archived sources.
Interface: retro_scenery.mode is outpost or motel; terminal_blend controls opening. retro_theme.text(canvas,value,position,size,color) and measure(value,size) provide original bitmap glyphs. Main.TERMINAL_RECT converts pointer positions to terminal's 640x360 coordinates.

- [x] Update integration/resize tests for the new observable terminal transition and pointer rectangle; observe failure.
- [x] Implement pixel outpost, motel, opening tween and terminal pointer conversion.
- [x] Verify whole session flow, enabled bot attacks, pause and round-reset behavior.

### Task 3: Unified menus, HUD and effects

Files: character_select_ui.gd, stage_select_ui.gd, start_ui.gd, terminal_ui.gd, controls_ui.gd, fight_hud.gd, projectile.gd.
Replace high-resolution character images with the shared pixel frames. Stage preview uses the same motel raster as live scenery. Apply bitmap text, stepped borders, clear menu selectors, pixel meters and circles. Retain hit regions and navigation contracts.

- [x] Run menu/selection/Controls tests after each integration.
- [x] Capture every screen, pose families, actual attacks, pause/result and both window sizes.
- [x] Inspect captures and resolve clipping, alignment and readability issues.

### Task 4: Final verification and handoff

- [x] Run the full test runner with new animation coverage.
- [x] Document palette, generated assets, animation-family limits, verified input boundaries and backup/launcher paths.
- [x] Leave the updated launcher in its existing location, with a concise completed-build report and screenshots.

No Git repository exists; checkpoints are local backups and verification artifacts rather than commits.


Completed October 8, 2026. Evidence and practical limits: ../../../verification/retro-results.md. Final independent review found no important implementation defects; its stale map captures were refreshed before handoff.

