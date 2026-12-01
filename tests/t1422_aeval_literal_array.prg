// AEval on an array LITERAL as the first argument (AEVAL2): evaluated once into a hidden local.
// Output equals the oracle capture.
function main()
   AEval({ 7, 8 }, {|x| QOut(x)})
   AEval({ 7, 8, 9 }, {|x,i| QOut(x, i)}, 2, 1)
   AEval({ 5, 6 }, {|x| QOut(x)}, -1)
   AEval({ 5, 6 }, {|x| QOut(x)}, 1, 0)
   AEval({ 5, 6, 7 }, {|x,i| QOut(x, i)}, 0)
   return nil
