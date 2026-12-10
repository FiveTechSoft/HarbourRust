FUNCTION Main()
   LOCAL beforeScreen
   beforeScreen := hb_gtInfo( 4, 12 )
   beforeScreen := hb_cdpSelect( "EN" )
   ? "x", MaxRow(), ValType( beforeScreen )
   RETURN NIL
