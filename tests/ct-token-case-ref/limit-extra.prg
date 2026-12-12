procedure MAIN ( )
 local phrase := "First Second"
 CSetRef( .T. )
 TokenLower( @phrase, " " )
 ? phrase
 return
