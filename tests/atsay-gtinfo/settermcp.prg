FUNCTION Main()
   LOCAL beforeScreen
   beforeScreen := hb_setTermCP( "EN" )
   ? "x", MaxRow(), ValType( beforeScreen )
   RETURN NIL
