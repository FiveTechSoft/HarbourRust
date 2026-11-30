# memvar-decl-linux

Own fixtures for the bare `MEMVAR a, b, c` declaration statement, S13
(census re-scan: codebl2, get, getblock, menuto, omacro, speedstr and
switch all stopped on it), amended for the C2 review.

Oracle: pinned harbour/core 694428e1c12f726675b19324d62167fa77d68185,
`hbmk2 -gtstd`. Every .expected byte-matches its oracle capture.

Positive (output-identical to the oracle):
- memvar_decl.prg            bare MEMVAR + PUBLIC/PRIVATE creation (mv1: 10 x)
- memvar_public_read.prg     MEMVAR declares, PUBLIC creates, read prints 42 (mm5)
- memvar_public_born_false.prg  PUBLIC without init is born .F. (mm7)
- memvar_ident.prg           `memvar` is an ordinary identifier: LOCAL memvar,
  `memvar++`, prints 2 (mm1/mm4 family; `memvar := 1`, `memvar[1] := x`,
  `memvar()` take the generic identifier arm, never the declaration arm)
- memvar_isolation.prg       PARSE_MEMVARS resets per function: m_q is a
  MEMVAR binding in Main and a clean LOCAL in probefn, whose
  RECOVER USING m_q compiles (reset evidence; the clears live at each
  function boundary in the parse driver). Prints 7 then 4.

Rejections (named, oracle-measured):
- memvar_init_rejected.prg   `MEMVAR m_c := 5`: Harbour also rejects (mv2,
  hbmk2 rc=6); hbc keeps its family message.
- memvar_late_rejected.prg   MEMVAR after an executable statement:
  Harbour E0004 (mm8); hbc matches with a named compile rejection.
- memvar_recover_rejected.prg  the declaration is observable: a
  MEMVAR-declared name trips the RECOVER-must-be-LOCAL gate; without
  the declaration the same name would not (discriminating case).

Runtime error (compiles; oracle-identical at runtime):
- memvar_never_created.prg  reading a declared-but-never-created name:
  Harbour compiles and raises BASE/1003 "Variable does not exist" at
  RUNTIME (mm6); since amendment 2 hbc matches exactly - it compiles and
  raises the same BASE/1003 naming M_Y, exit 1. The amendment-1
  compile-time rejection is withdrawn.

Run: `python3 check.py /path/to/hbc`


## Amendment 2 (C2 re-review, gaps A and B)

A. The real MEMVAR pattern - a name declared MEMVAR in one function and
   CREATED by PRIVATE/PUBLIC in another - now compiles and resolves
   through the runtime memvar scope. `Stmt::MemvarUse` registers the
   name as a Dyn off==0 slot (reads hrmacro_lookup, writes
   cg_memvar_put) without creating anything. Fixtures
   memvar_caller_read (oracle prints 15) and memvar_caller_write
   (write-through; oracle prints 11) are byte-identical to the oracle.
   Consequence: reading a never-created MEMVAR name is no longer a
   compile rejection - it compiles and raises Harbour's BASE/1003
   "Variable does not exist" at runtime, exactly like the oracle
   (fixture memvar_never_created; the previous registered divergence
   is withdrawn). The 7 census files were re-compiled with this
   binary and all still advance past MEMVAR to independent next
   blockers (codebl2 line 14 codeblock captures, get line 12 At,
   getblock line 16 identifier-led, menuto line 5 include inkey.ch,
   omacro line 17 macro M1 limit, speedstr line 15 STATIC initializer,
   switch line 54 case literal E0055).

B. PRIVATE and PUBLIC are executable in Harbour (oracle mb1-mb3: bare
   PRIVATE, PRIVATE with initializer and PUBLIC all raise E0004 before
   a later MEMVAR; LOCAL and STATIC do not, mb4/mb5). The E0004 guard
   now admits only Local/Static/MemvarUse before MEMVAR; fixture
   memvar_after_private_rejected pins it.

Minor: memvar_isolation_rev runs the isolation scenario with probefn
declared BEFORE Main; oracle-identical (prints 7, 4).
