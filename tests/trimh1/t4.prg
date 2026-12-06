PROCEDURE Main()
   LOCAL h := { "k" => " gray " }, d
   d := h[ "k" ]
   ? "|" + Trim( d ) + "|"
   ? "|" + LTrim( d ) + "|"
   RETURN
