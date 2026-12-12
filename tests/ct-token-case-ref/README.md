# CT token case with one reference argument

On native Linux without threads or macros, one `@local` initialized from a
string literal can be used with the generated TokenLower or TokenUpper
prelude. The existing transformation runs on a copy. Its output replaces
the caller's string. An enabled CSetRef mode suppresses the string return
and returns logical false; other calls return a separate string copy.

User definitions and calls without references retain the old path. This
cut needs the generated CSetRef prelude and the existing SubStr copy.
It does not admit optional arguments on reference calls, non-string
references, or the existing Token separator-output arguments.

The gate runs both intact CT examples against the pinned Harbour tree and
its built hbct archive. MIT controls cover both CSetRef modes, empty input,
return independence after replacing the same local, and repeated writes with
final allocation balance zero. No census is updated.

```
python3 tests/ct-token-case-ref/check.py --compiler /path/hbc \
  --baseline /path/old-hbc --hbmk2 /path/hbmk2 --core /path/harbour \
  --output /new/output
```
