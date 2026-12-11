# Explicit Parry binding

Approved in the side conversation with Execute Order, 66 on October 8, 2026.

Parry uses a fresh Xbox LB press (keyboard equivalent H), opening a 0.12-second window. A successful Parry consumes that window and adds 0.1 to the shared meter. Holding the button does not reopen it; release and press again to rearm. Neutral/back blocking without the button cannot trigger Parry. Unblockable hits remain unblockable. Reset clears pending Parry input. The separately implemented timed-block Combo Breaker remains unchanged.

Verification: tests/parry_button_test.gd tests press/hold/release, window expiry, no-button blocking, single-hit consumption, unblockable attacks and reset. Run verification/run-tests.ps1 -Tests @('parry_button_test').
