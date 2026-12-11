# Bot selection, Stage Select, and Motel gameplay — October 8, 2026

The subsequent HUD/round revision is documented in hud-rounds-results.md: first to three round wins, automatic resets, hidden numeric HP, Rookie cards, and one shared segmented gauge. Current verification is 17 passing suites; the 16-suite run below records the stage's original milestone.

The user's latest instruction authorized the complete Player 1 → versus bot → Stage Select → playable Motel flow. The second stage remains unnamed and locked. Original references were inspected before implementation. The Motel-Mirror-Match reference informed foreground fighter placement, rather than serving as the live fight background.

## Implemented

Character Select uses rectangular portrait slots, faction headings, the narrow gray preview panel, a raised centered title, and geographic land silhouettes. Its second phase uses a separate amber CPU selector and stores the bot's identity independently. Locked notices return to the phase that opened them. Back clears downstream choices without leaving stale sessions.

Stage Select keeps the terminal theme, with thumbnails on the left and a large environment preview on the right. Selecting Motel creates two Irwin actors, stage floor/walls, local 3D motel scenery, a basic bot, health/resource HUD, countdown, 120-second timer, knockout/timeout results, pause, and rematch. Stage and main-menu returns unpause the tree and free the fight. The outpost and Motel have separate World3D instances; this corrected an observed shared-world render leak.

## Fresh verification

verification/run-tests.ps1 completed with exit 0 on October 8 after the final production changes: all 16 suites passed. New flow coverage was observed failing before implementation and passing afterward. Existing fighter command, interaction, fluidity, projectile identity, and real collision coverage also passed.

The fight test uses real physics frames to verify bot damage, an isolated player melee hit, floor/wall containment, Escape pause/resume with frozen time and position, knockout, B returning to stages after results, reset of resources/transients/positions, timeout draw, and safe teardown. The isolated melee fixture resets fighters after the preceding bot exchange to avoid carrying hitstun into a separate assertion.

verification/render-stages.ps1 completed with exit 0. Godot asset import and GPU captures succeeded for Player 1, CPU, Stage Select, locked-stage notice, and live Motel. The 1000x800 resize run and actual character/stage pointer/back targets passed. Captures were visually inspected for layout, preview containment, labels, geographic silhouettes, stage preview, and live scenery/fighter/HUD placement.

## Evidence and limits

Current captures: character.png, bot.png, stage.png (1000x800), stage_notice.png, fight.png. Logs from both runners are stored in this folder.

The fight scenery is a simplified prototype and does not yet match the concept painting's detail. The preview is a cleaned image-generation derivative; gameplay uses local geometry. One stance plus code-driven poses/effects is not a finished animation set. Bot intelligence and balance need live tuning. Automated controller events establish handling; physical Xbox feel and actual Windows close/Alt+F4 behavior still require manual hardware checks.
