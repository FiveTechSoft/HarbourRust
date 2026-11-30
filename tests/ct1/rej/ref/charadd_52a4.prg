#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharAdd(@s, "b"))
   return nil
