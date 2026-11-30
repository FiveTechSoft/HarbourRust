#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(WordOnly("ab", @s))
   return nil
