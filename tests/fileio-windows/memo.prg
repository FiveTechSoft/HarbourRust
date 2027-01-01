FUNCTION Main()
   LOCAL cPath := "fileio_memo_probe.bin"
   LOCAL cData := "ABC" + Chr(0) + "XYZ"
   ? MemoWrite(cPath, cData)
   ? Len(MemoRead(cPath))
   ? Hb_MemoRead(cPath) == cData
   ? Hb_MemoWrit(cPath, "SHORT")
   ? MemoRead(cPath) == "SHORT"
   ? MemoWrite(cPath, "")
   ? Len(MemoRead(cPath))
   ? FErase(cPath)
   ? Len(MemoRead(cPath))
RETURN NIL
