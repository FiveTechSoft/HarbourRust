STATIC s
PROCEDURE Main() // STATIC lifetime and compilation-unit probe
   s := "ret"
   ? "[" + Get() + "]"
   ? ValType( s ), "[" + s + "]"
   RETURN
FUNCTION Get()
   RETURN s
