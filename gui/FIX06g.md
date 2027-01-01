# Fix06g — constructor con receptor de clase exacta

Base: Fix06f aplicado. El log Windows confirma:
`arg_evidence_merge_fix06f ... ok`.
La prueba form_parent_fix06f se detuvo con:
`overrides of message new declare incompatible representations for parameter 2 (a dynamic value vs a string) ... class tedit`.

## Causa

El verificador acumulaba todo mensaje New en SEND_SITES y comparaba
las firmas de todos los descendientes del tipo estatico del receptor.
Eso es necesario para un LOCAL, SELF u otro objeto polimorfico,
pero una expresion directa TEdit():New(...) crea primero una
instancia de TEdit con el descriptor de TEdit; no puede alcanzar el
constructor de TPasswordEdit. Son dos constructores efectivos
distintos, y sus parametros pueden tener firmas inferidas distintas.
La prueba 06f de TEdit y formularios emparentados expuso ese limite.

## Correccion

Se excluye de la comprobacion multi-override solamente un send New
que el analizador comprueba como constructor de una clase conocida,
sobre una llamada de clase sin argumentos (Clase():New(...)), y
solamente en el perfil GUI nativo Windows. Se comprueba que no
sea el resultado de una funcion declarada o EXTERNAL; no se aplica
a macros ni perfiles especializados B1/B2 o de vida de objetos.

Se sigue comprobando la firma concreta seleccionada por method_lookup,
el tipo y numero de argumentos, scope, ownership y retorno como
antes. No se elimina la comprobacion de overrides para New sobre un
LOCAL, DATA, SELF o resultado de otro mensaje, ni para mensajes
distintos de New, ni para otros perfiles.

No se altera codegen: la llamada virtual existente obtiene el slot
del descriptor exacto que hrobj_new acaba de asignar. No hay rutas de
conversion Dyn -> Obj, adaptadores de ABI, cambios de layout, vtable
ni liberacion de referencia. La clase puede heredar el constructor;
el descriptor elegido sigue siendo el de la instancia creada.

No se modifica VMYSL, el login, las clases de HarbourBuilder, los temas
ni configuraciones ADO, ODBC o DSN. Quedan los Fix06e y Fix06f intactos.

## Pruebas

- constructor_exact_fix06g.prg: construccion directa de una clase
  base con entero y una derivada con cadena; otro descendiente
  hereda el constructor de cadena. Comprueba los tres DATA.
- constructor_polymorphic_reject_fix06g.prg: usa el mismo programa
  mas una llamada New por variable base; exige el diagnostico de
  firmas incompatibles. El script captura ese rechazo esperado.
- Recompilar la prueba form_parent_fix06f que descubrio el problema,
  la prueba de propiedad de cadenas 06e y el VMYSL real.

En el entorno de entrega se ejecutaron check_fix06_sources.py,
run_mock.sh y run_mock.sh --login: todos OK. El login permanece
byte-identico y se conservaron 71 coordenadas, 21 cadenas SQL/DSN y
33 metodos.

El nuevo verificador Rust y los ejecutables requieren validacion en
Windows: este entorno no dispone de cargo/rustc ni de Windows.
Las pruebas mock solo verifican el runtime existente.

Desde la raiz del proyecto, con Fix06f aplicado:

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06g.ps1

El script compila VMYSL inmediatamente despues de cargo build, para
evitar que un fallo de una prueba auxiliar oculte su resultado.
Si aparece VMYSL compilation: OK y pasan las pruebas:

    .\target\gui-native\constructor_exact_fix06g.exe
    .\target\gui-native\form_parent_fix06f.exe
    .\target\gui-native\method_ownership_fix06e.exe
    .\vmysl_hr.exe

Para toda la cadena acumulada, ejecutar el script con -All. No
ejecutar un binario anterior a este parche si VMYSL no compilo.
