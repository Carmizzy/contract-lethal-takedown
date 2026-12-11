# 16-bit overhaul — October 8, 2026

Authorized by the user: "completely overhaul the current build and make it 16-bit", followed by Execute Order 66. The complete pre-overhaul project is preserved at `../../Build Backups/pre-16-bit-2026-10-08`, excluding generated engine cache. No Git repository exists; the backup and these artifacts are the checkpoints.

## Completed presentation

Original 320x180 pixel scenery replaces the live 3D outpost, workstation and Motel. Original 96x96 Irwin frames replace the single detailed stance in selection and fights. A native bitmap alphabet, geographic pixel map, matching stage preview, pixel projectiles, health bars, meters, round markers and overlays unify the presentation. The rig retains Irwin's hat, armband, vest, Bowie knife and one straight didgeridoo across his back.

The fighter renderer reads actual startup, active and recovery phases. It also shows movement, crouch/air variants, guard, Parry, hurt, throw release, armor and knockdown. A live move takes priority over lingering defense feedback. Round reset clears presentation timers. Related moves share eight-key pose families rather than 44 separately hand-drawn animation clips.

Menus, locked selections, P1 then bot selection, Motel, input remapping, hidden numeric health, Rookie cards, first-to-three rounds, Combo Breaker pushback, separate Parry and the user's exact three-unit meter rules remain functional. The application name and persisted controller-profile location are unchanged. Launch.cmd remains the entry point.

## Reproduced failures and corrections

Before correction, the four logical attack inputs resolved to Stab, Reaching Stab, Front Kick and Heavy Kick, but an enabled bot remained at 100 health: its immediate guard produced a perfect timed-block Combo Breaker against each basic attack. The diagnostic evidence is in attack_playtest_probe.log. The new bot-defense regression failed with that behavior, then passed after adding a 0.18-second observation delay. All four attacks now damage the enabled bot; an intentionally slower attack still permits delayed guarding.

The animation regression failed against the old stance-only renderer. It passed with distinct windup/contact/recovery textures and separate kick, crouch/air, defense, hurt and special poses. A separate successful-throw check exposed idle presentation after release; the short throw cue fixed that without changing throw damage or timing. Integration failed against the old 3D terminal projection, then passed with the 2D terminal rectangle.

## Verification evidence

Godot 4.7.2 Compatibility renderer, AMD Radeon RX 7600. The final full `run-tests.ps1` run passed all 23 suites after the last fighter-art adjustments. These cover session flow, USB/key remapping and profile persistence, enabled-bot attacks, animation phases, physics, 44 move definitions, cancels, throws/projectiles, exact meter costs/refill, round carryover, first-to-three matches, pause/rematch and teardown. Each suite's log is in this directory. A later Controls typography adjustment was followed by its targeted controller suite and refreshed GPU captures.

`render-retro.ps1` passed at 1280x720 and 1000x800. Updated captures cover Start, terminal, P1/CPU character selection, Stage Select, fight, knife, kick, pause, Controls and match result. The native sheet is retro-animation-sheet.png. Visual inspection checked map geography, readable text, floor anchors, mirrored fighters, stage preview consistency and final attack-frame bounds. The independent code reviewer found no important defect; its stale-map screenshot finding was resolved by refreshing the captures after the final map edit.

`retro_motion_capture-final.log` reports 64 GPU frames from live logical input polling and 28 distinct sampled poses. `retro-gameplay.gif` is assembled directly from those frames, demonstrating knife/kick animations in the actual Motel scene. This preview disables bot commands and spaces fighters apart to show poses clearly; enabled-bot damage has separate automated coverage.

`resize_test-final.log` and `character_resize_test-final.log` pass with a real 1000x800 GPU window and a 1280x720 logical 16:9 canvas. They verify terminal, locked-slot and Back targets by injecting logical-coordinate events. They do not verify actual OS pointer dispatch. `export_irwin_commands-final.log` confirms COMMANDS.md was regenerated from the live move catalog.

## Practical limits

Physical Xbox/FightBox hardware was not exercised during this run. The verified input path uses sampled logical actions and synthetic USB/button/axis events. Detailed bespoke animation for every named move, cinematic super choreography, sound design, advanced bot difficulty and competitive balance remain prototype work. This is 16-bit-inspired pixel art, not console hardware emulation.

Design and implementation records: ../docs/superpowers/specs/2026-10-08-16-bit-overhaul.md and ../docs/superpowers/plans/2026-10-08-16-bit-overhaul.md. Asset origin is recorded in ../assets/retro/provenance.md.

## Follow-up: getting-hit animation

Added eight hurt keys that jolt Irwin's head, torso, arms and knees back, then recover toward his stance. Frame selection follows the existing 0.25-second hitstun rather than the idle animation clock. Hitstop holds the impact key; each damaging hit restarts the reaction. Block, knockdown and KO priority are preserved. Combat damage, meter and timing are unchanged.

The new hurt_animation_test first failed because the old hurt keys all used the same pose, then passed with distinct impact/recoil/recovery, repeated-hit restart and block/KO/reset checks. The complete runner now passes all 24 suites. hurt-capture.log records 48 GPU frames with all eight sampled hurt keys across three damage events. hurt-reaction.gif is assembled from these actual scene captures; hit delivery in this preview is scripted through receive_hit, with bot attacks disabled. Visual inspection confirmed mirrored recoil and recovery on the right-side fighter.
