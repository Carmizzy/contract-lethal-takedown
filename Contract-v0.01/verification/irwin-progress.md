# Execution ledger — plan: docs/superpowers/plans/2026-10-07-character-select-irwin.md

Approved native execution. This original milestone excluded the playable stage. The October 8 user-authorized extension now supplies Player 1/bot selection, Stage Select, and a live Motel fight; stage-results.md records its fresh 16-suite and GPU/resize verification.
Ruling: Continue in the existing non-Git project; preserve files/evidence rather than use Git/worktree tooling. Cost: no commit history.
Task 1: complete — character selection test observed RED then GREEN; previous menu tests adapted/passing.
Task 2: complete — generated RGBA stance alpha verified, source provenance recorded; GPU layout reviewed at 1280x720 and 1000x800. Straight diagonal didgeridoo corrected from user instrument/harness references, copied to stance.png, reimported and visually verified in the menu and fighter captures.
Task 3: complete — 44 move catalog entries, mirrored resolution and combined/sequence inputs tested RED -> GREEN.
Task 4: complete — movement/defense/resource/attack lifecycle suite RED -> GREEN.
Task 5: complete — hit/grab/projectile interaction suite RED -> GREEN.
Ruling: Use one transparent generated stance and code-driven pose/effect presentation; unique frame-by-frame moves remain provisional. Cost: limited animation fidelity until dedicated artwork.
Ruling: Apply the user's Skullgirls template to prototype input queues, hit/block-confirm increasing-rank cancels, short hitstop, and chained damage scaling while retaining Irwin's controls. Cost: feel still needs live stage tuning.
Fluidity test: RED -> GREEN for contact cancels, no-whiff cancels, buffered recovery follow-up, dash and super jump.
Task 6: complete — GPU captures inspected, real floor/Area2D/jump/RT-escape physics test passes, command list exported from actual catalog data, documentation written. Fresh review completed; final corrected-asset import/render/resize checks pass without errors. New menu and pose captures inspected.
Ruling: Convert prototype timings to integer 60 Hz startup/active/recovery frames; normal 6/7/13, special 9/11/21. Cost: these numbers still need live tuning.
Final review: fresh independent reviewer /root/irwin_review returned two Important findings, no Critical findings and no Minor findings. Both Important findings retained at that severity and fixed in one pass.
Final: fixed live super-slide rejection after the first up input jumps — irwin_fluidity_test observed RED -> GREEN; full suite 13/13 passed after both fixes.
Final: fixed old projectile contact confirming a later attack — irwin_projectile_cancel_test observed RED -> GREEN; activation identity is now carried through melee/projectile contact; full suite 13/13 passed after both fixes.
Ruling: Permit the buffered super-slide to redirect the initial jump downward — the live up/down command necessarily starts in the air — cost: this prototype trajectory needs stage playtesting.
Ruling: Retain the non-Git execution ledger and verification artifacts — they are the durable record without commit history — cost: extra project documentation files.
Ruling: Leave physical Xbox feel, real OS close/Alt+F4 behavior, finished animation/choreography and final balance for live hardware/stage verification — automated events and prototype scenes cannot establish these — cost: those aspects remain unverified or provisional.
Final verification: verification/run-tests.ps1, Godot 4.7.2, exit 0; 13/13 suites pass. Deferred minors: none.
Final asset verification: verification/render-irwin.ps1, exit 0; import, Character Select/notice, fighter poses, resized render and mouse targets pass. Copied image dimensions 1024x1536; corner alpha 0, sampled body alpha 253. Finishing workflow: non-Git local project retained; no branch integration applies.
