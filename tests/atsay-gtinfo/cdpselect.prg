FUNCTION Main()
   LOCAL beforeScreen
   beforeScreen := hb_cdpSelect( "EN" )
   ? "x", MaxRow(), ValType( beforeScreen )
   RETURN NIL
