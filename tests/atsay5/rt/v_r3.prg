PROCEDURE Main()
   LOCAL c := -4
   @ 3,c SAY f()
   @ 8,0 SAY "end"
RETURN
FUNCTION f()
   @ 5,5 SAY "in"
RETURN "out"
