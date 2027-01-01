# V0008 B01C2 B02B fix01

Extraer en la raíz del proyecto con B01C2_B02B instalado. El compilador acepta
igualdad exacta entre Dyn y Bool en ambos órdenes. Reutiliza el manejo de tipos
en ejecución. Se conserva la validación de lReadOnly en TDBFTable y gate.ps1.

Desde CMD en la raíz del proyecto

    cargo build --release && powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\dbf-v0008\gate.ps1

Prueba adicional independiente desde CMD

    .\target\release\hbc.exe tests\dbf-v0008\logical_exact.prg logical_exact.exe --target=windows -Igui && .\logical_exact.exe

Resultado esperado en cuatro líneas, .T. .F. .F. .T.

Verificado en Linux con cargo build --release. Los nueve programas de gate.ps1
y logical_exact compilaron para PE64. En Linux se ejecutaron classes_table y
logical_exact con sus salidas esperadas. Pendiente ejecución en Windows.
