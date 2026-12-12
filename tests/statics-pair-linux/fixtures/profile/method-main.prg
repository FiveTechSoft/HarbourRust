STATIC marker := 73
PROCEDURE Main() // Read a method and the entry module's own constant.
   LOCAL example := UnitProbe():New()
   ? marker, example:Read()
   RETURN
