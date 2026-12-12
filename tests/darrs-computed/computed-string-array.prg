PROCEDURE Main() // The key-buffer pattern uses computed byte strings.
   LOCAL keys := { Replicate(Chr(0), 2), "key", "" }
   ? Len(keys[1]), ValType(keys[2]), Len(keys[3])
   RETURN
