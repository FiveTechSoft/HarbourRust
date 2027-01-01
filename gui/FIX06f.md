# Fix06f — evidencia de objetos emparentados en metodos GUI

Base: Fix06e aplicado. El nuevo log Windows ya no se detiene en
cValue dentro del FOR, pero informa:
`parameter oparent of function tlabel__new is an object by its body but a call passes a dynamic value`.

## Causa identificada

La acumulacion anterior de evidencia convertia dos tipos Obj distintos
en Dyn, aun cuando ambos compartieran una clase base. VMYSL usa un
TForm para login y TVmyslMenu, TVmyslConexion y TVmyslVisor derivados
de TForm. Las llamadas declarativas SAY con objeto, GET, COMBOBOX,
BROWSE y otras invocan los mismos constructores con padres diferentes.
En TLabel:New, el cuerpo usa oParent:hCpp y fija un objeto del arbol
TControl. La mezcla de evidencia ya no debe generar un falso Dyn.

## Correccion

- En metodos del GUI nativo Windows, incluidos constructores, dos
  evidencias Obj se unen en su ancestro comun mas cercano. La union
  es monotona y no depende del orden de llamada.
- Se conserva la comprobacion por llamada de que el objeto real es
  instancia de la clase requerida o de una derivada. El pin del
  cuerpo nunca se reemplaza arbitrariamente.
- Jerarquias sin ancestro comun, mezcla objeto/escalar, Dyn real,
  NIL y @ conservan sus controles y diagnosticos. No se acepta
  Dyn -> Obj, no se desactiva DEFAULT_DYN y no se cambia el ABI
  existente (retencion/liberacion de referencias y dispatch).
- Se ajusta la cota finita de inferencia para la longitud de la
  cadena de herencia en GUI; los demas perfiles mantienen su cota.
- Se conservan los cambios de cadenas por valor de Fix06e.
- Ningun PRG de VMYSL, clase GUI, tema, conexion ni SQL se modifica.

## Verificacion

Prueba unitaria nueva arg_evidence_merge_fix06f: padre/hijo,
hermanos, raiz compartida, jerarquias ajenas, mezcla Dyn/objeto y
escalar/objeto, orden inverso y perfil deshabilitado.
Prueba ejecutable form_parent_fix06f.prg: TForm base y dos clases
derivadas distintas crean sus propios TLabel, TEdit y TComboBox;
comprueba texto, validez y valores independientes sin base de datos.

En el entorno de entrega:
- check_fix06_sources.py: PASS (login byte-identico, 71 coordenadas,
  21 cadenas SQL/DSN, 33 metodos sin cambios).
- run_mock.sh: PASS (ABI V6, navegacion modal, WM_QUIT, eventos,
  reveal y ODBC).
- run_mock.sh --login: PASS.

No dispone de cargo/rustc ni Windows. Falta ejecutar la nueva
prueba unitaria, compilar y comprobar los PE con Windows; los mocks
no ejecutan el nuevo compilador.

Desde la raiz de HarbourRust, con Fix06e aplicado:

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06f.ps1
    .\target\gui-native\form_parent_fix06f.exe
    .\target\gui-native\method_ownership_fix06e.exe
    .\vmysl_hr.exe

El script por defecto compila las pruebas 06f/06e y VMYSL de forma
directa para no repetir todas las compilaciones previas. Con -All
ejecuta ademas la cadena de regresion acumulada (incluye los dos
rechazos intencionales de captures de Fix03).

Ejecutar los binarios solo tras una compilacion satisfactoria.
No se declara VMYSL resuelto hasta pasar los casos reales de login,
menu, conexiones y visor.
