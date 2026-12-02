PROCEDURE Main()
   LOCAL i, a := 0, b := 0, c := 0, d := 0, e := 0
   FOR i := 1 TO 1000000
      a := a + i
      b := b + i * 3
      c := c + ( i - 500000 )
      d := d + a - c
      e := e + ( b - a ) * 2
   NEXT
   ? a, b, c, d, e
RETURN
