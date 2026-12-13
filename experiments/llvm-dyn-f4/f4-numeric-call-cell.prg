procedure Main()
local a := 1000000000, z := 0, computed := 0, big := 9223372036854775807
local q := 9007203549708287, promoted := 0, saved := 0, exact := 9007203549708288
computed := a + z
? a
saved := EchoCell(a)
? saved
? a
? computed
saved := EchoCell(computed)
? saved
promoted := big + 2
promoted := promoted - q
promoted := promoted - big
? promoted
saved := EchoCell(promoted)
? saved
? saved + exact
? saved + 3
? promoted
return

function EchoCell(value)
local held := value
? value
value := 0
return held
