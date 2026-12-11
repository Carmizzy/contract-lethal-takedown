# Irwin Steve — prototype command list

Default Xbox controls: X = knife/light; Y = reaching knife/medium; A = kick/medium; B = heavy kick; X+Y or RB = combined heavy; RT = grab; LT = armor. Keyboard combat equivalents: J/K/U/I/F/G. USB FightBox controls can be assigned under Options → Controls or F1; Grab and Armor accept digital buttons, including their simultaneous super input. Directions use facing-relative numpad notation: 4 back, 5 neutral, 6 forward, 2 down, 8 up.

All damage and timing values below are provisional and editable in move_catalog.gd. Timings are frames at 60 Hz. The live Motel stage is available for playtesting; ADV, final combo routes, and matchup balance remain provisional.

Movement: 6/4 walk; 2 crouch; 8/7/9 jump; 66/44 dash; double tap with LT super-dash prototype shortcut; 2 > 8/7/9 super jump; 8 > 2 plus direction super slide. Combo Breaker pushes the attacker away. No double jump, team assists, or air dash is added by this step.

| Input | Move | Damage | Guard | Startup / Active / Recovery | Cost |
| --- | --- | --- | --- | --- | --- |
| 5+X | Stab | 8 | mid | 6 / 7 / 13 | shared meter 0 |
| 5+Y | Reaching Stab | 10 | mid | 6 / 7 / 13 | shared meter 0 |
| 5+A | Front Kick | 12 | mid | 6 / 7 / 13 | shared meter 0 |
| 5+B | Heavy Kick | 14 | mid | 6 / 7 / 13 | shared meter 0 |
| 5+X+Y | Dingo Strike | 16 | mid | 6 / 7 / 13 | shared meter 0 |
| 6+X | Step Stab | 8 | mid | 6 / 7 / 13 | shared meter 0 |
| 6+Y | Lunging Elbow | 10 | mid | 6 / 7 / 13 | shared meter 0 |
| 6+A | Leaping Knee | 12 | mid | 6 / 7 / 13 | shared meter 0 |
| 6+B | Running Heavy Kick | 14 | mid | 6 / 7 / 13 | shared meter 0 |
| 6+X+Y | Tazmania Pounce | 16 | mid | 6 / 7 / 13 | shared meter 0 |
| 4+X | Short Stab | 8 | mid | 6 / 7 / 13 | shared meter 0 |
| 4+Y | Elbow Strike | 10 | mid | 6 / 7 / 13 | shared meter 0 |
| 4+A | Back Kick | 12 | mid | 6 / 7 / 13 | shared meter 0 |
| 4+B | Front Stomp | 14 | mid | 6 / 7 / 13 | shared meter 0 |
| 4+X+Y | Retreating Fang | 16 | mid | 6 / 7 / 13 | shared meter 0 |
| 2+X | Crouch Stab | 8 | low | 6 / 7 / 13 | shared meter 0 |
| 2+Y | Sweep Kick | 10 | low | 6 / 7 / 13 | shared meter 0 |
| 2+A | Slide Stab | 12 | low | 6 / 7 / 13 | shared meter 0 |
| 2+B | Ground Pound | 14 | low | 6 / 7 / 13 | shared meter 0 |
| 2+X+Y | Leg Breaker | 16 | low | 6 / 7 / 13 | shared meter 0 |
| j.5+X | Jump Stab | 8 | air | 6 / 7 / 13 | shared meter 0 |
| j.5+Y | Air Elbow | 10 | air | 6 / 7 / 13 | shared meter 0 |
| j.5+A | Air Knee | 12 | air | 6 / 7 / 13 | shared meter 0 |
| j.5+B | Spinning Air Kick | 14 | air | 6 / 7 / 13 | shared meter 0 |
| j.5+X+Y | Dingo Dive | 16 | air | 6 / 7 / 13 | shared meter 0 |
| j.6+X | Air Lunge Stab | 8 | air | 6 / 7 / 13 | shared meter 0 |
| j.6+Y | Flying Kick | 10 | air | 6 / 7 / 13 | shared meter 0 |
| j.6+A | Heel Drop | 12 | air | 6 / 7 / 13 | shared meter 0 |
| j.6+B | Twisting Knee | 14 | air | 6 / 7 / 13 | shared meter 0 |
| j.6+X+Y | Dingo Charge | 16 | air | 6 / 7 / 13 | shared meter 0 |
| j.4+X | Air Back Stab | 8 | air | 6 / 7 / 13 | shared meter 0 |
| j.4+Y | Air Back Kick | 10 | air | 6 / 7 / 13 | shared meter 0 |
| j.4+A | Spinning Air Knife | 12 | air | 6 / 7 / 13 | shared meter 0 |
| j.4+B | Dingo Reel | 14 | air | 6 / 7 / 13 | shared meter 0 |
| j.4+X+Y | Aerial Retreat | 16 | air | 6 / 7 / 13 | shared meter 0 |
| 236+X | Boomerang Knife | 18 | mid | 9 / 11 / 21 | shared meter 0 |
| 236+Y | Dingo Rush | 20 | mid | 9 / 11 / 21 | shared meter 0 |
| 236+A | Outback Tackle | 22 | mid | 9 / 11 / 21 | shared meter 0 |
| 236+B | Bone Hunter | 24 | mid | 9 / 11 / 21 | shared meter 0 |
| 236+X+Y | Digeri-BBQ | 26 | mid | 9 / 11 / 21 | shared meter 0 |
| 62+X | Dingo Feint | 8 | mid | 6 / 7 / 13 | shared meter 0 |
| 62+Y | Bush Escape | 10 | mid | 6 / 7 / 13 | shared meter 0 |
| 236+A+B | Digeri-Doom | 26 | mid | 9 / 11 / 21 | shared meter 3 |
| RT+LT | Outback Fury | 26 | mid | 9 / 11 / 21 | shared meter 3 |

Defense: hold back to guard; down-back guards low and mid; back in air guards airborne. A fresh back input within 0.12 seconds automatically activates Combo Breaker if at least one meter is available, consumes one, stops the incoming attack, clears its active effects, and pushes the attacker away. Without sufficient meter this becomes an ordinary block. Separately, press LB (keyboard H) at an incoming hit to Parry: it restores 0.10, costs no meter, and requires a fresh press. LT Super Armor absorbs one hit, costs two meter, and expires after 1.5 seconds. RT+LT Outback Fury requires and spends three meter. Grabs are unblockable.

Meter: maximum three units, one unit at the start of every match/rematch, carried independently between rounds. A damaging hit earns 0.10; each further hit before the victim recovers earns an additional 0.01 (0.11, 0.12, etc.). Blocks earn 0.025; successful Parries earn 0.10; taking damage earns 0.07. Blocked, Combo Breaker, armored, duplicate and self hits grant no attack-hit reward. All gains cap at three. The blue gauge has three equal unit sections with no numeric values.

Throws: RT grabs an eligible target in front within 95 prototype units; RT while grabbed escapes; RT+4/6 Shoulder Throw; RT+2 Ground Pound; RT+8 Air Toss; airborne RT grabs eligible airborne targets.

Fluidity prototype: 45 ms simultaneous-button window, 400 ms motion history, 120 ms attack/jump buffering, 45 ms hitstop, hit/block-confirmed increasing-rank chains (light -> medium -> heavy -> special -> super), maximum five steps, and 10% damage scaling per chained step down to 50%. Whiff cancels are disabled. Original 96x96 pixel frames now animate live startup, contact and recovery, with movement, defense, hurt, throw and special-move pose families. Related attacks share families; the 44 moves do not each have a separately hand-drawn clip.
