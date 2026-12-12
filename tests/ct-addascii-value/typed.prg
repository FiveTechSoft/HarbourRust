procedure MAIN ( )
 local a := "Kite", b := "Kite", c := "Kite", saved := ""
 CSetRef(.F.)
 ? SubStr(AddAscii(@a,1,1),1,2), a
 ? Len(AddAscii(@b,1,1)), b
 saved := AddAscii(@c,1,1)
 ? saved, c
 return
