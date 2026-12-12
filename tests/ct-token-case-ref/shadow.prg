procedure MAIN ( )
 local phrase := "unchanged"
 ? CSetRef( .T. )
 ? TokenLower( @phrase ), phrase
 return
function TokenLower( inputValue )
 inputValue := "local implementation"
 return 23
