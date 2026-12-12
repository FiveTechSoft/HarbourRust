PROCEDURE Main() // A source function is not the reviewed native helper.
   LOCAL cells := { Replicate("a", 2), "b" }
   ? cells[1]
   RETURN

STATIC FUNCTION Replicate(a, n)
   RETURN a + Chr(n)
