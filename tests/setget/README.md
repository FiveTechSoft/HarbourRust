# SETGET family: ACCESS/ASSIGN virtual class members

Oracle: the bundled `hbmk2` binary run on own clean-room fixtures, one case
per program, `-gtstd`, stdin closed, timeouts. Captures have trailing blanks
stripped (`sed 's/[ \t]*$//'`), like the other family gates. No Harbour
source was read for this family.

## Positive probes (compile + output equals the oracle capture)

- `sg_acc`  ACCESS-only virtual member, read routes to the getter.
- `sg_asg`  ASSIGN-only virtual member, write routes to the setter.
- `sg_pair` ACCESS+ASSIGN pair on one name.
- `sg_inh`  virtual members inherited by a subclass.
- `sg_meth2` ACCESS/ASSIGN `METHOD m` clause routing to declared out-of-line
  methods.
- `sg_self` setter calling a sibling method of the same object.
- `sg_two`  two virtual members on one class.
- `sg_multi` two classes using the same virtual name independently.
- `sg_def`  bare `ACCESS v` / `ASSIGN v` route to methods `v` / `_v`.

## Named rejections (hbc declines loudly; oracle behaviour recorded)

- `sg_ro`: write to an ACCESS-only member. Harbour raises BASE/1005 at run
  time (error dialog; headless probe hangs, rc=124, labelled observation).
  hbc: compile-time rejection naming BASE/1005.
- `sg_wo`: read of an ASSIGN-only member. Harbour raises BASE/1004 (same
  headless-hang observation). hbc: compile-time rejection naming BASE/1004.
- `sg_meth`: `ACCESS v METHOD m` where `m` is declared INLINE in the class.
  Harbour fails the program at link time (undefined `HB_FUN_P_GETV`,
  observed on the original probe). hbc: named rejection.
- `sg_chain`, `sg_selfrw`, `sg_comp`: reading a virtual member into Dyn
  arithmetic (`o:v := o:v + 1`, `::v := ::v + 1`, `o:v += 1`). Harbour runs
  them; hbc applies the existing covered LIMIT (FD1) screen for Dyn
  arithmetic outside a Dyn-aware consumer, the same screen plain Dyn
  arithmetic already gets.
- `sg_str`: owned string value (concatenation temporary or Dyn local) into a
  setter parameter retained in a string-typed member. Harbour runs it; hbc
  applies the existing argument-boundary rule for callee-retained string
  parameters (literal strings pass). The diagnostic renders both types as
  "a string"; that rendering predates this family.

- `sg_apar`: parameterized `ACCESS v(x)`. Harbour routes the read with
  arguments and prints 14; hbc: named rejection, outside this increment.

## Run

    bash tests/setget/check.sh ./hbc

## SETGET1b (review complement)

Answers to the six review items, each with its probe:

1. Dyn receiver (unknown class) with a virtual member: not measured here;
   the DYNSEND front owns dynamic receivers. Probing found no admitted
   shape that constructs a Dyn slot holding an object (probe sgb1: the
   `iif` screen requires both branches to share a scalar type and rejects
   Obj-vs-Obj before any member access).
2. HIDDEN virtual: hbc already rejects at compile time with the existing
   named scope message (probe sgb2, "from here raises a Harbour scope
   violation at run time (BASE/41"); the oracle build compiles and raises
   the BASE/41 dialog at run time (headless observation, rc=124).
   PROTECTED: not measured.
3. Child class redeclaring only the ACCESS side of a pair: compiles and
   matches the oracle capture exactly (probe sgb3, output 105): the child
   getter overrides, the parent setter is inherited.
4. Assignment value of a virtual write (`x := o:v := 5`): the oracle
   build accepts it; hbc rejects at parse time with "trailing tokens
   after expression" (probe sgb4). Loud, not silent; the message is
   generic, not dedicated to this shape.
5. SETGET_SEND (thread_local): the probed scenario (setter with a typed
   parameter, RHS call passing an object as argument 1, probe sgb5p) is
   still rejected by the object-boundary screen (the New-forwarding
   variant). A control build with the SETGET_SEND exemption removed shows
   sg_selfrw is the only suite probe that consumes the exemption; the
   synthetic self-send consumes the flag it set itself. No tested
   user-level call shape reaches the boundary screen at argument 1 during
   a virtual-write RHS, so no leaked-consumption producer is known;
   unreachability of a leak is not proven.
6. Wording: `sg_ro`/`sg_wo` are compile-time rejections where Harbour
   compiles and fails at run time (declared limit, not parity). The
   DATA-name collision and ACCESS/ASSIGN form rejections other than
   `sg_apar` are declared gaps; the collision message now names its
   oracle probe (sgb6: Harbour compiles and prints 2, the ACCESS route
   shadows the DATA on read). The 518-program asm zero-DIFF control does
   not exercise ACCESS/ASSIGN; it only bounds unrelated edits.
