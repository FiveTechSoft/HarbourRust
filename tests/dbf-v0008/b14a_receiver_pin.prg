// Regression for parameters with members introduced by a descendant.
#include "hbclass.ch"
CLASS TPinDatabase
   METHOD Connected()
ENDCLASS
METHOD Connected() CLASS TPinDatabase
RETURN 1
CLASS TPinDbf FROM TPinDatabase
   DATA nRecord INIT 7
   METHOD EnterArea()
ENDCLASS
METHOD EnterArea() CLASS TPinDbf
RETURN 3
CLASS TPinDerived FROM TPinDbf
   METHOD EnterArea()
ENDCLASS
METHOD EnterArea() CLASS TPinDerived
RETURN 4
CLASS TPinAdo FROM TPinDatabase
ENDCLASS
CLASS TPinLoader
   METHOD LoadDbf(oTable)
ENDCLASS
METHOD LoadDbf(oTable) CLASS TPinLoader
RETURN Int(oTable:EnterArea())
FUNCTION BaseOnly(oTable)
RETURN Int(oTable:Connected())
FUNCTION BaseThenChild(oTable)
   LOCAL nBase := Int(oTable:Connected())
RETURN nBase + Int(oTable:EnterArea())
FUNCTION ChildThenBase(oTable)
   LOCAL nChild := Int(oTable:EnterArea())
RETURN nChild + Int(oTable:Connected())
FUNCTION WriteLeaf(oTable)
   oTable:nRecord := 9
RETURN Int(oTable:nRecord)
FUNCTION Main()
   LOCAL oDbf := TPinDbf():New()
   LOCAL oDerived := TPinDerived():New()
   LOCAL oAdo := TPinAdo():New()
   LOCAL oLoader := TPinLoader():New()
   ? oLoader:LoadDbf(oDerived)
   ? BaseOnly(oAdo)
   ? BaseThenChild(oDbf), ChildThenBase(oDerived)
   ? WriteLeaf(oDbf), Int(oDbf:nRecord)
RETURN NIL
