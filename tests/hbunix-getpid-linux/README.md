# Current process ID on native Linux

`posix_getpid()` is a direct zero-argument Linux x86-64 builtin. It
returns the caller's operating-system process ID, without invoking
another process. It does not replace user functions or EXTERNAL symbols.
Macros, threads, arguments, indirect calls and other targets remain out
of scope. The Linux syscall's scratch registers are preserved locally.

The gate runs the intact example with the pinned Harbour POSIX C unit
and both ELF paths. It verifies each program's exact stdout for its
independently recorded PID, plus stderr and exit status. This is not a
claim that different processes emit identical raw bytes. There is no
census change.
