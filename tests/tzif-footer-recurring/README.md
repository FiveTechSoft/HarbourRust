# Linux TZif recurring-footer subset

Only a version 2–4 64-bit block with at least one explicit transition
and no leap records can use this subset. It starts strictly after the
last transition and only when the footer agrees with the explicit offset
at that transition. The footer must be framed by exactly two newlines
and fit in 128 bytes including them. It accepts ASCII letter names of at
least three letters, a standard POSIX offset of up to 23 hours with
optional two-digit minutes, implicit DST of standard plus one hour, and
two M rules in distinct months from February through November. Rules use
wall-clock hours (0–23, 2 by default). The start clock is standard and the
end clock is daylight. When both rules fall at the same instant, daylight
time has an empty interval that year. Supported UTC years are 1970–9999.

Outside this subset the previous result stays in effect, including for
missing, fixed, unsupported, contradictory, or malformed footers.
The zone file's existing 64 KiB limit stays in effect. When TZDIR is set
(including empty), the footer is skipped; there is no TZDIR resolution.
This does not accept raw TZ strings with DST, change Date's range or
format, or add Directory support. It does not implement general TZif
footer semantics.

`check.py` exercises compiled Date, Time and Seconds with only their clock
acquisition pinned. It compares system zones and supported test fixtures
with the pinned Harbour executable, and unsupported or invalid fixtures
byte for byte with the previous native release. It also compares winter
and summer in both hemispheres, t−1/t/t+1 around transitions, February in
2100 and 2400, midnight, EOF framing, and files with lengths on each side
of 64 KiB. Adjacent-month fixtures cover both month orders, including
rules that coincide only in some years and a one-hour daylight interval.
