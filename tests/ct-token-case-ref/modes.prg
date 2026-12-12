procedure MAIN ( )
 local phrase := "EAST, West", blank := "", snapshot
 ? CSetRef( .F. )
 ? TokenLower( @phrase ), phrase
 snapshot := TokenUpper( @phrase )
 ? snapshot, phrase
 ? TokenLower( @blank ), Len( blank )
 CSetRef( .T. )
 ? TokenLower( @phrase ), phrase, snapshot
 ? TokenUpper( @blank ), Len( blank )
 ? TokenLower( "EAST, West" )
 return
