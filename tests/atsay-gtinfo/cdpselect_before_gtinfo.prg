FUNCTION Main()
   LOCAL beforeScreen
   beforeScreen := hb_cdpSelect( "EN" )
   beforeScreen := hb_gtInfo( 4, 12 )
   ? "x", MaxRow(), ValType( beforeScreen )
   RETURN NIL
