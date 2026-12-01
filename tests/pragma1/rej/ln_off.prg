#pragma linenumber=off
FUNCTION Main()
   QOut(ProcLine(), ProcName())
   F()
RETURN NIL
STATIC PROCEDURE F()
   QOut(ProcLine(), ProcName(), ProcLine(1))
RETURN
