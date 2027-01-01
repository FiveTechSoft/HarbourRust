// Shared GUI helper: one native password edit, one optional reveal button.
// Include once in the application until library linking is available.
FUNCTION GuiTogglePassword(nEdit,nButton)
   IF PasswordVisibility(nEdit,2) == 1
      ControlSet(nButton,"cText","Ocultar")
   ELSE
      ControlSet(nButton,"cText","Mostrar")
   ENDIF
   ControlFocus(nEdit)
RETURN 0

FUNCTION GuiResetPassword(nEdit,nButton)
   PasswordVisibility(nEdit,0)
   ControlSet(nButton,"cText","Mostrar")
   ControlSet(nEdit,"cText","")
   ControlFocus(nEdit)
RETURN 0
