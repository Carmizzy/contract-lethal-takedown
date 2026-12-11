# Contract: Lethal Takedown — v0.01, 16-bit edition

Double-click Launch.cmd to play. Exit an already running build first, then relaunch to load the latest files. To edit, import project.godot in C:\Users\pwkmi\Desktop\Godot.exe and press F5. The project uses Godot 4.7.2 with the Compatibility renderer. Its assets are included for offline play.

## First gameplay test

Press Start → Single-player → choose Irwin Steve for Player 1 → choose Irwin Steve for the versus bot → Stage Select → Motel. The other three character slots and the second stage slot are locked. Locked selections show a notice and preserve the current selection phase. Back returns through these menus in reverse order.

Motel matches are first to three round wins. Each side has three hollow green circles, filled as that fighter wins rounds. After a brief round announcement both fighters return to 100 internal health and their starting positions for the next countdown. Timeout awards the healthier fighter a round; tied health or double knockout awards neither side and restarts the round. The third win ends the match. Pause or the match-result menu offers Rematch, Stage Select, and Main Menu. Rematch clears round wins and resets fighters, projectiles, the shared resource, positions, and the timer. Returning to Stage Select preserves both character choices.

The HUD shows health bars without numeric HP, separate Rookie title-card placeholders, and one blue three-section gauge per fighter. Meter starts at 1, caps at 3, and carries independently between rounds. Each visual section is one actual unit. Rematch starts a new match at 1 meter for both fighters. Values remain hidden; the gameplay control footer is removed.

Combo Breaker automatically activates on a timed block when at least 1 meter is available and spends 1. It interrupts the attack, clears the attacker's outstanding effects, and pushes the attacker away without damage or refill. Without enough meter it becomes a normal block. A separate LB/H Parry timed to an incoming attack restores 0.10 and costs no meter. LT Super Armor requires/spends 2; LT+RT Outback Fury requires/spends 3. The existing full-gauge Digeri-Doom attack also uses the new maximum of 3. Landing a damaging hit restores 0.10, with each further hit in the same combo increasing that award by 0.01. Recovery or a defended hit breaks the bonus sequence. Each normal block adds 0.025; each damaging hit received adds 0.07. All refill amounts cap at 3, and blocked, Combo Breaker, or armored attacks do not earn the attack-hit bonus.

## Controls

| Action | Xbox | Keyboard / mouse |
| --- | --- | --- |
| Advance from Press Start | Start or A | Enter, Space, or left click |
| Navigate menus | D-pad or left stick | Arrows/WASD; hover slots/rows |
| Confirm | A | Enter, Space, or click |
| Back / dismiss locked notice | B | Escape; click notice to dismiss |
| Move / crouch / jump in fight | D-pad or left stick | Arrows or WASD |
| Light / medium knife / kick / heavy kick | X / Y / A / B | J / K / U / I |
| Combined heavy | X+Y or RB | J+K |
| Grab / escape grab | RT | F |
| Armor | LT | G |
| Combo Breaker | Fresh back input at an incoming hit; costs 1 | Fresh back input at an incoming hit; costs 1 |
| Parry | Press LB at an incoming hit | Press H at an incoming hit |
| Guard | Hold back; down-back for low guard | Hold away from opponent; down-back for low guard |
| Pause / resume fight | Start | Escape |
| Resume paused fight / return to stages after result | B | Escape |
| Close | Main Menu → Exit | Main Menu → Exit or Alt+F4 |
| Configure controls | Options → Controls; pause → Controls | F1 or Options → Controls |

Start is ignored in selection menus. The window X close request remains ignored. In menus the stick uses a 0.5 engagement threshold, 0.3 release threshold, 0.35-second initial repeat delay, and 0.12-second repeat interval; release it after a locked notice before navigating again. See fighters/irwin/COMMANDS.md for all 44 prototype attacks, motion inputs, and cancel rules.

The Main Menu options are Single-player, Multiplayer, Characters, Options, Credits, Exit. Options opens Controls; Multiplayer, Characters, and Credits still show Coming soon.

