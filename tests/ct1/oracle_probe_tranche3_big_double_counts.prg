#require "hbct"
function main()
   local s := hb_BChar(1)+hb_BChar(255)+hb_BChar(129)+hb_BChar(170)
   ps("Shl 3", CharShl(s, Val("1E10")))
   ps("Shl 4", CharShl(s, Val("3E9")))
   ps("Shl 5", CharShl(s, -Val("3E9")))
   ps("Rll 6", CharRll(s, Val("1E10")))
   ps("Rll 7", CharRll(s, Val("3E9")))
   ps("Rll 2^31+3", CharRll(s, 2147483651.0))
   ps("Rlr 9", CharRlr(s, Val("1E19")))
   ps("Rll 10", CharRll(s, Val("1E300")))
   ps("Rll nan", CharRll(s, Val("1E300")*Val("1E300")-Val("1E300")*Val("1E300")))
   ps("Shr 12", CharShr(s, Val("1E300")))
   return nil
procedure ps(l, v)
   ? l, ValType(v), iif(ValType(v)=="C", hb_StrToHex(v), "")
   return
