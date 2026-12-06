PROCEDURE Main()
? CharSort("hello"), CharSort("hello", 1), CharSort("hello", 2), CharSort("abcdef", 2), CharSort("fedcba", 2), CharSort("fbedca", 2, 1), CharSort("fbedca", 2, 2)
? CharSort("cbafed", 3), CharSort("cbafedx", 2), CharSort("dcba", 1, 1, 0), CharSort("fbedca", 2, 1, 1), CharSort("fbedca", 2, 1, 2), CharSort("xfbedca", 2, 1, 1)
? "[" + CharSort("") + "]", "[" + CharSort("dcba", 0) + "]", "[" + CharSort("dcba", 1, 3) + "]", "[" + CharSort("dcba", 1, 9) + "]", CharSort("dcba", 1, 0), "[" + CharSort("zzab", 1, 1, 4) + "]", CharSort("zzab", 1, 1, 3)
? CharSort("zzba", 2, 1, 2), "[" + CharSort("zzba", 2, 1, 3) + "]", CharSort("zzbax", 2, 1, 2), "[" + CharSort("zzbax", 2, 1, 4) + "]", "[" + CharSort("cab", 4) + "]", CharSort("cab", 3), CharSort("cab", 2)
? CharSort("b1a1b0a0b2a2", 2, 1), CharSort("b9a1b0a0b2a2b5a5a3b4a4", 2, 1), CharSort("3b2b1b0b5a4a3a2a", 2, 1), CharSort("xb1a1b0a0", 2, 1, 1)
? CharSort("cab", 1.9), CharSort("cab", 2.9, 1), CharSort("cabd", 2, 2.9), CharSort("cab", NIL), CharSort(Chr(200) + Chr(10) + Chr(100)), CharSort("zdcba", 1, 1, 1)
RETURN
