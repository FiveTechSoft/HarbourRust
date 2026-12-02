PROCEDURE Main()
   LOCAL c := 90
   @ 3,c SAY f()
   @ 8,0 SAY "end"
RETURN
FUNCTION f()
   @ 5,5 SAY "in"
RETURN "out"
