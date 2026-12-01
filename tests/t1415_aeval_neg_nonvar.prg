// neg: AEval on the RESULT OF A CALL as first argument is still a named limit (element type unknown:
// "codeblock arguments must be integers"); the oracle accepts it. An array LITERAL is accepted since AEVAL2 (t1422).
function main()
   AEval(F(), {|x,i| x })
   return nil

function f()
   local r := { 1, 2 }
   return r
