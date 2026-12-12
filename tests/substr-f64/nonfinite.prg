procedure Main()
 local x := 10000000000.0
 local huge := x ^ 40
 local invalid := (-2.0) ^ 0.5
 ? "[" + SubStr("ABC", huge) + "]", "[" + SubStr("ABC", (0.0 - huge), 2.0) + "]"
 ? "[" + SubStr("ABC", 1.0, huge) + "]", "[" + SubStr("ABC", invalid) + "]", "[" + SubStr("ABC", 1.0, invalid) + "]"
 return
