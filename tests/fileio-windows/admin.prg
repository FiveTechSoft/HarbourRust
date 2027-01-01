FUNCTION Main()
   LOCAL n
   FErase("hr_b04_a.tmp")
   FErase("hr_b04_b.tmp")
   n := FCreate("hr_b04_a.tmp")
   ? n >= 0
   ? FError()
   ? FClose(n)
   ? File("hr_b04_a.tmp")
   ? FRename("hr_b04_a.tmp", "hr_b04_b.tmp")
   ? FError()
   ? File("hr_b04_a.tmp")
   ? File("hr_b04_b.tmp")
   ? FErase("hr_b04_b.tmp")
   ? FError()
   ? FErase("hr_b04_b.tmp")
   ? FError() != 0
   n := FOpen("hr_b04_b.tmp")
   ? n == -1
   ? FError() != 0
RETURN NIL
