# Verification — October 7, 2026

Godot identifies itself as 4.7.2.stable.official.ed1daf0bf. GPU captures used the Compatibility/OpenGL renderer on AMD Radeon RX 7600.

## Passed

- Headless editor import: no project parse/import errors. The initial sandboxed import encountered standard Godot settings-directory permissions; the approved rerun completed cleanly.
- Headless scene startup and one-second AudioStreamWAV duration.
- `menu_flow_test.gd`: state guards, wraparound, five Coming soon placeholders, dismissal preserving selection, Exit signal.
- `input_test.gd`: deadzone, repeat timing, noisy threshold hysteresis, neutral rearm after dismissal, Start ignored after the start screen.
- `integration_test.gd`: actual 3.8-second camera tween completion, synthetic Xbox Start/B handling, five terminal click actions, placeholder dismissal, ignored close notification and Escape, aspect configuration.
- `quit_test.gd`: synthetic Xbox A selection of Exit terminates the scene tree after an ignored close notification.
- `quit_test.gd -- --alt-f4`: synthetic Alt+F4 key event terminates the scene tree after an ignored close notification.
- `resize_test.gd`: real GPU render in a 1000x800 window, logical 1280x720 canvas, 640x360 world rendering, preserved 16:9 aspect, projected mouse click reaches Options.
- `start.png`, `main.png`, and `resized.png`: real rendered captures inspected for composition, primary text legibility, terminal geometry, selection highlight, and retained aspect ratio. The resized viewport capture contains the content area, not the OS window's outer black bars.

## Fresh review and fixes

An independent read-only reviewer found two Important controller issues. Both were fixed with regression tests observed failing before the final passing run: threshold noise could bypass repeat timing; a held stick could move selection immediately after modal dismissal. There were no Critical or deferred Minor findings.

## Practical limits

- Xbox events were synthesized; a physical controller has not been tested.
- Window-close notifications and Alt+F4 key events were exercised inside Godot. Actual Windows X/Alt+F4 input was not verified: the hidden runtime window was not exposed by the computer-use helper. Close semantics therefore still need a manual Windows check.
- The camera's completed transform and timing were checked, and captures were inspected; no human watched the entire motion or listened to the typing sound during this run.
- Rendering at a non-16:9 size and its logical aspect were verified. The OS window's external letterbox bars were not independently captured.
- Art is a simpler 3D first pass of the references. Painted-concept fidelity remains a visual polish task.
- The initial state/input implementation lacks a valid pre-implementation failing-test run because the desktop console launcher was broken. Do not describe the entire build as TDD; the two review fixes do have explicit RED-to-GREEN evidence.

All project files are retained in the approved workspace subfolder; no Git repository, commits, downloads, or stage modifications were created.
