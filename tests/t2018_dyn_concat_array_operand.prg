// PERF6 (review 7 condition, array half): an ARRAY cannot reach a Dyn
// concat operand today - assigning it to an untyped local is rejected at
// compile time, so the tag-8 arm of the concat drop never sees a borrowed
// payload. Pinned as a compile rejection.
PROCEDURE Main()
   LOCAL d, x
   LOCAL arr[3]
   arr[1] := 1
   d := arr
   x := "s"
   ? d + x
   RETURN
