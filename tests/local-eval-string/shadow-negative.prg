PROCEDURE Main() // Local Eval result probes start here.
   LOCAL integer := {| item | item + 1 }
   ? Eval(integer, 17)
   RETURN

FUNCTION Eval(ignored, value)
   HB_SYMBOL_UNUSED(ignored)
   RETURN value + 100
