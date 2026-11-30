#require "hbct"
function main()
   local s := "abcdef"
   p("CharAdd 1", CharAdd(s, "x"))
   p("CharAdd cycle", CharAdd("abcdef", hb_BChar(1)+hb_BChar(2)))
   p("CharAdd wrap", CharAdd(hb_BChar(250)+hb_BChar(255), hb_BChar(10)))
   p("CharAdd empty2", CharAdd("abc", ""))
   p("CharAdd empty1", CharAdd("", "abc"))
   p("CharAdd nil1", CharAdd(nil, "abc"))
   p("CharAdd nil2", CharAdd("abc", nil))
   p("CharAdd num", CharAdd("abc", 1))
   p("CharAdd noargs", CharAdd())
   p("CharAdd one", CharAdd("abc"))
   p("CharOr 1", CharOr("012345678", hb_BChar(1)))
   p("CharOr empty2", CharOr("abc", ""))
   p("CharOr nil2", CharOr("abc", nil))
   p("CharOr one", CharOr("abc"))
   p("CharAnd 1", CharAnd("012", hb_BChar(254)))
   p("CharAnd cyc", CharAnd("abcdef", hb_BChar(0xDF)+hb_BChar(0xFF)))
   p("CharAnd empty2", CharAnd("abc", ""))
   p("CharAnd empty1", CharAnd("", "a"))
   p("CharAnd nil", CharAnd(nil, nil))
   p("CharXor 1", CharXor("abcdef", "  "))
   p("CharNot", CharNot("abc"))
   p("AscPos def", AscPos("abc"))
   p("AscPos 1", AscPos("abc", 1))
   p("AscPos 0", AscPos("abc", 0))
   p("AscPos big", AscPos("abc", 4))
   p("AscPos neg", AscPos("abc", -1))
   p("AscPos empty", AscPos(""))
   p("AscPos nil", AscPos(nil))
   p("AscPos fl", AscPos("abc", 2.7))
   p("AscPos str2", AscPos("abc", "2"))
   p("ValPos x", ValPos("12x34"))
   p("ValPos 3", ValPos("12x34", 3))
   p("ValPos 0", ValPos("12x34", 0))
   p("ValPos empty", ValPos(""))
   p("ValPos nil", ValPos(nil))
   p("ValPos non", ValPos("abc"))
   return nil
procedure p(l, v)
   local t := ValType(v), x := ""
   if t == "C"
      x := hb_StrToHex(v)
   elseif t == "N"
      x := hb_ntos(v)
   elseif t == "U"
      x := "NIL"
   endif
   ?? l, t, "[" + x + "]"
   ?
   return
