#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharShl("a", @s))
   return nil
