PROCEDURE Main()
   ? Pair()
   ? Pair()
RETURN
FUNCTION Pair()
   THREAD STATIC p := 1, q := 100
   p := p + 1
   q := q + 1
RETURN p + q
