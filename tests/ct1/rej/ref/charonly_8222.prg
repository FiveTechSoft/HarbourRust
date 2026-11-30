#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharOnly("ab", @s))
   return nil
