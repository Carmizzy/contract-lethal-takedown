# Character Select and Irwin Steve — proposed design

## Confirmed direction
Extend the existing Contract-v0.01 Godot project. Single-player opens Character Select. Use four diamond slots inspired by the supplied concept: Irwin Steve is selectable; three slots are locked. Xbox A confirms and B returns to Main Menu. Include Irwin's movement and combat moveset from the supplied sheets. A playable stage is a later step.

## Reference inspection
Inspected the selection concept and both style images, Irwin's character sheet, movement sheet, defense/grab/mechanics sheet, and three combat sheets. The second copy of the movement sheet is a duplicate reference. These files are flattened concept sheets, with labels, scenery, multiple poses, and inconsistent frame arrangements; they are not production-ready transparent animation strips.

Irwin's identity: Australia; outback combat / hunter; antihero; Bowie knife, throwing knives, and didgeridoo. Preserve his hat, olive clothing, Australian armband, boots, and weapon silhouette. Do not infer biography or numerical fighting statistics from the pictures.

## Selection interface
Create a full-canvas blue tactical-map interface at the existing 1280x720 logical resolution. Four diamond portraits form a two-by-two arrangement. Irwin receives a cyan 1P highlight, name, portrait/stance preview, and short country/style/weapon dossier. Locked slots show silhouettes and LOCKED, without inventing names for the other characters. Navigation can highlight all four slots; confirming a locked slot shows an unavailable message and never changes the selected character.

Use Xbox D-pad/left stick, A confirm, B back; keyboard arrows/WASD, Enter/Space, Escape, and mouse equivalents. Preserve stick hysteresis and neutral rearm after modal transitions. B/Escape returns to Main Menu with Single-player highlighted. Start does not pause menus. Multiplayer, Characters, Options, and Credits retain their current placeholder behavior. Exit/Alt+F4 retain the existing close rules.

Persist the selected character ID `irwin_steve` in a session object so the later stage can spawn the correct fighter. Approved confirmation behavior: show an Irwin-selected message with playable stage Coming soon; retain the selection screen on dismissal. No playable stage is added in this step.

## Reusable fighter architecture
Create an independent CharacterBody2D fighter scene intended for 2D combat within the future dimensional environment. Separate character identity/data, movement/input commands, combat state, animation presentation, attack definitions, and target interaction. The future stage provides floor/wall collision, spawn placement, camera, opponents, and fight orchestration.

Movement covers idle, crouch, walking, jumping, dash by double-tapping forward/back, super dash as an animation/state hook, super jump from down/up/direction, super slide from up/down/direction, airborne movement, and knockdown/recovery. Expose speed, acceleration, gravity, jump height, dash duration, and recovery timing as editable prototype values rather than claiming final balance.

Combat input follows the reference sheets: X stab, Y reaching stab, A front kick, B heavy kick, X+Y combined attack. Choose attack variant using facing-relative forward/back/down and grounded/airborne state. Implement all named neutral, forward, back, down, neutral-air, forward-air, and back-air attacks as data definitions with their own state/animation mapping. Specials use down/forward plus the attack button: Boomerang Knife, Dingo Rush, Outback Tackle, Bone Hunter, and Digeri-BBQ. Commands use forward/down plus attack: Dingo Feint and Bush Escape. Killer move uses down/forward plus A+B: Digeri-Doom. Outback Fury uses RT+LT and the full counter bar.

Defense covers automatic directional block, low block, air block, timed parry costing one meter section, and LT armor absorbing one attack at a cost of two counter sections. RT initiates grabs/escape; RT plus left/right performs Shoulder Throw, down Ground Pound, up Air Toss, and RT airborne permits Air Grab. Clarify sheet ambiguity through documented prototype rules: standing/low/air guard requires holding back, parry requires a fresh back press within an editable timing window, and throws require an eligible nearby target. No-target grabs safely fail.

Implement hit/hurt areas, facing, damage/knockback, attack lockouts, configurable timing, a bounded command buffer, resource costs, knife projectiles and returning knives, short-lived flame/soundwave attack areas, and target eligibility checks. Numerical damage, hitbox sizes, startup/active/recovery frames, resource gains, and attack priorities are provisional editable data because the references do not specify them. Five meter/counter sections are a prototype assumption, not an approved final balance decision.

Use original locally authored effects and prepared sprite assets where feasible. Concept poses may seed previews and animations, but a sheet cannot supply missing in-between frames. Label limited-frame animations honestly; do not claim a production animation set or finalized fighting balance.

## Integration and validation

The user's subsequent Skullgirls command-list template adds a fluidity target: facing-relative numpad notation, integer 60 Hz frame data, short simultaneous-button and attack/jump buffers, contact-confirmed increasing-rank chains, hitstop, and provisional chained damage scaling. Retain Irwin's approved four-button/trigger scheme. Do not add team assists, pushblock, double jump, or other optional template features without a separate request. Final feel is assessed later on the playable stage.
Character Select is integrated and playable through the existing menus. The fighter scene is validated separately through headless simulation fixtures, which are automated tests rather than a user-facing playable stage. Tests cover selection/back/locked slots, session identity, movement transitions, facing-relative attack variants, command recognition, simultaneous buttons, defense resources, grab eligibility/escape, hit delivery, projectile lifecycle, lockout/recovery, and no-input safety. Preserve and adapt existing menu tests.

Render and inspect Character Select, Irwin preview, and representative fighter poses. Report missing animation quality, physical-controller verification, or untested map integration explicitly. A successful step delivers the integrated menu and reusable fighter components; the later playable-map step supplies the actual fight setting.

## Review status
The user approved the expanded written design with “Execute Order, 66.” The recommended confirmation destination is retained because the user placed the playable stage in the next step. Numerical combat values remain editable prototype assumptions. Implementation planning is authorized; implementation follows plan review.
