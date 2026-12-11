# Execution ledger — plan: docs/superpowers/plans/2026-10-07-contract-menus.md

Approved design and native implementation on October 7, 2026.
Ruling: Use an isolated project subfolder without Git/worktree tooling because this workspace is not a repository; cost if wrong: project can be relocated later.
Task 1: complete — menu_flow_test PASS; state guard, wraparound, five placeholders, Exit signal verified.
Ruling: The desktop console launcher expects a missing executable filename; use the supplied Godot.exe through Start-Process -Wait and explicit workspace log paths instead. Cost if wrong: launch command adjustment.
Ruling: Tests ran after implementation for the initial reducer; no valid pre-implementation RED was obtained because the console launcher failed. Do not claim full TDD evidence. Cost: weaker regression provenance; explicit integration tests and fresh review compensate.
Task 2: complete — headless scene startup PASS, one-second stream duration PASS, GPU start/main captures produced and visually inspected, camera tween completes in integration test.
Task 3: complete — input_test and integration_test PASS, with synthetic Xbox events and direct terminal mouse coordinates. Physical Xbox hardware and actual OS Alt+F4 are not yet verified.
Final review: independent read-only reviewer found two Important stick issues, no Critical or Minor issues.
Final: fixed boundary noise repeat bypass — input_red.log FAIL (3 steps), input_test.log PASS after hysteresis.
Final: fixed held stick moving selection after modal — rearm_red.log FAIL, input_test.log PASS after neutral rearm.
Ruling: Require stick neutral before navigation after state changes; preserves modal selection and avoids held-input jumps. Cost if wrong: user must release stick briefly.
Ruling: Actual Windows X/Alt+F4 and physical Xbox remain unverified despite synthetic event checks because the hidden runtime window was not exposed by the computer-use helper. Cost if wrong: hardware or OS behavior could need adjustment; document manual checks.
Task 4: complete — fresh state/input/integration/Exit/Alt+F4 suites PASS; GPU resize test PASS; captures inspected; README, launcher, and results saved. No deferred minors.
Ruling: Preserve this ledger and evidence rather than delete a non-Git execution workspace; files are the durable record. Cost if wrong: a small verification folder remains.
