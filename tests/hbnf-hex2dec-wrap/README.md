# Standalone hbnf hexadecimal adapter

The generated adapter uses the existing native Linux counted-byte converter.
It preserves the signed result of modulo-64-bit conversion instead of raising
an overflow from the old arithmetic loop. Explicit source or external names
are left on their previous dispatch paths. Other compilation profiles keep
the previous adapter. Calls without a string still follow the compiler's
prior error behavior; this gate covers the intact original with a supplied
argument, not equivalence of the Harbour interactive error prompt.

Run `check.py --compiler NEW --baseline BASE --hbmk2 PINNED_HBMK2 --core PINNED_CORE --output NEW_DIRECTORY`.
The original and its oracle dependency must match the repository's pinned
inventory. The gate runs both Linux ELF backends and records the commands,
raw channels and exit statuses. It compares excluded modes to the baseline.
