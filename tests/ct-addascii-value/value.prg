procedure MAIN ( )
 local a := "Kite"
 ? CSetRef(.F.)
 ? AddAscii(a,1,1), a
 ? CSetRef(.T.)
 ? AddAscii(a,-1,1), a
 ? AddAscii(a,7,90), a
 return
