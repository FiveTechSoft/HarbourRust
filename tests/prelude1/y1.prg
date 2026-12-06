PROCEDURE Main()
? FT_Hex2Dec("FF"), FT_Hex2Dec("ff"), FT_Hex2Dec(""), FT_Hex2Dec("1G"), FT_Hex2Dec("FFFFFFFF"), FT_Hex2Dec("0x10"), FT_Hex2Dec("a"), FT_Hex2Dec("100"), FT_Hex2Dec("1FFFFFFFFF"), FT_Hex2Dec(" 1F"), FT_Hex2Dec("1F "), FT_Hex2Dec("0"), FT_Hex2Dec("00000001")
? FT_Dec2Bin(5), FT_Dec2Bin(255), FT_Dec2Bin(0), FT_Dec2Bin(256), FT_Dec2Bin(-1), FT_Dec2Bin(1), FT_Dec2Bin(128), FT_Dec2Bin(300), FT_Dec2Bin(2.7), FT_Dec2Bin(-5), FT_Dec2Bin(127), FT_Dec2Bin(65535)
? FT_At2("a", "banana"), FT_At2("a", "banana", 3), FT_At2("a", "banana", 0), FT_At2("a", "banana", 5), FT_At2("a", "banana", 9), FT_At2("na", "banana", 2), FT_At2("A", "banana", 1, .F.), FT_At2("A", "banana", 2, .T.)
? FT_At2("", "banana", 1), FT_At2("a", "", 1), FT_At2("ana", "banana", 2), FT_At2("ana", "banana", 1), FT_At2("aa", "aaaa", 2), FT_At2("aa", "aaaa", 3), FT_At2("A", "banana"), FT_At2("A", "banana", 1, .T.)
? FT_At2("a", "BANANA", 1, .T.), FT_At2("a", "BANANA", 1, .F.), FT_At2("a", "BANANA", 1), FT_At2("a", "banana", NIL), FT_At2("a", "banana", -1), FT_At2("ana", "bananana", 3), FT_At2("ana", "bananana", 9)
? FT_FindITH("a", "banana", 1), FT_FindITH("a", "banana", 0), FT_FindITH("A", "banana", 2), FT_FindITH("A", "banana", 2, .T.), FT_FindITH("a", "banana", 9), FT_FindITH("an", "banana", 2), FT_FindITH("", "banana", 1), FT_FindITH("aa", "aaaa", 2)
? FT_FindITH("A", "banana", 1), FT_FindITH("A", "banana", 1, .F.), FT_FindITH("a", "BANANA", 1, .T.), FT_FindITH("a", "BANANA", 1, .F.), FT_FindITH("a", "banana", -1), FT_FindITH("ana", "banana", 1), FT_FindITH("ana", "banana", 2), FT_FindITH("ana", "bananana", 2), FT_FindITH("ana", "bananana", 3)
RETURN
