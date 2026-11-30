#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharShl(@s, 1))
   return nil
