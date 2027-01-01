FUNCTION Main()
   LOCAL h := FCreate("fileio_seek.bin")
   ? FWrite(h, "HARBOURRUST")
   FCommit(h)
   ? FSeek(h, 0, 0)
   ? FReadStr(h, 3) == "HAR"
   ? FSeek(h, 2, 1)
   ? FReadStr(h, 2) == "UR"
   ? FSeek(h, -4, 2)
   ? FReadStr(h, 4) == "RUST"
   ? FSeek(h, 4294967296, 0)
   ? FSeek(h, 0, 1)
   ? FSeek(h, 0, 0)
   ? FClose(h)
RETURN NIL
