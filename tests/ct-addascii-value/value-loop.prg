procedure MAIN ( )
 local cell := "Bark", n := 0, result
 CSetRef(.T.)
 cell := hb_BChar(0) + "Q" + hb_BChar(255)
 for n := 1 to 700
  result := AddAscii(cell,-2147483648,1)
  result := AddAscii(cell,2147483647,3)
 next
 ? hb_StrToHex(cell), result == (hb_BChar(0) + "Q" + hb_BChar(254))
 return
