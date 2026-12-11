# Contract: Lethal Takedown v0.01 menu design

## Scope and destination
Build only Start Menu -> Main Menu in Godot 4.7.2, using the supplied desktop executable. Save the project under `Contract-v0.01` in this B-Maps workspace, following the instruction to continue here. Preserve existing stage images. No fights, character selection, networking, settings, or pause menu are implemented.

## Reference inspection
All six files in the Start Menu and Main Menu reference folders were visually inspected on October 7, 2026. They are flattened concept/style images, not reusable model, sprite, font, or audio packages. The start concept shows a forest government outpost at night, fences, watchtower, communications mast, vehicles, crates, warm floodlights, blue moonlight, large cream/red title, PRESS START, and VER. 0.01. The main concept shows a cluttered command center, evidence crates, wall map, cables, surveillance monitors, and a large central computer with six options and a red selection bar. The style references establish pixel art details within dimensional environments.

## Implementation approach
Create actual 3D exterior and interior scenes from locally authored modular geometry, with pixel-style textures and 2D interface graphics. Render the world at a reduced resolution with nearest-neighbor scaling to retain the pixel aesthetic; keep menu text readable at 1280x720. This permits a real camera journey and editable environments without relying on the flattened artwork as backgrounds. Initial geometry will be stylized and simpler than the densely painted concepts.

Alternative approaches considered: painted 2D layers are quicker but do not satisfy the requested real 2D/3D recreation; externally sourced detailed models add dependencies and asset sourcing to this small build. Locally authored geometry is the selected approach.

## Presentation and transition
Use a 1280x720 logical canvas, 16:9, with letterboxing at other aspect ratios. Start outside the outpost with title, blinking PRESS START, and version. Xbox Start begins a short camera movement through the command-center entrance toward its workstation. Hide the start interface while travelling, disable menu interaction until arrival, then enable the computer menu. Play one second of locally synthesized generic typing audio as the terminal becomes active. Use cool nighttime lighting, warm practical lamps, red status indicators, and subtle ambient motion.

## Menu and input
The terminal displays Single-player, Multiplayer, Characters, Options, Credits, Exit, in that order. A red highlight marks the selected row. Xbox D-pad and left stick navigate, A selects, and B dismisses a Coming soon message. Start advances only from the start screen and has no pause behavior in this build. Keyboard arrows/WASD, Enter/Space, and mouse serve as supplemental controls (implementation assumption). Escape may dismiss Coming soon but never quits or returns to Press Start.

Selecting the first five options displays Coming soon and returns to the same selection when dismissed. Exit closes to desktop. Disable automatic quitting on a window close request; explicitly handle Alt+F4 to quit and ignore the window X request. Verify the distinction on Windows because operating-system close behavior requires runtime evidence.

## Structure
Separate scene construction, menu state/input, terminal interface, and generated audio/assets. States are START, TRANSITION, MAIN, and COMING_SOON. The camera animation completes before MAIN becomes interactive. No menu input can trigger multiple transitions. Stick navigation uses a deadzone and controlled repeat delay.

## Verification and acceptance
Run Godot headless import and script/scene validation, then a bounded state/input smoke test. Inspect rendered start and terminal views and verify camera movement, text legibility, aspect ratio, and highlight placement. Check all five placeholder actions, dismissal, wraparound navigation, and Exit. Verify Alt+F4 and blocked window X on Windows where supported. Report physical-controller or visual checks that cannot be performed rather than claiming them verified.

Acceptance requires a runnable project with the two reconstructed environments, camera transition, one-second typing sound, six terminal options, working placeholder actions, and the agreed close rules. The reference images remain design references; visual similarity is assessed separately from functional validation.
