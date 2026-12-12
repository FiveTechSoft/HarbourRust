STATIC slot
PROCEDURE Main() // Check that the local name does not activate string mode.
   LOCAL slot
   slot := "local shadow"
   ? slot
   ShowNumber()
   RETURN
FUNCTION NumberSource()
   RETURN 37
PROCEDURE ShowNumber()
   slot := NumberSource()
   ? slot
   RETURN
