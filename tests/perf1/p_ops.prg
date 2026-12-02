PROCEDURE Main()
   LOCAL a := 7, b := 3, c := 2.5, d := "x", e := 9223372036854775807, i, n := 0
   ? a + b, a - b, a * b, a / b, a % b
   ? a + c, c - a, c * b, c / a
   ? d + "y", Len( d + d )
   ? a < b, a > b, a <= b, a >= b, a == b, a != b
   FOR i := 1 TO 5
      n := n + i * a - b
      n := n - ( i + b ) * 2
   NEXT
   ? n
   ? e - 1
   ? -a + b, a - -b
   RETURN
