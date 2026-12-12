# Optional single name after NEXT

Ordinary numeric FOR now accepts `NEXT` followed by one identifier. The
name is ignored: it can be unknown, name an outer counter, or look like a
keyword. The innermost FOR closes exactly as it does with bare `NEXT`.
No expression is compiled or evaluated and bare END is unchanged. The
same name rule now applies to FOR EACH; see `tests/foreach-next-name`. Harbour accepts some extra expression forms and ignores their
effects; this patch does not admit them. A comma-separated list is rejected
by both compilers.

The MIT gate checks positive cases against fresh Harbour builds and a
bare NEXT control, preserving nested loop order, LOOP and negative steps.
The pinned `keywords.prg` is checked for compilation only. It still fails
at its unrelated dotted-token diagnostic and is not counted as admitted.

```sh
python3 tests/for-next-name/check.py --compiler /path/hbc --baseline /path/base-hbc \
  --hbmk2 /path/hbmk2 --core /path/harbour --output /new/output
```
