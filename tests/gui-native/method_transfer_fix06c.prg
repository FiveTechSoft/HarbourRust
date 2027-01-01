// Reproduces the object + Int(DATA) parameter boundary of VMYSL.
// Also tests an owned string that has no literal at the same call position.
#include "hbclass.ch"

FUNCTION Main()
   LOCAL oMenu := TProbeMenu06c():New()
   LOCAL nResult := 0
   nResult := oMenu:Run()
   IF nResult == 7 .AND. Int(oMenu:nQueries) == 7
      MsgInfo("PASS Fix06c: objeto, enteros calculados y cadena propia")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix06c: argumentos de metodos")
RETURN 1

CLASS TProbeMenu06c
   DATA nQueries INIT 3
   DATA nValid INIT 1
   DATA nTotal INIT 49
   METHOD New() CONSTRUCTOR
   METHOD Run()
   METHOD Update(nQueries, nValid, nTotal)
ENDCLASS
METHOD New() CLASS TProbeMenu06c
RETURN Self
METHOD Run() CLASS TProbeMenu06c
   LOCAL oSelf := Self
   LOCAL oManager := TProbeManager06c():New()
   LOCAL nResult := 0
   nResult := oManager:Open(oSelf, Int(::nQueries), Int(::nValid), Int(::nTotal))
RETURN nResult
METHOD Update(nQueries, nValid, nTotal) CLASS TProbeMenu06c
   ::nQueries := Int(nQueries)
   ::nValid := Int(nValid)
   ::nTotal := Int(nTotal)
RETURN 0

CLASS TProbeManager06c
   DATA oMenu
   DATA nQueries INIT 0
   DATA nValid INIT 0
   DATA nTotal INIT 0
   METHOD New() CONSTRUCTOR
   METHOD Open(oMenu, nQueries, nValid, nTotal)
   METHOD Publish()
ENDCLASS
METHOD New() CLASS TProbeManager06c
RETURN Self
METHOD Open(oMenu, nQueries, nValid, nTotal) CLASS TProbeManager06c
   ::oMenu := oMenu
   ::nQueries := Int(nQueries)
   ::nValid := Int(nValid)
   ::nTotal := Int(nTotal)
   ::Publish()
   ::oMenu := NIL
RETURN Int(::nQueries)
METHOD Publish() CLASS TProbeManager06c
   LOCAL oViewer := TProbeViewer06c():New()
   LOCAL cProfile := ""
   LOCAL nResult := 0
   cProfile := AllTrim(" perfil ")
   nResult := oViewer:Receive(Int(::nQueries), cProfile, Int(::nValid), Int(::nTotal))
   ::nQueries := nResult
   ::oMenu:Update(Int(::nQueries), Int(::nValid), Int(::nTotal))
RETURN 0

CLASS TProbeViewer06c
   DATA nQueries INIT 0
   DATA nValid INIT 0
   DATA nTotal INIT 0
   METHOD New() CONSTRUCTOR
   METHOD Receive(nQueries, cProfile, nValid, nTotal)
ENDCLASS
METHOD New() CLASS TProbeViewer06c
RETURN Self
METHOD Receive(nQueries, cProfile, nValid, nTotal) CLASS TProbeViewer06c
   LOCAL c := ""
   ::nQueries := Int(nQueries)
   ::nValid := Int(nValid)
   ::nTotal := Int(nTotal)
   c := HB_CStr(cProfile)
   IF c == "perfil" .AND. Int(::nQueries) == 3 .AND. Int(::nValid) == 1 .AND. Int(::nTotal) == 49
      RETURN Int(::nQueries)+4
   ENDIF
RETURN 0
