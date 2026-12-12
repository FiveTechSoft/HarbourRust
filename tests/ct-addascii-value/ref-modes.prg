procedure MAIN ( )
 local a := "Kite"
 CSetRef(.F.)
 ? ValType(AddAscii(@a,1,1)), a
 CSetRef(.T.)
 ? ValType(AddAscii(@a,-1,1)), a
 return
