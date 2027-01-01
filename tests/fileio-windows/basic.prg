FUNCTION Main()
   LOCAL h := FCreate("fileio_win_probe.bin")
   ? h != -1
   ? FWrite(h, "HARBOURRUST")
   ? FClose(h)
   h := FOpen("fileio_win_probe.bin", 0)
   ? h != -1
   ? FClose(h)
   h := FOpen("fileio_win_probe.bin", 2)
   ? h != -1
   ? FClose(h)
   ? FClose(-1)
RETURN NIL
