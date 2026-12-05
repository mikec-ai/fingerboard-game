# Replay fixtures

`scoop-touch-quarter.json` came from a landscape Chromium run at quarter speed. The browser test sent two touch pointers to the rendered board, loaded and swept the rear contact, flicked with the front contact, and tapped the airborne board to catch.

This is a synthetic input demonstration from the application. The trace measures the simulated board. It does not contain observations from a physical fingerboard or phone.

`deck-strike-scoop-quarter.json` repeats the touch demonstration with tune `bench-07`. The trace includes separate deck-strike and takeoff events followed by catch and first wheel contact. The timing between those events is reported at the simulator's 120 Hz resolution.
