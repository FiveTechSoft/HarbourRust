PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","t.dbf","DD",.F.,.T.)
   SET DELETED ON
   ? "set", Set( 11 )
   dbGoTop()
   ? "top", RecNo(), ID, Deleted(), Bof(), Eof()
   DO WHILE !Eof()
      ? "  at", RecNo(), ID
      dbSkip()
   ENDDO
   ? "end", RecNo(), Eof(), Bof()
   dbGoBottom()
   ? "bottom", RecNo(), ID
   dbSkip(-1)
   ? "back", RecNo(), ID, Bof()
   dbSkip(-1)
   ? "back", RecNo(), ID, Bof()
   dbSkip(-1)
   ? "back", RecNo(), ID, Bof()
   dbGoto(2)
   ? "goto2", RecNo(), ID, Deleted(), Eof()
   dbSkip()
   ? "skip", RecNo(), ID
   dbGoto(5)
   dbSkip(-1)
   ? "g5back", RecNo(), ID
   dbGoto(1)
   dbSkip(2)
   ? "skip2", RecNo(), ID
   dbSkip(5)
   ? "skip5", RecNo(), Eof()
   ? "cnt", LastRec()
   dbCloseArea()
RETURN
