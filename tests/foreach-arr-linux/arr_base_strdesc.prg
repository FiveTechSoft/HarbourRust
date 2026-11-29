FUNCTION Main()
   LOCAL a := { "aa", "bb" }
   LOCAL x
   FOR EACH x IN a DESCEND
      ? ValType( x ), ValType( x:__enumbase() ), Len( x:__enumbase() )
   NEXT
RETURN NIL
