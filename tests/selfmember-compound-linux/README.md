# selfmember-compound-linux

Own fixtures for `::name op= e` compound assignment on a `::` member, S10
(foreach2 line 86).

Harbour (oracle: pinned harbour/core 694428e1c12f726675b19324d62167fa77d68185,
`hbmk2 -gtstd`) compiles `::value += 2`, `::value -= 3`, `::value *= 4` and
prints 12 / 9 / 36 for member_compound.prg; hbc is output-identical
(member_compound.expected). The parser desugars `::name op= e` to
`::name := ::name op e`, the same as the local `x op= e` form (oracle
hk246).

`::name /= e` stays a NAMED rejection: Harbour division yields decimals
(oracle hk246) and the float/decimal design is parked (hk226-hk233).
member_slash_assign_rejected.prg pins the message.

- member_compound.prg               `::value += 2`, `-= 3`, `*= 4`, prints
- member_slash_assign_rejected.prg  `::value /= 2` compile rejection

Run: `python3 check.py /path/to/hbc`
- member_string_concat.prg        `::s += "cd"` on a string member (S11, C2)
