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
