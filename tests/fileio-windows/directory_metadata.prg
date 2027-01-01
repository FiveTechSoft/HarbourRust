FUNCTION Main()
   LOCAL aFiles := Directory("hr_b06b1_probe/*.bin")
   LOCAL aHidden := Directory("hr_b06b1_probe/*.hid", "H")
   LOCAL aDefault := Directory("hr_b06b1_probe/*.hid")
   ? Len(aFiles)
   IF Len(aFiles) == 1
      ? aFiles[1,1]
      ? aFiles[1,2]
      ? aFiles[1,3]
      ? aFiles[1,4]
      ? aFiles[1,5]
   ENDIF
   ? Len(aHidden)
   ? Len(aDefault)
RETURN NIL
