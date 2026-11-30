function main()
   local b
   private v1 := "A"
   b := {|v1| "t &v1."}
   ? eval(b, "Q")
return nil
