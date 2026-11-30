#require "hbct"
function main()
   local s := "abcdef"
   ? hb_StrToHex(CharMix(@s, "xy"))
   return nil
