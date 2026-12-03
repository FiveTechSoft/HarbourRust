function Main()
   F1(F0(), 2)
   ? "done"
return nil
function F0()
   ? "in f0"
return 7
function F1(a,b)
   ? "in f1", a+b
return a+b
