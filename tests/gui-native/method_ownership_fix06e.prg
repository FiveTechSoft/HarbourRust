// Harbour value semantics at the native GUI method boundary.
// Reproduce VMYSL's nested browse loop without a real database.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oDlg, oBrowse
   LOCAL oProbe := TProbeValue06e():New()
   LOCAL i := 0, j := 0, nResult := 0, nBefore := 0
   LOCAL cValue := "", cActual := ""
   LOCAL cFixed := "fijo"
   DEFINE DIALOG oDlg TITLE "Fix06e - cadenas por valor" SIZE 380,210
   IF !oDlg:IsValid()
      MsgStop("FAIL Fix06e: formulario")
      RETURN 1
   ENDIF
   @ 12,12 BROWSE oBrowse OF oDlg SIZE 340,150
   ADD COLUMN "A" OF oBrowse DATA "" WIDTH 150 ALIGN 0
   ADD COLUMN "B" OF oBrowse DATA "" WIDTH 150 ALIGN 0

   // No literal value at the SetCell position: infer an owned string.
   FOR i := 0 TO 1
      FOR j := 0 TO 1
         cValue := AllTrim(Str(i*10+j))
         oBrowse:SetCell(i,j,cValue)
         // Reuse the SAME variable and check both owners remain valid.
         oBrowse:SetCell(i,j,cValue)
         cActual := HB_CStr(oBrowse:GetCell(i,j))
         IF cActual != cValue .OR. Val(cValue) != i*10+j
            oDlg:Destroy()
            MsgStop("FAIL Fix06e: celda/cadena despues de SetCell")
            RETURN 1
         ENDIF
      NEXT
   NEXT

   // Two copies in one call, including a write to one formal parameter.
   // A named source must still be readable after the callee has returned.
   cValue := AllTrim(" dato ")
   nResult := oProbe:Pair(cValue,cValue)
   IF nResult != 1 .OR. cValue != "dato"
      oDlg:Destroy()
      MsgStop("FAIL Fix06e: dos argumentos / escritura privada")
      RETURN 1
   ENDIF
   nResult := oProbe:Literal(cFixed)
   IF nResult != 4 .OR. cFixed != "fijo"
      oDlg:Destroy()
      MsgStop("FAIL Fix06e: cadena literal local")
      RETURN 1
   ENDIF

   // The warm-up above has already initialized the objects and signatures.
   // Use --instrument --no-arena to check the allocator balance too.
   nBefore := hb_memcheck()
   FOR i := 1 TO 256
      nResult := oProbe:Pair(cValue,cValue)
      IF nResult != 1
         oDlg:Destroy()
         MsgStop("FAIL Fix06e: copias repetidas")
         RETURN 1
      ENDIF
   NEXT
   IF hb_memcheck() != nBefore .OR. cValue != "dato"
      oDlg:Destroy()
      MsgStop("FAIL Fix06e: balance de memoria o cadena original")
      RETURN 1
   ENDIF
   oDlg:Destroy()
   MsgInfo("PASS Fix06e: cadenas por valor, ciclos, celdas y memoria")
RETURN 0

CLASS TProbeValue06e
   METHOD New() CONSTRUCTOR
   METHOD Pair(cFirst,cSecond)
   METHOD Literal(cText)
ENDCLASS

METHOD New() CLASS TProbeValue06e
RETURN Self

METHOD Pair(cFirst,cSecond) CLASS TProbeValue06e
   cFirst := cFirst + "!"
RETURN Len(cFirst)-Len(cSecond)

METHOD Literal(cText) CLASS TProbeValue06e
RETURN Len(cText)
