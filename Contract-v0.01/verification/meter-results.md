# Three-unit meter, refill, and round carryover — October 8, 2026

The user's final steering sets a maximum of 3, match start at 1, and independent meter carryover between rounds. They chose automatic timed-block Combo Breaker costing 1, then confirmed keeping a separate LB/H Parry input alongside it. A successful explicit Parry restores 0.10 and costs no meter. Without enough meter, the timed input performs a normal block. This supersedes the earlier five-unit/shared-pool milestone.

## Current rules

| Event | Meter effect |
| --- | --- |
| Fresh match or rematch | Set each fighter to 1 |
| New round, including draws | Preserve each fighter's own meter |
| Timed-block Combo Breaker | Require/spend 1; interrupt incoming attacker |
| LT Super Armor | Require/spend 2; existing temporary single-hit effect |
| LT+RT Outback Fury | Require/spend 3 |
| Existing full-gauge Digeri-Doom | Spend the new full capacity of 3 |
| First damaging hit in a combo | Gain 0.10 |
| Further damaging hits before the same victim recovers | Gain 0.11, 0.12, 0.13, etc. |
| Ordinary block | Gain 0.025 |
| Successful LB/H Parry | Gain 0.10, no cost; fresh press required |
| Receive damaging hit, including knockout hit | Gain 0.07 |

All gains cap at 3. One blue visual section now represents one actual unit. Numerical values remain hidden. A recovered opponent, defended hit, target change, or attacker interruption resets the escalating hit bonus. Blocked/combo_broken/armored/self/duplicate hits do not earn an attacking-hit reward. Meter gains are awarded centrally by receive_hit for melee, projectile and throw damage, avoiding double rewards from the separate delivery components. Projectile activation identity still guards against stale-hit cancel confirmation.

reset_fighter(true) preserves meter while resetting combat, effects, health and inputs. Motel uses this for subsequent rounds; a fresh match/rematch uses the default reset to 1. Health/position reset and round-win behavior are otherwise preserved.

## Fresh verification

verification/run-tests.ps1 completed with exit 0: all 19 suites pass. meter_rules_test failed against the previous cap/start behavior and passed with these changes. It verifies exact incremental hit rewards through six hits, 0.07 damage gains, recovery breaking a combo, Combo Breaker cost and interruption, insufficient-resource fallback to a 0.025 block, armor/Fury minimum costs, actual melee/projectile duplicate guards, throw rewards, and gain clamping. round_match_test verifies independent 0.42/2.3 carryover and reset to 1 on rematch, alongside first-to-three scoring and health/position resets. parry_button_test verifies the separate fresh LB/H input, exact 0.10 gain, held/expired-window behavior, release rearming, unblockable hits, and clearing pending Parry on round reset. Existing combat, real physics, input and menu suites also pass.

verification/render-fight-hud.ps1 completed with exit 0 at 1280x720 and a 1000x800 window. The default capture shows one filled gauge section on each side. Partial-gauge and match-result captures also succeed. The full default capture was visually inspected. The command list was regenerated from move definitions; current controls/rules are in fighters/irwin/COMMANDS.md.

Prototype animation, bot difficulty, balance and physical-controller feel remain the existing practical limitations.
