# Narrow negative display width in Abs

On ordinary native Linux, an F64 pair carrying a strictly negative value
in [-999999999, 0) and an explicit width 1 through 9 gets width 10 when
passed through Abs. This includes float payloads read from Dyn. It does
not change the numeric value calculation, scale, integer payloads, promotion,
errors, or widths outside the measured band. Positive inputs and signed
zero are outside this increment; no general Harbour metadata parity claim.

The MIT gate exercises both native ELF paths and distinguishes exact rows
inside the band from unchanged rows outside. It compares the pinned intact
GCD driver and dependency for eight argv pairs, with stdout, stderr and exit
status exact. The observed fixes are width only; the numeric GCD is unchanged.

```sh
python3 tests/abs-narrow/check.py --compiler /path/hbc --baseline /path/base-hbc \
  --hbmk2 /path/hbmk2 --core /path/harbour --output /new/output
```
