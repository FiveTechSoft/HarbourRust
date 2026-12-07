PROCEDURE Main()
   LOCAL a := { 0, 0, 0 }
   LOCAL b := { .F., .F. }
   a[1] := a[3] := 9
   b[1] := b[2] := .T.
   ? a[1], a[2], a[3]
   ? b[1], b[2]
   a[2] := a[1] := a[3] := 4
   ? a[1], a[2], a[3]
RETURN
