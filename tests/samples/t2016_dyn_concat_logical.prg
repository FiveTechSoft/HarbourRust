// PERF6 (review 7 condition): two Dyn LOGICAL operands reach the concat
// dispatch with their own tags instead of the NIL the snapshot used to
// substitute. Harbour raises BASE/1081; the PoC prints the registered
// failure text on stderr and exits 1 (same as before the borrow change).
// Not a manifest row: the Windows text differs and needs a Windows
// capture (see tests/expectations/rt1/t218_nil_typeerr.windows.out).
PROCEDURE Main()
   LOCAL a, b, c
   a := .T.
   b := .F.
   c := a + b
   ? c
   RETURN
