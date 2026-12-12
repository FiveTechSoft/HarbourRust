PROC Main()
   LOCAL positive := 9007199254740993
   LOCAL negative := -9007199254740993
   LOCAL two := 2
   LOCAL minusTwo := -2
   LOCAL maximum := 9223372036854775807
   LOCAL minimum := -9223372036854775807 - 1
   LOCAL maxNear := 9223372036854775806
   LOCAL one := 1
   ? positive%two, positive%minusTwo, negative%two, negative%minusTwo
   ? maximum%two, minimum%two, minimum%maximum
   ? maximum%maxNear, maximum%one, minimum%one, Int(maximum%maxNear)
RETURN
