# hbnf station status on native Linux

The pinned Harbour oracle returns numeric zero for `_ft_NWKStat()` on
Linux. This direct zero-argument fallback is confined to native Linux
without threads or macros. It does not detect or simulate NetWare, or
replace the public `ft_NWLStat` function. Extra arguments and indirect
calls remain outside scope; user definitions and EXTERNAL take priority.

The gate compares the unmodified driver and PRG dependency in both ELF
modes with the pinned Harbour build that also links the C dependency.
It checks direct calls, type, repeated calls, overrides and exclusions.
No census entries are changed.
