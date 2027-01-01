# Fix06c — evidencia de parametros calculados en metodos

Base Fix06b. El usuario ya paso la prueba de herencia Fix06 en Windows.
Tras Fix06b desaparece el diagnostico de SetText en la compilacion
de VMYSL, y el siguiente bloqueo es:

    tvmyslconexion__openprofiles: an object argument (argument 1) ...
    has a parameter without type evidence ... boundary screen ...

El argumento 1 es el receptor implicito Self. Los argumentos de
OpenProfiles son el objeto menu y tres resultados Int(...) sobre
DATA. El compilador observa objetos y literales en su evidencia
de llamadas, pero omitia estos I64 calculados. El cuerpo usa
Int(param), que de forma deliberada no fija I64 por si solo porque
Int admite tambien floats. Sin evidencia a tiempo, el parametro
termina como DEFAULT_DYN y la proteccion existente impide que
un objeto cruce esa llamada. Se recoge la evidencia de Int(...)
cuando su resultado comprobado sea I64 en un metodo ordinario.
No se altera la proteccion DEFAULT_DYN, el receptor ni el ABI.

Se amplia tambien el arreglo de Fix06b para que un metodo que
recibe exclusivamente StrOwn (ej. nombre de conexion del visor)
reciba evidencia exacta y no caiga en DEFAULT_DYN. Los constructores
sin evidencia previa no cambian ese comportamiento. La prueba
incluye una clase propietaria, una receptora de referencia y tres
enteros producidos por Int(DATA), mas el envio de una cadena
propia sin otro literal en esa posicion. Los datos se devuelven
a la instancia propietaria y se libera la referencia.
No hay modificaciones en VMYSL, clases GUI, temas o codigo nativo.

Windows:
    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06c.ps1
    .\target\gui-native\method_transfer_fix06c.exe
    .\target\gui-native\method_string_fix06b.exe
    .\target\gui-native\form_inherit_fix06.exe
    .\vmysl_hr.exe

Las tres pruebas deben mostrar PASS. No usar un vmysl_hr.exe
antiguo cuando la compilacion falle. Las pruebas negativas de
captura anteriores siguen siendo intencionales. No hay cargo/rustc
ni Windows en el entorno de entrega: falta la validacion real.
No se pretende resolver todos los argumentos calculados ni
la inferencia de constructores. Se mantienen las restricciones
de byref, matrices, perfiles especiales y funciones ordinarias.
