# Linux fixed POSIX timezone fallback

For a named zone whose `open` returns ENOENT with `TZDIR` absent, try the
canonical POSIX fixed-offset form before keeping the previous UTC fallback. Standard names
have at least three ASCII letters, or an angle-bracketed alphanumeric name
that may contain signs. Hours are 0 through 24; minutes and seconds are 0
through 59. The offset uses the POSIX sign convention (west of Greenwich
is positive in the input). Leading colon follows the existing policy.

An existing, unreadable, malformed or oversized zone file does not enter
this parser. `TZDIR` present (even empty) preserves the old behavior;
this change does not implement `TZDIR` lookup or claim parity for it.
A `TZ` string with a DST suffix or an out-of-range component
also keeps the previous result. There is no change to TZif transitions,
future POSIX footers, Date representation/arithmetic, or Directory support.
Date, Time and Seconds use the same corrected offset in this new subset.

`check.py` runs native ELF Time programs and compares the exact offset
helper at fixed instants. `civil.py` pins only the OS clock acquisition,
then runs the real Date, Time and Seconds bodies against pinned Harbour;
this covers crossing midnight in both directions, DST boundary regressions
for TZif files, injected zone-open failures with different errno values, and
a private TZif whose name also parses as POSIX when `TZDIR` is absent.
The pre-existing Date clock-read rejection for a negative Unix `time()`
is outside the candidate, not a passing test. It is independent of the
offset calculation, which is also tested on negative instants.
