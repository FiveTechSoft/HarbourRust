PROCEDURE Bidirectional()
   LOCAL h := FCreate( "data-mode-test" ), observer
   ? FWrite( h, "ABCDE" ), FClose( h )

   h := FOpen( Lower( "DATA-MODE-TEST" ), 1 + 1 )
   ? h >= 0, FError()
   observer := FOpen( "data-mode-test", 2 )
   ? observer >= 0, FError()
   ? FReadStr( h, 2 ), FError()
   ? FWrite( h, "xyz" ), FError()
   ? FReadStr( h, 1 ), FError()
   ? FReadStr( observer, 10 ), FClose( observer )
   ? FClose( h ), FError()

   h := FOpen( "data-mode-test" + Chr( 0 ) + "ignored", 2 )
   ? FReadStr( h, 10 ), FClose( h )
   h := FOpen( "no-such-input", 2 )
   ? h < 0, FError()
   h := FOpen( ".", 2 )
   ? h < 0, FError()
   RETURN
