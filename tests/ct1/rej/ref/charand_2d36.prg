#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharAnd(@s, "b"))
   return nil
