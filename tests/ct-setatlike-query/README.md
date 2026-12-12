# CT wildcard query into a string local

The generated SetAtLike prelude now accepts `SetAtLike( , @local )`
with an omitted or literal NIL mode and a local initialized with a
string literal. It returns the current mode and replaces the local with
one byte, including NUL. The lowering reuses the prelude state and the
existing by-reference string ABI. No change to user functions with the
same name, by-value setters, or wildcard searches.

Ordinary native Linux only, without macros or threads. A non-NIL mode
paired with a reference, other reference targets and general CT argument
handling are outside this cut. If one call to this prelude uses an
out-of-scope reference, the entire program stays on the old path so
its signature and diagnostics do not change. The normal checker still checks the local
and its ownership. No new cleanup route or storage representation.

The gate builds the intact CT example from the pinned Harbour tree with
its hbct library. It also compares MIT controls, including a user shadow,
mode plus byte snapshots, boundary bytes, and repeated replacement. The
latter checks final allocation balance. It compares stdout, stderr and
exit status in both Linux ELF modes.

```
python3 tests/ct-setatlike-query/check.py --compiler /path/hbc \
  --baseline /path/old-hbc --hbmk2 /path/hbmk2 --core /path/harbour \
  --output /new/output
```