## USB FightBox setup

Connect the FightBox in PC game-controller mode. Open Options → Controls, or press F1. If several controllers are connected, click the device bar to choose one. Select an action, release the selection button, then press the FightBox button to assign it. Repeat for movement, attacks, Grab, Super Armor, Parry, Pause, and menu controls. Save with the mouse, F2, or the assigned Pause button. Back discards unsaved edits. Escape and Enter remain available for menu recovery.

Grab and Super Armor can use ordinary digital buttons; pressing both together performs the existing LT+RT super. Combined heavy has its own optional button. Opposing movement buttons cancel to neutral on both axes. Keyboard controls can also be reassigned. Controller profiles are saved by device GUID in the game's user-data file `controller-bindings.json` and restored on launch. Controls pauses a live fight; closing it preserves a pause that was already open. Physical FightBox behavior still needs testing on the user's hardware.

## Presentation and current limits

The logical canvas is 1280x720 with 16:9 letterboxing. All live presentation now uses original pixel art: 320x180 outpost, workstation and Motel backgrounds, 96x96 fighter frames, a locally authored bitmap alphabet, pixel projectiles and a raster geographic map. Nearest filtering keeps edges crisp. The opening fades from the Black Pine outpost into its computer terminal over 3.8 seconds. Character Select and Stage Select retain the blue grid/world-map theme, rectangular roster, green Hunters/red Targets headings, gray full-body preview panel, and cyan Player 1/amber CPU selectors. The style is inspired by 16-bit games; it does not emulate console hardware.

Motel's pixel facade, office, cars and parking lot follow the established fighter placement. Stage Select previews the same background used in the fight. Irwin retains his hat, vest, armband, Bowie knife and one straight didgeridoo across his back. Cached pose families animate idle, walking, crouching, jumping, attacks, throws, defense, hurt and knockdown. Combat startup, contact and recovery select different frames, with crouching and airborne variants. Related moves share animation families; the 44 named attacks do not each have a separately hand-drawn clip. Cinematic choreography, bot difficulty, sound design and combat balance remain provisional.

The reported attacks-always-block issue was reproduced with the bot enabled: its immediate guard triggered a perfect Combo Breaker against every basic attack. It now observes startup and waits 0.18 seconds before guarding. All four basic attack inputs damage the enabled bot in regression testing. USB/Xbox bindings are retained; physical device behavior still needs hardware playtesting.

## Source and provenance

The Jarvis Packet menu, Irwin, and Motel references were inspected. Original reference files remain untouched. The current pixel frames, backgrounds, font and effects are authored locally in GDScript; see assets/retro/provenance.md. Natural Earth's public-domain land geometry is vendored in assets/ui/ and rasterized locally for the geographic map; see assets/ui/provenance.md. Earlier generated derivatives and retired 3D builders remain on disk for reference, with their historical provenance intact. Playable locations are called stages; geographic world map terminology and existing source paths retain their meanings.

The pre-overhaul project is preserved in `../Build Backups/pre-16-bit-2026-10-08`, excluding generated Godot cache. Launch.cmd remains in its original location. The application name and controller-profile storage are unchanged.

## Verification

verification/run-tests.ps1 runs 24 headless suites covering menus, selection/session flow, actual fight integration, physics, combat, exact meter costs/refill and combo progression, Combo Breaker pushback, USB button/axis remapping, saved profiles, round carryover, enabled-bot damage, live attack and impact/recoil/recovery animation phases, pause, first-to-three matches, rematches and teardown. verification/render-retro.ps1 captures all live screens, attack poses and the native animation sheet at 1280x720 and 1000x800 using Godot's GPU renderer. tests/retro_motion_capture.gd records 64 live-input gameplay frames; verification/make-motion-preview.py assembles them into retro-gameplay.gif.

See verification/retro-results.md for the overhaul evidence and limitations. The resize tests inject logical canvas mouse events; physical OS pointer dispatch and actual controller hardware are not covered. Earlier controller, meter, HUD and stage milestone reports remain in verification/.


