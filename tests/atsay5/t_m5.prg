STATIC s := 5
PROCEDURE Main( a )
   LOCAL n := 2
   @ 1,1 SAY "ab"
   @ 3,2 TO 5,6
   s := s + n
RETURN s * iif( a == NIL, 1, 2 )
