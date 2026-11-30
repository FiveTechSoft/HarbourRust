# refeval-send-linux

Own fixtures for the `(@x)` (reference-evaluated) message receiver, S7/S8.

Harbour (oracle: pinned harbour/core 694428e1c12f726675b19324d62167fa77d68185,
`hbmk2 -gtstd`) accepts `(@x)` only as a message receiver, compiles every
message sent through it, and fails each one at runtime: BASE/1004 "No
exported method" for calls and DATA reads, BASE/1005 "No exported variable"
for `(@o):v := 5`, and a chained `(@o):a:b` fails at the first send.

hbc compiles the same six shapes and raises its own type error with callstack
at runtime (rc=1, empty stdout, no panic). The error TEXT diverges from
Harbour's BASE/1004/1005 wording - registered divergence, not a message
match. Argument/side-effect evaluation order also diverges: Harbour evaluates
the receiver and arguments before raising, hbc raises before evaluating them;
this only shows in programs that abort anyway.

- send_statement.prg   `(@o):touch()` alone on a line
- send_if.prg          `(@o):touch()` inside an IF
- send_method_body.prg `(@o):touch()` inside a method body
- send_assign.prg      `(@o):hits := 5`
- send_chained.prg     `? (@o):child:hits` (fails at the first send)
- send_print.prg       `? (@o):hits` as a print item

Rejected fixtures (S9, C2): a valid `(@o):hits := 5` must not skip the
checks that follow it in the block. Each pairs the assign with a trailing
offence that keeps its normal compile rejection:
- send_assign_then_undef_rejected.prg   -> "undefined variable `nosuchvar`"
- send_assign_then_moved_rejected.prg   -> "use of moved value `s`"
- send_assign_then_badtype_rejected.prg -> "type mismatch in assignment to `x`"

Run: `python3 check.py /path/to/hbc`
