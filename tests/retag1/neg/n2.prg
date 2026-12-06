PROCEDURE Main()
   ? CountBack( Date(), 2 )
   RETURN
FUNCTION CountBack( when, n )
   LOCAL out := Date()
   Year( when )
   DO WHILE n > 0
      when := 9
      n := n - 1
   ENDDO
   out := when
   RETURN out
