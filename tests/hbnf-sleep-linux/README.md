# hbnf sleep with a single duration

In the existing native Linux profile, a direct `ft_Sleep(duration)` uses
existing idle sleep with the same duration and returns NIL. The argument
is evaluated normally. This is limited to checked numbers and the existing
numeric Val result; it does not implement hbnf's optional initial-clock
argument or enable idle tasks, threads, macros, or another target.
Source overrides and EXTERNAL dispatch win; an idle-sleep provider override
prevents selection of the fallback.

The unchanged hbnf example and its dependency run against pinned Harbour.
The clock text is checked within each process's own interval. Independent
monotonic bounds check that positive waits occur, without pretending the
implementations have the same scheduler granularity at zero or above it.
