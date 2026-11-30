THREAD STATIC named rejection (THREADSTATIC1).

Oracle (hbmk2 -gtstd) accepts THREAD STATIC at module level and inside a function, in upper, lower and mixed case, and a list of names. Each thread gets its own copy. This compiler has no per-thread statics; treating it as STATIC would share one copy and miscompile programs with threads without a sound, so it stops with a named message. Controls: plain STATIC and a variable called `thread` still compile and equal the oracle.
Captures: ctl_static.oracle, thread_assign.oracle and rej/*.oracle are oracle outputs of the same programs (trailing whitespace stripped).
Run: bash tests/threadstatic/check.sh ./hbc
