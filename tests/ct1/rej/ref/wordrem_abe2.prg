#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(WordRem("ab", @s))
   return nil
