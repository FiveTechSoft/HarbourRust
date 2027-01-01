FUNCTION Main()
   LOCAL h := FCreate("fileio_win_read.bin")
   LOCAL s := Space(5)
   ? FWrite(h, "HARBOURRUST")
   ? FClose(h)
   h := FOpen("fileio_win_read.bin", 0)
   ? FRead(h, @s, 3)
   ? s == "HAR  "
   ? FRead(h, @s, 6)
   ? s == "BOURR"
   ? FReadStr(h, 8) == "ST"
   ? Len(FReadStr(h, 8))
   ? FRead(h, @s, 8)
   ? FRead(-1, @s, 2)
   ? FClose(h)
RETURN NIL
