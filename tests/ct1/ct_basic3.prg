#require "hbct"
function main()
   local e := "", s := hb_BChar(1) + hb_BChar(255) + hb_BChar(129) + hb_BChar(170), n, k := 3
   for n := -17 to 17
      ? n, hb_StrToHex(CharShl(s, n)), hb_StrToHex(CharShr(s, n)), hb_StrToHex(CharRll(s, n)), hb_StrToHex(CharRlr(s, n))
   next
   ps("Shl var", CharShl(s, k))
   ps("Shl comp", CharShl(s, k + 6))
   ps("Shl big", CharShl(s, 100))
   ps("Shr big", CharShr(s, 100))
   ps("Rll big", CharRll(s, 100))
   ps("Shl empty", CharShl(e, 3))
   ps("Rlr empty", CharRlr(e, 3))
   ps("Odd", CharOdd("1A2B3C4D5"))
   ps("Odd even len", CharOdd("1A2B"))
   ps("Odd 1", CharOdd("a"))
   ps("Odd empty", CharOdd(e))
   ps("Even", CharEven(" 1 2 3 4 "))
   ps("Even 1", CharEven("a"))
   ps("Even empty", CharEven(e))
   ps("Even 2", CharEven("ab"))
   ps("Mix", CharMix("ABC", "123"))
   ps("Mix2", CharMix("ABCDE", "12"))
   ps("Mix3", CharMix("AB", "12345"))
   ps("Mix e2", CharMix("HELLO", e))
   ps("Mix e1", CharMix(e, "123"))
   ps("Mix 1", CharMix("A", "123"))
   ps("Nest", CharOdd(CharMix("abc", "xyz")))
   return nil

procedure ps(l, v)
   ? l, "[" + hb_StrToHex(v) + "]"
   return
