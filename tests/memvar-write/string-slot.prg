PROC Main()
   LOCAL separate := "prefix" + Chr(0) + "end"
   M->stored := separate
   separate := "changed"
   ? M->stored == "prefix" + Chr(0) + "end", separate
RETURN
