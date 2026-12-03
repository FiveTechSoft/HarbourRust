PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {1}
   ASize(a, 2)
      SWITCH a[2]
      CASE 1
         ? "one"
      OTHERWISE
         ? "oth"
      ENDSWITCH
      ? "no error"
   ? "after"
RETURN
