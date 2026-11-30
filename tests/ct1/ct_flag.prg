#require "hbct"
function main()
   local a := 3, b := 3, c := 4, t := .T., f := .F., s := "abc  ", w := "abcdefgh"
   ps("m a==b", CharMirr(s, a == b))
   ps("m a==c", CharMirr(s, a == c))
   ps("m a<c", CharMirr(s, a < c))
   ps("m a>c", CharMirr(s, a > c))
   ps("m not", CharMirr(s, !t))
   ps("m and", CharMirr(s, t .and. f))
   ps("m or", CharMirr(s, f .or. t))
   ps("m fn", CharMirr(s, yes()))
   ps("m fn no", CharMirr(s, no()))
   ps("m len", CharMirr(s, Len(s) > 4))
   ps("m mod", CharMirr(s, ismod(7)))
   t := f
   ps("m modvar", CharMirr(s, t))
   t := a == b
   ps("m assigned", CharMirr(s, t))
   ps("w a==b", WordSwap(w, a == b))
   ps("w a==c", WordSwap(w, a == c))
   ps("w not", WordSwap(w, !f))
   ps("w fn", WordSwap(w, yes()))
   ps("w fn no", WordSwap(w, no()))
   ps("w var", WordSwap(w, t))
   ps("w at", WordSwap(w, hb_BAt("c", w) == 3))
   return nil

function yes()
   return .T.
function no()
   return .F.
function ismod(n)
   return n % 2 == 1

procedure ps(l, v)
   ? l, "[" + hb_StrToHex(v) + "]"
   return
