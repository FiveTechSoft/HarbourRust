PROCEDURE Main() // Local Eval result probes start here.
   LOCAL integer := {| item | item + 5 }
   LOCAL logical := {| item | item > 5 }
   LOCAL nothing := {|| OutStd("called") }
   ? Eval(integer, 10)
   ? Eval(logical, 1), Eval(logical, 10)
   ? Eval(nothing)
   RETURN
