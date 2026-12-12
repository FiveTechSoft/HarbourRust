# hbnf SHARE status on native Linux

The pinned Harbour build returns integer zero for `ft_IsShare()` on
Linux. Use that compatibility result for plain zero-argument calls in
the native Linux profile without macros or threads. This does not probe
or simulate DOS SHARE. The transformation does not select an external
or locally defined implementation, evaluate or discard extra arguments,
or give a value to indirect calls.

The gate executes the intact hbnf example with its intact Harbour C
unit as the oracle, checks the return type and repeated calls, preserves
a user override, and compares all output bytes and exit status in both
ELF modes. It does not modify the census.

```
python3 tests/hbnf-isshare-linux/check.py --compiler /path/hbc \
  --baseline /path/base-hbc --hbmk2 /path/hbmk2 --core /path/harbour \
  --output /new/output
```
