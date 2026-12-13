# Descend() - inverted ordering value for strings, dates, numbers, logicals

The pinned Harbour captures below show three output bytes `9f 9e 9d`
for `Descend("abc")`, preserved string length, and an empty result for an
empty string. They also show numeric signs flipped (`5` prints `-5.00`),
logical inversion, and a decrease of one for consecutive nonempty dates.
These examples describe the observed output, not how Harbour computes it.

HarbourRust's string result is an owned copy. Its date path uses its own
civil-date conversion and Julian-day offset. See [`../descend1/README.md`](../descend1/README.md)
for the measured 13/23-column numeric fields and the known divergence for
an empty date. `Dyn` and `NumLocal` keep their named rejections.

`expected/*.windows.out` is real Harbour 3.2 output (hbmk2
-comp=mingw64 -gtcgi, native Windows 11) over date-independent
assertions (the numeric rows plus `Descend(Date()+1) == Descend(Date())
- 1`); the Linux file is the same bytes with LF line ends.
