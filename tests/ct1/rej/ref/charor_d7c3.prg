#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharOr(@s, "b"))
   return nil
