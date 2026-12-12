STATIC ss
PROCEDURE Main() // STATIC lifetime and compilation-unit probe
 LOCAL kept, fromGet
 ss := "first"
 kept := ss
 fromGet := ReadSnapshot()
 ReplaceSaved()
 ? kept, fromGet, ss
 RETURN
FUNCTION ReadSnapshot()
 RETURN ss
PROCEDURE ReplaceSaved()
 ss := "other"
 RETURN
