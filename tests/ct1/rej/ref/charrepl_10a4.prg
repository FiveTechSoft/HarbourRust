#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharRepl("ab", @s, "xy"))
   return nil
