#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharXor(@s, "b"))
   return nil
