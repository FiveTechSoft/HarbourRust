# Standalone hbnf system-memory compatibility result

Native Linux accepts the direct zero-argument call and returns the same
conventional-memory sentinel as the pinned Harbour Linux target. This is
not a RAM query. Source definitions, EXTERNAL declarations and indirect
calls are outside this fallback. Other targets and the existing macro and
thread profiles keep the old resolution rules.

`check.py --compiler NEW --baseline BASE --hbmk2 PINNED_HBMK2 --core PINNED_CORE --output NEW_DIR`
compares raw channels and status in both ELF backends and verifies the
explicit dependency and the unchanged boundary cases.
