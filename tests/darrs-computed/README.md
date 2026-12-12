# Closed repeated string cells in native Linux arrays

The existing DArrS layout now accepts literal strings alongside fixed `Replicate` outputs. A repeated source must be a literal string or built-in `Chr`/`hb_BChar` of a literal byte, with a literal nonnegative count. Each output is capped at one million bytes. The constructor evaluates from left to right, copies literal bytes, and transfers the owned return of each repetition. Empty cells and embedded NULs retain their byte lengths.

No user call, replaceable builtin or recoverable expression runs while earlier cells are live. This is deliberately narrower than general computed strings: more general expressions still risk leaking a temporary if a later argument unwinds. Mixed arrays, indexed `+=`, Windows and LLVM are unchanged. This covers the computed cell forms in `keys` and `aMsg` in the stock `sha2.prg`, not the full test.

Run against pinned Harbour 3.2 GTSTD (`694428e1c12f726675b19324d62167fa77d68185`):

```
python3 tests/darrs-computed/check.py ./candidate ./base /path/to/hbmk2
```
