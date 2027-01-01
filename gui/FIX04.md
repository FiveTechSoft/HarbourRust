# Fix04 — Login VMYSL sin STATIC ni funciones auxiliares

Base: HarbourRust V0005 + Fix03 incremental aplicado. No sustituir el árbol completo.
Este parche no modifica el visor, las conexiones, menu.prg, conexion.prg, el
runtime Win64, los drivers, el ABI público ni HarbourBuilder original.

## Cambios
- LoginDemo usa TForm/TEdit/TPasswordEdit/TLabel locales. El botón incluye
  IIf y sus acciones; no hay ValidateLogin, CancelLogin, READ GET, nLogin*
  ni puesta a cero manual. La contraseña se limpia con Clear (vuelve a
  enmascararse); las credenciales siguen siendo las de demostración.
- Se añaden comandos declarativos de objetos en hbbuilder.ch. Se expande
  primero el código existente del visor con hrgui.ch; las reglas de objetos
  son las últimas solo para el login. Los manejadores nativos quedan en el
  adaptador. TControl incorpora SetText e IsValid.
- Las ACTION directas de GUI pueden capturar receptores de clase tipada
  declarados LOCAL en el marco de la función. Cada invocación retiene el
  objeto mientras lo usa y lo libera al salir; el descriptor del evento
  se desconecta antes del epílogo del dueño, como en Fix03. La identidad
  del receptor se toma al entrar al callback; no se permite cambiar la
  variable del objeto durante el bloque. Los INTEGER LOCAL/STATIC
  conservan sus reglas anteriores.
- Las secuencias de ACTION pueden descartar resultados de llamadas y
  mensajes Dyn/Obj; se usa la ruta existente para liberar temporales.

## Límite importante
No se implementa aquí la casilla de texto LOCAL enlazada bidireccionalmente
por GET VAR. El login usa GET VALUE y su propiedad Value, que lee y escribe
el control directamente. No se presenta eso como un enlace a una variable
Harbour independiente. Siguen prohibidas las capturas de strings, Dyn,
bloques escapados y alias arbitrarios. No es un motor genérico de closures.
No se hace trabajo nuevo en Dashboard.

## Validación
En este entorno se ejecutó con GCC el mock nativo de Win32:
`bash tests/gui-native/run_mock.sh` y `bash tests/gui-native/run_mock.sh --login`.
Pasaron ODBC, modal stack, WM_QUIT, Fix03, REVEAL, ABI y login nativo.
Se compararon los archivos del visor y conexión con la base y se comprobó
que el ZIP contiene únicamente fuentes/docs/pruebas modificadas/nuevas.
No hay Rust/cargo ni Windows aquí: no se pudo compilar el nuevo código Rust
ni ejecutar el nuevo PRG. El mock no valida por sí solo captura de objetos
generada por hbc. Validar en Windows antes de dar el incremento por cerrado.

Desde la raíz (PowerShell):
```powershell
powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix04.ps1
.\target\gui-native\object_action_fix04.exe
.\vmysl_hr.exe
```

Prueba manual: alternar Mostrar/Ocultar, validar clave incorrecta (borra,
enmascara, conserva el diálogo y enfoca la clave), correcta (admin/123),
Cancelar, cerrar con X, volver a abrir, probar el visor/ADO/ODBC/DSN existente.
El probe de objetos cuenta pulsaciones y devuelve 7 al validar abc, 0 al
cancelar. El login de VMYSL conserva el contrato de resultado 1/0.
