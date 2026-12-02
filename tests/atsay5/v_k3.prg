PROCEDURE Main()
   LOCAL i, j := 0
   FOR i := 1 TO 20
      BEGIN SEQUENCE
         @ 2,3 SAY f()
      RECOVER
         j := j + 1
      END SEQUENCE
   NEXT
   @ 5,0 SAY "done"
   @ 6,0 SAY j
RETURN
FUNCTION f()
   @ 8,8 SAY g()
RETURN "x"
FUNCTION g()
   BREAK
RETURN "y"
