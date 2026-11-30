PROCEDURE Main()
   LOCAL d, x
   x := { 1, 2, 3 }
   d := 1
   FOR d := 1 TO 3
      d := d + 0.5
      ? x[ d ]
   NEXT
RETURN
