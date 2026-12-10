PROCEDURE ProbeTextGtCallResults()
   LOCAL x
   x := hb_gtInfo( HB_GTI_CODEPAGE, 255 )
   OutErr("codepage " + ValType(x) + IIF(x == NIL, " .T.", " .F.") + hb_eol())
   x := hb_gtInfo( HB_GTI_FONTWIDTH, 6 )
   OutErr("font width " + ValType(x) + IIF(x == NIL, " .T.", " .F.") + hb_eol())
   x := hb_gtInfo( HB_GTI_FONTSIZE, 12 )
   OutErr("font size " + ValType(x) + IIF(x == NIL, " .T.", " .F.") + hb_eol())
   x := hb_gtInfo( HB_GTI_DESKTOPROWS )
   OutErr("desktop rows " + ValType(x) + IIF(x == NIL, " .T.", " .F.") + hb_eol())
   x := hb_gtInfo( HB_GTI_DESKTOPCOLS )
   OutErr("desktop cols " + ValType(x) + IIF(x == NIL, " .T.", " .F.") + hb_eol())
RETURN
