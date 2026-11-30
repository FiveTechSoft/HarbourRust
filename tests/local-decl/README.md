# LOCAL/STATIC declarations after a statement or inside a block: declared false accept (M-B)

Harbour refuses to compile a LOCAL or STATIC that follows an executable statement of the same function, and a LOCAL
declared inside a nested block (IF, FOR, FOR EACH, DO WHILE ...): error E0004. Measured with the oracle
(ld01-ld05, ld08-ld10; PRIVATE and PUBLIC count as executable statements, ld03). Accepted by Harbour: REQUEST,
EXTERNAL, PARAMETERS and FIELD before or between LOCALs (ld06), and all declarations first (ld07).

hbc accepts all the refused forms and runs them. This package adds NO rule: it pins the behaviour as a declared
false accept (a program Harbour does not compile builds with hbc), each with a Harbour capture (E0004) and hbc's
pinned output in expected/*.hbc-output.txt.

Why no rule: a strict rule was built and measured (branches mb-strict, local only). Rejecting every refused form
broke 78 manifest programs, 8 more own programs outside the manifest (tests/foreach-static 5, tests/vas 2,
tests/round-bb 1) and tests/vas/programs/branch_lifetime.prg, which tests branch-local lifetimes with a LOCAL
inside IF on purpose. Keeping loop bodies and function-level interleaving accepted (the admitted extension used by
tests/arena, see the docstring of tests/arena/check_regress.py) still rejected branch_lifetime. Rewriting those
ownership/lifetime tests was ruled out, so the strict rule is not shipped. Cost of that rule, as measured on the
78 manifest programs with loop bodies kept: 20 unchanged, 12 hoistable, 14 already negatives, 32 runtime tests
turned into negatives.

    python tests/local-decl/check.py --compiler target/release/hbc --hbmk2 /path/to/hbmk2
