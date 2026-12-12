procedure MAIN ( )
 local phrase := "One, Two Three", turnIdx := 0
 CSetRef( .T. )
 for turnIdx := 1 to 600
  TokenLower( @phrase )
  TokenUpper( @phrase )
 next
 CSetRef( .F. )
 ? TokenLower( @phrase ), phrase
 return
