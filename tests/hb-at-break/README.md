# `hb_At` cleanup for a BREAK in a bare sequence

Tested against the pinned Harbour executable and the published base.
A bare `BEGIN SEQUENCE` handles explicit `BREAK`, not runtime faults.
`hb_At` now installs the existing break-only pad when that is the only
active handler class. Initialized string snapshots are freed and the
original payload continues to the user's recovery block. The error pad
used by TRY and WITH is unchanged. No change to `hb_RAt` or the pad ABI.

The gate measures repeated recovery while one or two snapshots are live,
including nested recovery that rethrows the payload. It also checks an
array-bounds fault still terminates before RECOVER, compares the existing
search fixtures with Harbour, and checks `hb_RAt` assembly identity.
It does not fix ownership of temporaries inside a partially evaluated
argument expression, such as a throwing `SubStr` length argument.

```sh
python3 tests/hb-at-break/check.py --compiler /path/hbc --baseline /path/base-hbc \
  --hbmk2 /path/hbmk2 --output /new/output
```
