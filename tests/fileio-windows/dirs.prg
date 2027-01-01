FUNCTION Main()
   LOCAL cAntes := CurDir()
   ? MakeDir("hr_b06_probe")
   ? DirChange("hr_b06_probe")
   ? Len(CurDir()) > Len(cAntes)
   ? DirChange("..")
   ? CurDir() == cAntes
   ? DirRemove("hr_b06_probe")
   ? DirRemove("hr_b06_probe")
RETURN NIL
