PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","T",.F.,.F.)
   INDEX ON TF TO ts9
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,122)), Found(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,124), .T.), Found(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,123), .T., .T.), Found(), RecNo(), "|"
   ? dbSeek(CToD("12/10/2026")), Found(), RecNo(), "|"
   ? "fin|"
   dbCloseArea()
RETURN
