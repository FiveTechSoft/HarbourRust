#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oForm, oBrowse, nRows
   LOCAL oTable := TDBFTable():New()
   oTable:cFileName := "tests/gui-native/products_v3.dbf"
   IF !oTable:Open()
      ? oTable:LastError()
      RETURN 1
   ENDIF
   DEFINE FORM oForm TITLE "HarbourRust DBF" SIZE 620, 300
   @ 15, 15 BROWSE oBrowse OF oForm SIZE 570, 215
   oBrowse:AddColumn("Clave", "", 100, 0)
   oBrowse:AddColumn("Producto", "", 250, 0)
   oBrowse:AddColumn("Precio", "", 135, 1)
   oTable:GoTo(2)
   nRows := oBrowse:LoadDbf(oTable)
   ? nRows
   ? oTable:RecNo()
   oTable:Close()
   ACTIVATE FORM oForm
RETURN NIL
