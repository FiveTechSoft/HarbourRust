#require "hbct"
function f3()
   return 3
function big()
   return 4294967299
function main()
   local s := hb_BChar(1)+hb_BChar(255)+hb_BChar(129)+hb_BChar(170), n := 4294967299, m := 2147483648, k := -4294967299, q := 2147483651
   ? hb_StrToHex(CharShl(s, f3())), hb_StrToHex(CharShr(s, f3())), hb_StrToHex(CharRll(s, f3())), hb_StrToHex(CharRlr(s, f3()))
   ? hb_StrToHex(CharShl(s, n)), hb_StrToHex(CharShr(s, n)), hb_StrToHex(CharRll(s, n)), hb_StrToHex(CharRlr(s, n))
   ? hb_StrToHex(CharShl(s, m)), hb_StrToHex(CharShr(s, m)), hb_StrToHex(CharRll(s, m)), hb_StrToHex(CharRlr(s, m))
   ? hb_StrToHex(CharShl(s, k)), hb_StrToHex(CharShr(s, k)), hb_StrToHex(CharRll(s, k)), hb_StrToHex(CharRlr(s, k))
   ? hb_StrToHex(CharShl(s, q)), hb_StrToHex(CharShr(s, q)), hb_StrToHex(CharRll(s, q)), hb_StrToHex(CharRlr(s, q))
   ? hb_StrToHex(CharShl(s, big())), hb_StrToHex(CharShr(s, big())), hb_StrToHex(CharRll(s, big())), hb_StrToHex(CharRlr(s, big()))
   ? hb_StrToHex(CharShl(s, n + 1)), hb_StrToHex(CharShr(s, n * 2)), hb_StrToHex(CharRll(s, n - 1)), hb_StrToHex(CharRlr(s, -n))
   return nil
