STATIC s
PROCEDURE Main() // STATIC lifetime and compilation-unit probe
   ? ValType( s ), s
   s := "a"
   ? ValType( s ), "[" + s + "]"
   s := "abcdef"
   ? ValType( s ), "[" + s + "]", Len( s )
   s := NIL
   ? ValType( s ), s
   s := 123
   ? ValType( s ), s
   s := "back"
   ? ValType( s ), "[" + s + "]"
   RETURN
