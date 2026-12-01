PROCEDURE Main()
   SET DEVICE TO PRINTER
   ? PRow(), PCol()
   DevOut( "p" )
   SET DEVICE TO SCREEN
   ? "d", PRow(), PCol()
RETURN
