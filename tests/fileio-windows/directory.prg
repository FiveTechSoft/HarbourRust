FUNCTION Main()
   LOCAL aFiles := Directory("hr_b06b1_probe/*.bin")
   LOCAL aEmpty := Directory("hr_b06b1_probe/*.missing")
   LOCAL i
   ? Len(aFiles)
   FOR i := 1 TO Len(aFiles)
      ? aFiles[i,1]
      ? aFiles[i,2]
   NEXT
   ? Len(aEmpty)
RETURN NIL
