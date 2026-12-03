PROCEDURE Main()
   LOCAL h := {=>}, k, i
   k := hb_HKeys(h)
   ? "empty", ValType(k), Len(k)
   h["delta"] := 4
   h["alpha"] := 1
   h["Charlie"] := 3
   h["bravo"] := 2
   k := hb_HKeys(h)
   ? "ins", ValType(k), Len(k)
   FOR i := 1 TO Len(k)
      ? i, k[i], h[k[i]]
   NEXT
   h["alpha"] := 10
   k := hb_HKeys(h)
   ? "overwrite", Len(k), k[1], k[2], k[3], k[4]
   hb_HDel(h, "delta")
   k := hb_HKeys(h)
   ? "del", Len(k), k[1], k[2], k[3]
   h["delta"] := 44
   k := hb_HKeys(h)
   ? "readd", Len(k), k[1], k[2], k[3], k[4]
   k[1] := "zzz"
   ? "indep", k[1], hb_HHasKey(h, "alpha"), hb_HHasKey(h, "zzz"), Len(h)
   FOR EACH i IN hb_HKeys(h)
      ? "fe", i
   NEXT
RETURN
