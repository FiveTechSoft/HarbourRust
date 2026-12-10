FUNCTION Main()
   LOCAL cp, width, size, desktopRows, desktopCols
   cp := hb_gtInfo( 25, 255 )
   width := hb_gtInfo( 5, 6 )
   size := hb_gtInfo( 4, 12 )
   desktopRows := hb_gtInfo( 20 )
   desktopCols := hb_gtInfo( 21 )
   ? ValType( cp ) + ValType( width ) + ValType( size ) + ;
     ValType( desktopRows ) + ValType( desktopCols )
   ? "rows =", hb_ntos( MaxRow() + 1 )
   ? "cols =", hb_ntos( MaxCol() + 1 )
   @ 3, 4 SAY "hi"
   RETURN NIL
