PROCEDURE Main()
   LOCAL aa := { 1, 2, 3 }
   LOCAL hh := { 1 => 2 }
   LOCAL x := aeval( aa,{|x| x } )
   QOut( ValType( x ) )
   IF ValType( x ) == "N"
      QOut( x )
   ENDIF
RETURN
