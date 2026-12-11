# Fight HUD and first-to-three matches — October 8, 2026

Historical HUD milestone: the later meter revision in meter-results.md supersedes the five-unit pool, Parry behavior, initial resource values, and meter reset rules below. Current behavior is a three-unit cap, one-unit match start, independent carryover between rounds, timed-block Combo Breaker, and a separate LB/H Parry restoring 0.10; all 19 current suites pass.

The user requested hidden HP numbers, Rookie title cards, one shared meter/counter gauge based on the three-section blue reference, round-win circles with fighter resets, and removal of the controls footer. They confirmed first to three wins.

## Final behavior

The HUD keeps health bars while retaining health privately in gameplay state. Each side has its own Rookie title field, one blue gauge with three visual sections, and three hollow green round circles. Earned wins fill circles from the outer side toward the timer. The control footer is removed. Title strings are separate exported stage fields for later customization; no customization menu is added in this step.

The combat controller has one meter variable. Outback Fury and Digeri-Doom each spend the full shared gauge; armor and parries also spend it. Hit and block gains replenish the same pool with a maximum cap. Existing five-unit costs are retained internally and scaled across the three visual sections; no numeric resource value is displayed.

Each round win is awarded once. A 1.6-second announcement precedes resetting both fighters to 100 health and their original positions, clearing effects/input and restarting the timer/countdown. Round wins persist. The third win ends the match after the same fighter reset. Timeout uses remaining health; tied timeout and double KO award neither fighter a win. Rematch clears both scores. Pause/resume also works during the round announcement.

## Verification

Fresh verification/run-tests.ps1 completed with exit 0: all 17 suites passed. The new round match regression failed against the previous single-round implementation, then passed after the change. It covers both sides winning a match, exactly one score increment per KO, preserving score across resets, returning health/positions/timer, pausing the round announcement, timeout/double-KO draws, and rematch score reset. Existing physics, player/bot damage, pause, input, and menu suites pass.

The fighter suite now verifies that armor reduces the shared pool, that the depleted pool prevents both armor and Outback Fury, that Fury consumes the full gauge, and that hit gains/capping affect this same value. Its hit-gain fixture resets earlier armor/effects before isolating that assertion.

GPU captures succeeded at 1280x720 and 1000x800 for the default HUD, a partial-gauge 2–1 preview, and a match-result preview. These renders were inspected for hidden HP/resource numbers, Rookie cards, three divided blue gauges, hollow/filled green circles, and footer removal. Capture fixtures set sample scores/resources for presentation; gameplay scoring is independently exercised by round_match_test.gd. Logs and captures are stored here. The command list was regenerated from actual move definitions.

Physical controller feel, finished animation, scenery detail, and balance remain prototype limitations from the previous milestone.
