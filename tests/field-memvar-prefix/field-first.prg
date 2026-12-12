PROC Main()
   LOCAL marker := 4
   FIELD country IN unknown_alias
   MEMVAR testvalue
   PRIVATE testvalue := 17
   ? marker, testvalue
RETURN
