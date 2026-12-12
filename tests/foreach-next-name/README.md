# Optional name on FOR EACH NEXT

FOR EACH now uses the existing numeric FOR rule for `NEXT name`. The
suffix does not name a loop, bind a variable or invoke a routine. Parsing
still closes the innermost loop. No change to iteration or restoration,
including DESCEND, multiple iterators, LOOP and EXIT. Bare END and NEXT
are unchanged; END with a name and NEXT with an expression or list remain
outside this cut. Harbour can ignore expressions too; these stay rejected.

The MIT gate compares both ELF paths to fresh Harbour and to the existing
bare form. It exercises mixed numeric/FOR EACH nesting, closing a loop
with a different iterator's name, restored values, and a suffix that
matches a function which would print if it ran. No census change.

```sh
python3 tests/foreach-next-name/check.py --compiler /path/hbc --baseline /path/base-hbc \
  --hbmk2 /path/hbmk2 --output /new/output
```
