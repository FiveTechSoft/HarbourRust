PROCEDURE Main()
? CSetAtMupa(.T.)
? WordRepl("aa", "1aaaa", "ba", .T.), WordRepl("aa", "1aaaa", "ba"), WordRepl("aa", "aaaaa", "ba", .T.), WordRepl("aa", "aaaaa", "ba"), WordRepl("AB", "xxABxxABxx", "CD", .T.), WordRepl("AB", "ABABAB", "CD")
? CSetAtMupa(.F.)
? WordRepl("aa", "1aaaa", "ba", .T.), WordRepl("aa", "1aaaa", "ba"), WordRepl("aa", "aaaaa", "ba", .T.), WordRepl("aa", "aaaaa", "ba")
? CSetAtMupa()
RETURN
