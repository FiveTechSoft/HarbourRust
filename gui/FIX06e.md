# Fix06e — cadenas por valor en metodos GUI

Base: HarbourRust Fix06d aplicado. El log Windows anterior confirma
que compilaron las pruebas de Fix06, 06b, 06c y 06d. VMYSL se detuvo
en linea expandida 1216: `cvalue is moved inside the for body ...`.

## Causa y alcance

En `TVmyslVisor` (visor.prg) el bucle que carga las filas de ADO
entrega cValue a `TBrowse:SetCell(i,j,cValue)`. El parametro
StrOwn ya se infiere correctamente desde Fix06c/d; sin embargo el
contrato de movimiento de funciones entregaba su buffer al callee,
marcaba el LOCAL como movido y anulaba su slot. Harbour pasa la
cadena por valor: el parametro es independiente del LOCAL original.

Fix06e usa una sola regla para los tres puntos de la frontera:
- Chequeo inmediato de argumentos y propagacion de movimientos:
  una variable de cadena por valor en un metodo GUI ordinario no
  queda movida.
- Emision: StrOwn -> StrOwn de variable toma el camino existente
  de hbc_strcpy, con indice de argumento y firma ya comprobados.
  El callee libera su copia al regresar. El llamador mantiene su
  puntero/longitud y libera su propio buffer normalmente.
- Str -> StrOwn conserva la copia existente; Str -> Str conserva
  la pareja de rodata inmutable. Dyn conserva su copia etiquetada
  y los temporales propios siguen transfiriendose sin copia extra.

No se elimina el control de movimientos ni se modifica ABI (slot de
16 bytes, receptor, dispatch, tags, convenciones de llamada).
No cambia el tratamiento de constructores, @, funciones ordinarias,
macros, perfiles especializados B1/B2 u otros backends.
No se amplian los tipos de capturas ACTION ni el puente Dyn de 06d.

## Pruebas

Tests ejecutados en el entorno Linux de entrega:
- check_fix06_sources.py: OK (71 coordenadas, 21 cadenas SQL/DSN,
  33 metodos sin cambio; login intacto).
- run_mock.sh: OK (ABI GUI V6, navegacion modal, WM_QUIT, eventos
  con entorno, liberacion, reveal, ODBC/DSN).
- run_mock.sh --login: OK (PASSWORD y avisos).

Prueba nueva method_ownership_fix06e.prg: ciclos anidados de Browse
con cadenas propias, lectura de celdas y del original, dos argumentos
que usan el mismo LOCAL, reasignacion privada de parametro, variable
literal, 256 llamadas repetidas y balance hb_memcheck. Ejecutar con
--instrument --no-arena (el script lo aplica). No requiere DSN.

Compilar en Windows PowerShell 5.1, desde la raiz del proyecto:

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06e.ps1

Si la compilacion termina correctamente:

    .\target\gui-native\method_ownership_fix06e.exe
    .\vmysl_hr.exe

La primera prueba debe mostrar PASS Fix06e, no FAIL. En VMYSL verificar
login, acceso al visor y varias paginas de una tabla. Los mensajes rojos
de los dos rechazos intencionales de Fix03 se esperan; cualquier
diagnostico de compilacion de VMYSL es un bloqueo real.

No hay cargo/rustc ni Windows disponibles en el entorno de entrega:
la compilacion de este parche y la prueba ejecutable instrumentada
quedan pendientes. Los mocks no validan por si solos el codegen
nuevo. No ejecutar un vmysl_hr.exe viejo si falla la compilacion.

No se toca ningun PRG de VMYSL, archivo de temas, clase de HarbourBuilder,
configuracion ADO, SQL, ODBC o DSN. No se cambia el Dashboard.
