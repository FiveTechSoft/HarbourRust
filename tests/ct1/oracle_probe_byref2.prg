#require "hbct"
function main()
   local s := "abcabc", t := "abab", r
   r := CharRepl("ab", @s, "xy")
   ? "ref", s, r
   r := CharRepl("ab", t, "xy")
   ? "val", t, r
   r := CharRepl("ab", @t, "xy", .T.)
   ? "ref T", t, r
   s := "abcd"
   r := CharSub(@s, "a")
   ? "sub ref", hb_StrToHex(s), hb_StrToHex(r)
   s := "abab"
   r := WordRem("ab", @s)
   ? "wr ref", s, r
   s := "abab"
   r := WordOne(@s)
   ? "w1 ref", s, r
   return nil
