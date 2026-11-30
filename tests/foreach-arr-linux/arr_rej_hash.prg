FUNCTION Main()
   LOCAL h := { "k1" => 10, "k2" => 20 }
   LOCAL x
   FOR EACH x IN h
      ? ValType( x:__enumbase() ), Len( x:__enumbase() )
   NEXT
RETURN NIL
