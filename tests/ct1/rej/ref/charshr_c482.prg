#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharShr(@s, 1))
   return nil
