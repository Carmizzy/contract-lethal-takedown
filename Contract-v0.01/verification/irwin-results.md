# Character Select and Irwin verification — October 7, 2026

Godot 4.7.2, Compatibility/OpenGL on AMD Radeon RX 7600.

`run-tests.ps1` completed with exit 0: all 13 suites pass. Coverage includes menu state/input regression, four placeholders, Single-player opening Character Select, diamond hit targets, locked slots, confirm/back/session identity, 44 named attacks and mirrored command resolution, movement, defense/resources, grabs/throws, melee/projectile interactions, input buffering/contact cancels, real floor collision, jump/landing and grab escape.

Fresh independent review identified two Important bugs and no Critical or Minor findings. Live super-slide after the first jump input and stale projectile contact confirming a later attack were fixed in one pass, each with a regression test observed failing before passing. The full 13-suite run then passed.

`render-irwin.ps1` completed with exit 0 after installing the corrected sprite. Asset import, 1280x720 Character Select and confirmation notice, fighter pose capture, 1000x800 render and logical-coordinate mouse/back checks pass. `character.png` and `irwin-poses.png` were visually inspected after this run. The didgeridoo's exposed ends follow one straight diagonal across the back, using the user's instrument/harness references. The PNG has genuine exterior alpha (sampled corner 0) and remains 1024x1536.

At this earlier milestone Irwin was a reusable fighter prototype without a playable stage. The October 8 extension now integrates him into the live Motel fight; see stage-results.md for current flow and verification. One generated stance plus Godot pose/effect transformations provides presentation; unique frame animations, cinematic multi-stage choreography and final balance remain provisional. Hardware controller feel and actual Windows X/Alt+F4 behavior still need manual verification. Automated Xbox events establish handling, not live feel.

All files, earlier source stance and verification evidence remain in the local non-Git project. No source reference sheets or existing stages were overwritten.
