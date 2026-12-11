# Contract v0.01 — 16-bit presentation overhaul

User authorization: "completely overhaul the current build and make it 16-bit", followed by Execute Order 66. Work continues autonomously while the user rests. Existing gameplay is retained; graphics become an original 16-bit-inspired 2D presentation rather than a hardware emulator.

Use a restricted dark navy, steel blue, amber, olive, leather and skin palette. Render scenery on a 320x180 pixel grid, low-resolution fighter frames with nearest filtering, and a locally authored bitmap alphabet. Replace live 3D scenery and the high-resolution stance in menus and fights. Retain the geographic world silhouette, rectangular faction roster, left preview, dossiers, and computer-screen menu concept. The opening becomes pixel art of the Black Pine outpost and a terminal transition. Motel uses a detailed pixel motel facade, office, cars and parking foreground matching the established fighter placement.

Irwin's pose rig retains hat, vest, boots, knife, Australian armband, and one straight didgeridoo diagonally across his back. Keyframe families provide idle, walk, crouch, jump, dash, defense, hitstun, knockdown, knife attacks, kicks, knees, throws, projectile throws and didgeridoo supers. Frames follow combat startup/active/recovery; related moves share families, rather than claiming 44 separately hand-drawn animations. Defenses and hits have separate visual cues.

Keep menus, locked slots, Player 1 then bot selection, Motel selection, Xbox/FightBox/keyboard remapping, pause, three shared meter units, meter carryover, Rookie cards, hidden numeric HP, first-to-three rounds and rematches. Retain the bot's 0.18-second defense reaction fix. Preserve a complete pre-overhaul project copy excluding generated engine cache under ../Build Backups/pre-16-bit-2026-10-08.

Verify existing gameplay tests, visible pose differences for actual attacks, full menu-to-fight flow and pixel GPU captures at 1280x720 and 1000x800. Test mouse input against the new 2D terminal rectangle. Physical controller playtesting remains separate from synthetic events. Do not change user controller settings or run an unbounded game process.
