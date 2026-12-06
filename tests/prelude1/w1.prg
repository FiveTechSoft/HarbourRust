PROCEDURE Main()
? WordRepl("AB", "xxABxxABxx", "CD"), WordRepl("AB", "xABxxABxx", "CD"), WordRepl("AB", "xxABxxABxx", "CD", .T.), WordRepl("AB", "ABAB", "CD"), WordRepl("AB", "ABAB", "C"), WordRepl("AB", "ABAB", "CDE")
? "[" + WordRepl("", "ABAB", "CD") + "]", "[" + WordRepl("AB", "", "CD") + "]", WordRepl("ABC", "ABCABC", "XY"), WordRepl("AB", "ABABAB", "CD", .F.), WordRepl("AB", "AABB", "CD")
? WordRepl("AA", "AAAA", "BC"), WordRepl("AA", "AAAAA", "BC"), WordRepl("AA", "AAAAA", "BC", .T.), WordRepl("AA", "xAAAAA", "BC"), WordRepl("AA", "xAAAAA", "BC", .T.)
? WordRepl("AB", "ABAB", "CD", .T.), WordRepl("ab", "ABAB", "CD"), WordRepl("A", "AAAA", "CD"), WordRepl("AB", "ABAB", ""), WordRepl("AB", "ABABA", "CD"), WordRepl("AB", "A", "CD")
? WordRepl("AB", "BABAB", "CD", .T.), WordRepl("AB", "BABAB", "CD", .F.), WordRepl("AB", "ABABAB", "CD", .T.)
RETURN
