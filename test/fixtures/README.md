# Replay fixtures

`scoop-touch-quarter.json` came from a landscape Chromium run at quarter speed. The browser test sent two touch pointers to the rendered board, loaded and swept the rear contact, flicked with the front contact, and tapped the airborne board to catch.

This is a synthetic input demonstration from the application. The trace measures the simulated board. It does not contain observations from a physical fingerboard or phone.

`deck-strike-scoop-quarter.json` repeats the touch demonstration with tune `bench-07`. The trace includes separate deck-strike and takeoff events followed by catch and first wheel contact. The timing between those events is reported at the simulator's 120 Hz resolution.

`guide-touch-quarter.json` records a quarter-speed Chromium tail pop where the front finger remains on the deck and moves toward the nose after takeoff. The trace records each guide contact and the eventual ollie landing. It is synthetic browser input and simulator output.

`wheel-touchdown-quarter.json` repeats the synthetic 360 flip on `bench-09`. The trace records which part of the board hits first and the estimated contact position within the landing tick.

`flick-contact-quarter.json` records the synthetic 360 flip on `bench-10` with the front finger's last observed deck contact and the roll-rate change from that flick.

`catch-contact-quarter.json` records a synthetic 360 flip on `bench-11` with the catch's deck-local point and change in pitch, roll, and yaw rates.

`scoop-flight-quarter.json` records the synthetic 360 flip on `bench-12`. The replay includes the rear contact point, estimated sideways impulse and yaw-rate change, and displacement in the deck's takeoff frame.
