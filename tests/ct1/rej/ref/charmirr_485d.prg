#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharMirr(@s))
   return nil
