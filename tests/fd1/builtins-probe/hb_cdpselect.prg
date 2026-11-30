PROCEDURE Main()
   LOCAL aa := { 1, 2, 3 }
   LOCAL hh := { 1 => 2 }
   LOCAL x := hb_cdpselect( "EN" )
   QOut( ValType( x ) )
   IF ValType( x ) == "N"
      QOut( x )
   ENDIF
RETURN
