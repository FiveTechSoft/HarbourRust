// Un `local` sin inicializar cuyo primer uso es una asignacion incondicional:
// el NIL no llega a observarse y la ranura arranca sin valor.
function main()
    local n
    n := 1
    ? n
return nil
