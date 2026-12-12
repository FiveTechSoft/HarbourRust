# `hb_SToD` on entry arguments

Run `python3 tests/hb-stod-argv/check.py /path/to/official/hbmk2 /path/to/hbc-base /path/to/hbc-candidate`.
The oracle is external Harbour 3.2 `694428e1c12f726675b19324d62167fa77d68185`, GTSTD.
The baseline is `d30a3bb4919964020696f7385065be29023e7dd5`.

Only an untouched parameter of the real native Linux entry is eligible for
this Dyn path. The already-owned argument is borrowed: string tag calls the
existing packed-date parser, and an absent argument gives an empty date. The
fixture checks both first and second arguments, repeated reads, a leap date,
invalid inputs, empty strings, trailing text and missing arguments. Run on
internal ELF and ELF with GNU `as`/`ld`.

Preserve source-defined and explicitly external dispatch. Reassigned and byref
bindings and arbitrary dynamic locals still use the old checker. Existing
typed dates, no-argument `hb_SToD`, `Date` and `CToD` are not changed.
No change to date arithmetic or `ft_Workdays`, and no claim about the original.
