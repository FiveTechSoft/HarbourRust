# Retired: --hash-logical-case

HCASE1 made the logical hash CaseMatch contract the default, so the opt-in flag is obsolete. It is still accepted, prints a warning on stderr and changes nothing.

`default_identity.py` checks that: four root sources on four targets (Linux, Windows, Mach-O Intel, Mach-O ARM64) give the same assembly and executable bytes with and without the flag.

The old behavior probes, the lifetime loops and the shape controls moved to `tests/hcase1/` (`check.sh`).

Run:

    python3 tests/hash-logical-case/default_identity.py --compiler ./hbc --output /new/identity
