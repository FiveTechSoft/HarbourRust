PROCEDURE Main()
   ? TokenLower( "Hello, World, here I am!", ",", 3 )
   ? TokenLower( "Hello, World, here I am!", " W" )
   ? TokenUpper( "hello, world, here i am!", ",", 2 )
   ? TokenUpper( "hello, world, here i am!" )
   ? TokenUpper( "  ab  cd", " ", 0, 1 )
   ? TokenLower( "", "," ) + "|"
RETURN
