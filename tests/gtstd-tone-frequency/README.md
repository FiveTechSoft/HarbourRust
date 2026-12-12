# I64 frequency variables in native GTSTD `Tone()`

Native Linux GTSTD redirected output ignores pitch. With the existing literal
duration rules, `Tone()` now reads a checked I64 frequency variable as it
would read a numeric literal. Calls, Dyn and floating frequency variables,
computed durations, and other profiles are still outside the slice. There is
no change to the bell, delay, or terminal rendering code.

The original Harbour GTSTD example runs with raw PTY input and redirected
stdout. The gate compares all non-bell bytes exactly, requires the same
location for the bell run, and records exact full-stream comparisons
separately because the number of bells depends on scheduler timing.
