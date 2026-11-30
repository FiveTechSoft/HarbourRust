#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharRem("a", @s))
   return nil
