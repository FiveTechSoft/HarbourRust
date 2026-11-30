#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharSub(@s, "b"))
   return nil
