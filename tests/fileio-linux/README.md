# Typed synchronous file I/O, Linux x86-64

Original MIT probes. Harbour is an external oracle, never linked or copied.

Implemented signatures: FCreate(path) or FCreate(path, 0), FOpen(path) and FOpen(path, 2), FWrite(fd,string),
FClose(fd), FReadStr(fd,literal_count). Paths and write payloads are typed
strings. Handles are integers or integer-valued Dyn variables, checked at
runtime by the existing integer guard. Other Dyn values/conversions, byref
FRead, optional attributes/modes/write counts and other platforms are outside
this increment. FReadStr count is a literal from 1 through 1048576. Zero was
observed to abort the oracle, so zero, negative and dynamic sizes are rejected.

FCreate opens read-write with create/truncate and 0666 subject to the process
umask. FOpen opens read-only. Descriptor/error values come from the OS, never
from assumed fixed handle numbers. Errors return -1 (open/create), 0 (write),
false (close), or empty string (read). Read consumes the requested bytes or
short read, but the result ends at its first NUL. Paths use first-NUL semantics.
No shell, default-path lookup, text encoding conversion or FError state.

The gate runs every positive from independent fresh directories, compares
stdout/stderr/status and all data-file bytes, sizes and modes, and exercises
internal/external assembler plus an inherited-descriptor variant. It checks
the pinned, unchanged external tests/fileio2.prg source hash. Memory checks
measure candidate allocation growth after warm-up, not Harbour allocation.
A nested array argument in FWrite is checked against Harbour: the call
mutates the caller's array even when the write handle is invalid. The nested
hash ownership negative and profile/argument limits must fail closed.

Run:

```
python3 tests/fileio-linux/check.py --compiler /absolute/hbc \
  --hbmk2 /absolute/hbmk2 --harbour-core /absolute/core --output /new/output
```

`FOpen(path, 2)` is the literal read/write mode without sharing flags. It
neither creates nor truncates a file; reads and writes share one position.
The gate checks close/reopen, final bytes, and missing-path errors. Other
explicit modes and sharing/locking are still outside this increment.

An explicit zero `FCreate` attribute (`FC_NORMAL`) is the default.
It changes neither open flags nor permissions; other attributes are not admitted.
