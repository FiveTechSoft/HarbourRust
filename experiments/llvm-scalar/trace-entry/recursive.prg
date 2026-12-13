FUNCTION Tree(n)
IF n < 2
   RETURN n+1
ENDIF
RETURN Tree(n-1) + Tree(n-2)
PROCEDURE Main()
LOCAL i := 0, s := 0
WHILE i < 10
   s := s + Tree(26 + i)
   i++
ENDDO
? s+0
RETURN
