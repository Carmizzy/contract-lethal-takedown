# USB FightBox and Combo Breaker verification — October 8, 2026

The timed-block defense is named Combo Breaker and retains its one-unit cost. It interrupts the attack, clears owned effects, and pushes the attacker away without damage or meter reward. Its physics test covers both orientations, held movement toward the defender, actual displacement, and a stage wall. The separate LB/H Parry and existing meter gains remain covered by their own suites.

Options opens Controls; F1 and the pause/result menus also open it. Controls learns USB buttons and signed axes as well as physical keyboard keys. Grab and Super Armor support digital buttons and the combined super. Opposite direction inputs neutralize. Save persists profiles by device GUID; Back restores the snapshot. Invalid persisted data leaves the current settings intact. A remapped attack does not also pause; swapped face buttons do not accidentally confirm and back simultaneously.

Validation uses Godot 4.7.2 Compatibility on the local project:

- `run-tests.ps1`: 21 headless suites, including controller remapping, persistence and malformed profile rejection, digital LT+RT, menu recovery, save/discard, live-fight automatic pause/resume and existing-pause preservation.
- `render-controls.ps1`: actual scene GPU captures of Controls and the listening prompt at 1280x720 and 1000x800. Visually inspected for layout and readable controls.
- `render-fight-hud.ps1`: GPU captures of the gameplay HUD, filled round wins and result menu at both sizes, with Controls available in fight menus.
- `export_irwin_commands.gd`: command list regenerated from the actual move catalog.

Headless input tests dispatch synthetic button/axis events and poll logical keyboard action states; they do not exercise a physical USB FightBox. The captured setup screen reports no controller connected. The user's actual device detection, button assignments and feel remain a hardware playtest.

The implementation uses Godot's documented [joypad events](https://docs.godotengine.org/en/stable/classes/class_inputeventjoypadbutton.html) and [Input APIs](https://docs.godotengine.org/en/stable/classes/class_input.html).
