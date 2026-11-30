#require "hbct"
function main()
   local n := -9223372036854775807 - 1, m := 9223372036854775807
   ? AscPos("abc", n), ValPos("123", n), AscPos("abc", m), ValPos("123", m)
   ? AscPos("abc", -9223372036854775807), AscPos("abc", 0)
   return nil
