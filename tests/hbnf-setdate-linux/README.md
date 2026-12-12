# Linux hbnf date-setting fallback

The native Linux hbnf entry reports false and leaves the system clock alone.
This slice accepts a direct call with no argument, literal NIL, or one typed
Date expression. The Date expression is evaluated once. User functions and
EXTERNAL declarations still resolve normally. No support for setting a clock,
for `ft_SetTime`, or for another target is added.

The original also needs its real entry's argv slot to remain a valid source
for `hb_SToD` after an initial assignment that fills a missing argument with
`DToS(Date())`. An optional prefix of checked literal date format settings is
allowed. Other writes, borrows, captures and replaced builtins are outside
that proof. The existing date parser, day arithmetic and conversions are
unchanged.

The original is compiled without source edits. Each run's exact expected
bytes are bounded by its own operating-system clock interval in the selected
zone; the test does not assume two different runs see the same date.
