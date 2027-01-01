// Demonstration of the new controls only. No real authentication.
// A real application must validate against its account store.
STATIC nPassword := 0
STATIC nForm := 0

FUNCTION ValidateDemo()
   LOCAL cPassword
   cPassword := HB_CStr(UI_GetProp(nPassword,"cText"))
   IF Empty(cPassword)
      MsgStop("Escribe la clave de demostracion.")
      HrGuiFocus(nPassword)
      RETURN 0
   ENDIF
   // Do not compare against a hardcoded production password.
   UI_SetProp(nPassword,"cText","")
   MsgInfo("Campo comprobado. No se ha autenticado ninguna cuenta.")
RETURN 0

FUNCTION Main()
   LOCAL b
   GuiSetTheme("KMANAGER")
   nForm := Int(UI_FormNew("Prueba de controles de acceso", 420, 240))
   UI_LabelNew(nForm,"Usuario",20,20,120,24)
   UI_EditNew(nForm,"",150,20,230,28)
   UI_LabelNew(nForm,"Clave",20,62,120,24)
   nPassword := Int(UI_PasswordEditNew(nForm,"",150,62,230,28))
   b := UI_ButtonNew(nForm,"Comprobar",150,120,130,34)
   UI_OnEvent(b,"OnClick",{ || ValidateDemo() })
   UI_FormRun(nForm)
RETURN NIL
