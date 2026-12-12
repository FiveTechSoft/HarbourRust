PROCEDURE Main() // Closed repetition preserves arbitrary byte values and size.
   LOCAL messages := { "start", Replicate(hb_BChar(221), 50), Replicate(hb_BChar(205), 50), "" }
   LOCAL keys := { Replicate(hb_BChar(11), 20), "key", Replicate(hb_BChar(170), 131), Replicate(Chr(0), 2) }
   ? Len(messages[2]), Asc(SubStr(messages[2], 1, 1)), Len(messages[4])
   ? Len(keys[1]), Len(keys[3]), Asc(SubStr(keys[4], 1, 1)), keys[2]
   RETURN
