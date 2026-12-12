STATIC value
PROCEDURE Main() // The alias must be rejected before entering the helper.
   STATIC linked
   value := "alpha"
   Store( @linked, value )
   ? linked
   RETURN
PROCEDURE Store( target, payload )
   target := payload
   RETURN
