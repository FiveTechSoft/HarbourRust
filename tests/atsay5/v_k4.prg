PROCEDURE Main()
   LOCAL i, j := 0
   FOR i := 1 TO 20
      @ 3,0 SAY h( i )
   NEXT
   @ 5,0 SAY j
RETURN
FUNCTION h( n )
   BEGIN SEQUENCE
      @ 9,9 SAY g()
   RECOVER
      n := n + 1
   END SEQUENCE
RETURN n
FUNCTION g()
   BREAK
RETURN "y"
