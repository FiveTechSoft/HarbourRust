#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharRll(@s, 1))
   return nil
