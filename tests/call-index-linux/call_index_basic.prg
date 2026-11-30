FUNCTION F()
   LOCAL a := {}
   AAdd(a, 4)
   AAdd(a, 5)
RETURN a
FUNCTION G(k)
   LOCAL a := {}
   AAdd(a, k)
   AAdd(a, k + 1)
RETURN a
FUNCTION Main()
   LOCAL n := 2, k, t := 0
   ? F()[2]
   ? F()[n] + 1, G(10)[1] * 2, G(n)[G(0)[2] + 1]
   IF F()[1] == 4
      ? "four"
   ENDIF
   FOR k := 1 TO 2000000
      t := t + F()[1] + G(k)[2]
   NEXT
   ? t
RETURN NIL
