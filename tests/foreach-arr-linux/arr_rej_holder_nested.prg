FUNCTION Main()
   LOCAL a := {}
   LOCAL x, b, n := 0
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      IF n == 0
         DO WHILE n < 1
            IF .T.
               b := x:__enumbase()
            ENDIF
            n++
         ENDDO
      ENDIF
   NEXT
   ? n
RETURN NIL
