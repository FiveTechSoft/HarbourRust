PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","TIORD",.F.,.F.)
   ordListAdd("td1.ntx")
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), TF
      dbSkip()
   ENDDO
   ? "fin", "|"
   dbGoBottom()
   ? RecNo(), TF, "|"
   dbSkip(-1)
   ? RecNo(), TF, "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,123)), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,123), .F., .T.), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,122)), RecNo(), "|"
   dbCloseArea()
RETURN
