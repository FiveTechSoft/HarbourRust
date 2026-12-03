PROCEDURE Main()
   LOCAL h := {=>}, r
   r := hb_HSetCaseMatch(h, .F.)
   ? ValType(r), r
   r := hb_HSetCaseMatch(h, 0)
   ? ValType(r), r
RETURN
