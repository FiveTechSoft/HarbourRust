PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","TIORD",.F.,.F.)
   ordListAdd("td3.ntx")
   FieldPut(1, hb_DateTime(2026,12,12,1,2,3,4))
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,123)), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,12,1,2,3,4)), RecNo(), "|"
   dbGoTop()
   ? RecNo(), TF, "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","ts.dbf","TIORQ",.F.,.F.)
   ordListAdd("td3.ntx")
   ? dbSeek(hb_DateTime(2026,12,12,1,2,3,4)), RecNo(), "|"
   dbGoTop()
   ? RecNo(), TF, "|"
   dbCloseArea()
RETURN
