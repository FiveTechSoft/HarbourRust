# Linux `Time()` helper label

A comment hid the assembly label, so each Linux ELF path failed to link an
ordinary `Time()` call. Restoring that label makes the existing code and its
dependency on the TZ helper reachable. The instructions and clock behavior
are unchanged. This does not add `ft_SetTime()` or change another target.

The gate checks the baseline failure, the assembled helper, and real runs
with pinned Harbour under named TZif zones. Each exact stdout is checked
against its own host clock interval. It also checks user-function dispatch
and allocation balance after discarding and overwriting clock strings.
