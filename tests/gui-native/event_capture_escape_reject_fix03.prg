// A captured block stored in an arbitrary variable, then forwarded,
// remains outside the scoped native direct-literal ABI.
FUNCTION Main()
   LOCAL f, b, n := 0
   LOCAL action := {|| n + 1}
   f := UI_FormNew("Reject escape",300,160)
   b := UI_ButtonNew(f,"Reject",20,20,100,25)
   UI_OnEvent(b,"OnClick",action)
   UI_FormDestroy(f)
RETURN 0
