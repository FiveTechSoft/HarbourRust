function main()
private s:="Hello", n:=5
OutStd("p", Chr(10))
// Wrong arity: Left with 1 arg
OutStd(&('Left(s)'), Chr(10))
// Wrong arity: Right with 3 args
OutStd(&('Right(s,2,3)'), Chr(10))
// Wrong type: Left with numeric first arg
OutStd(&('Left(n,2)'), Chr(10))
// Wrong type: Right with numeric first arg
OutStd(&('Right(n,2)'), Chr(10))
return nil