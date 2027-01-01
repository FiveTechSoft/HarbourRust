// Must fail: owning string capture is not part of scoped integer ABI.
FUNCTION Main()
   LOCAL f, b, cText := ""
   f := UI_FormNew("Reject capture",300,160)
   b := UI_ButtonNew(f,"Reject",20,20,100,25)
   UI_OnEvent(b,"OnClick",{|| Len(cText)})
   UI_FormDestroy(f)
RETURN 0
