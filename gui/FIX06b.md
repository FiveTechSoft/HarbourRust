# Fix06b — inferencia de cadenas en metodos

Base: Fix06a. La prueba real del usuario en Windows mostro PASS Fix06
(herencia, DATA propios, controles y ACTION), pero el compilador fallo
al compilar VMYSL: tcontrol__settext, argumento 2, must be a string,
got a string, desde tvmyslmenu__refreshdashboard.

La validacion admite Str -> StrOwn pero no StrOwn -> Str en un
metodo ordinario. Ambos se imprimen como "a string" en el diagnostico.
La inferencia recogia Expr::Str como Str pero ignoraba un resultado
StrOwn (salvo el perfil especial ValType). El cambio registra StrOwn
cuando un metodo normal ya tiene evidencia de una cadena literal.
La union existente combina Str y StrOwn en Dyn; la siguiente ronda
revisa la llamada con el parametro Dyn. El ABI preexistente de cadenas
Dyn clona el contenido para entregar un valor de propiedad del callee
sin consumir la variable del llamador. No se cambia la emision nativa ni
se relajan las comprobaciones de memoria, byref, objetos o arrays.
No se cambia ningun PRG de VMYSL, clase GUI, tema o ABI.

Este es un arreglo acotado para metodos que mezclan cadenas literales
y calculadas: no resuelve todos los problemas de inferencia de cadenas,
variables STATIC dinamicas, concatenaciones o GET VAR. La regresion
incluye una cadena calculada en variable, una segunda variable, un
temporal y un literal, y verifica que la variable local sigue valida.

Desde la raiz de Windows:
    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06b.ps1
    .\target\gui-native\method_string_fix06b.exe
    .\target\gui-native\form_inherit_fix06.exe
    .\vmysl_hr.exe

Los dos primeros deben mostrar PASS. No ejecutar un vmysl_hr.exe
antiguo si falla la compilacion. Los diagnosticos de captura de
run_fix03.ps1 son negativos intencionales; el error SetText no lo es.
Este entorno no tiene cargo/rustc ni Windows: no se puede certificar
la compilacion de esta correccion hasta la prueba del usuario.
