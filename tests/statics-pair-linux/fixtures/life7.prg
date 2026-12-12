STATIC ss
PROCEDURE Main() // STATIC lifetime and compilation-unit probe
 ss := "first"
 ? ss + ReplaceSaved()
 ? ss
 RETURN
FUNCTION ReplaceSaved()
 ss := "later"
 RETURN "next"
