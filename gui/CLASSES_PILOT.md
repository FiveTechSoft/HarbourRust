# Integracion HarbourBuilder: piloto 01
Base: HarbourRust_V0004.zip. No modifica VMYSL, hrgui.ch ni ABI nativa.
Se extiende el adaptador existente TControl/TForm/TEdit con propiedades,
metodos de foco, eventos, cierre modal y TPasswordEdit (un control nativo).
El encabezado hbbuilder.ch agrega comandos declarativos para el piloto.
VALUE inicializa el texto; no implica enlace bidireccional de variables.

Prueba: powershell -ExecutionPolicy Bypass -File tests/gui-native/run_classes_pilot.ps1
El piloto comprueba cText y presenta un dialogo de prueba, no autentica usuarios.
No sustituir login.prg de VMYSL hasta validar compilacion y ejecucion.

Bloqueos: UI_OnEvent rechaza bloques con puntero etiquetado (capturas de
variables); el compilador exige callback sin argumentos y retorno entero.
El piloto usa un callback sin capturas. No se implementa VAR bidireccional,
liberacion automatica de objetos ni REVEAL declarativo en esta entrega.
La API nativa invalida handles al destruir ventanas; no equivale a gestionar
la vida de objetos PRG. No mezclar hbbuilder.ch y hrgui.ch en el mismo PRG.
No se importan las 83 clases de HarbourBuilder sin comprobar sus dependencias.

Validacion local: run_mock.sh pasa ABI GUI, ODBC y pila modal. No hay cargo/rustc
instalado en este entorno: compilacion del piloto y clases PRG pendiente.
