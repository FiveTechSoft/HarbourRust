# Fix05a — VMYSL orientado a objetos

Base: V0005 + Fix03 + Fix04 + Fix04b + Fix05 (piloto).
Fix05a sustituye los PRG de aplicación por la versión de objetos con
sus nombres originales, sin cambiar el login, el compilador ni el ABI.
Corrige la inferencia de cTotal en RefreshDashboard: se inicializa
con cadena vacía (StrOwn), luego se asigna el texto por defecto o
el resultado de AllTrim(Str(...)). La prueba de sesión del piloto
compiló en Windows (98 funciones PE64), pero el PRG principal no.
La nueva versión requiere repetir las pruebas.

## Arquitectura

- `vmysl.prg`: entrada principal. Una instancia TVmyslSession
  para cada sesión del programa, que usa el login de Fix04b.
- `session.prg`: estado y propiedad de objetos de cada diálogo.
  Los 44 nombres del antiguo estado de módulo se migran a DATA o a
  objetos de control. Los datos de paginación, selección, contador de
  consultas, protección de reentrada, catálogo y conexión ADO pertenecen
  a la instancia, no a variables STATIC. Las liberaciones de referencias
  y la conexión se encapsulan en métodos de ciclo de vida.
- `menu.prg`: DEFINE WINDOW, menú, botones, indicadores y ACTION
  declarativos. Acerca de y Salir quedan en ACTION; RefreshDashboard es
  un método de sesión. No hay manejadores GUI numéricos.
- `conexion.prg`: los diálogos de administrador y visor se migran a
  objetos locales y métodos de la misma sesión. Las reglas de ODBC/DSN,
  ADO, catálogo de registro sin contraseñas, SQL de solo lectura, totales,
  límite/offset, orden de claves y paginación permanecen en sus métodos.
  Los getters y setters de las clases sustituyen las API de control
  directas. Los callbacks capturan un alias LOCAL del objeto de sesión.
- `gui/session_controls.prg`, `gui/hbbuilder_session.ch`: extensiones
  opcionales de TForm/TComboBox/TBrowse, menú y timer. Los controles
  clásicos originales no se sustituyen. Los bloques literales se
  registran directamente mediante las reglas del preprocesador, con
  el contrato de captura y marco de pila de Fix04b.

## Validación

Ejecutado aquí:
- `python tests/gui-native/check_fix05_sources.py`: 71 posiciones/tamaños
  de controles idénticos, 21 fragmentos SQL/DSN/registro conservados,
  38 algoritmos de conexión y visor convertidos en métodos, 46 métodos
  de sesión declarados e implementados, 44 referencias globales
  contabilizadas. Sin STATIC ni llamadas GUI nativas en el código
  de aplicación.
- `bash tests/gui-native/run_mock.sh` y `bash tests/gui-native/run_mock.sh --login`:
  correctos (runtime existente). No prueban el PRG nuevo.

Pendiente: en este entorno no hay cargo/hbc ni Windows para compilar el
PRG actualizado y ejecutar ADO. La comprobación de fuentes no certifica
compilación ni funcionalidad. El nuevo test GUI verifica un alias Self
capturado en ACTION desde un método, un DATA de objeto, el timer y el
regreso modal. Se debe verificar el resultado en Windows. GET VAR bidireccional sigue pendiente;
el formulario usa VALUE y propiedades. No se añade un dashboard gráfico
nuevo ni cambio de diseño.

## Windows, desde la raíz

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix05.ps1
    .\target\gui-native\session_fix05.exe
    .\vmysl_hr.exe

El primer ejecutable debe mostrar PASS Fix05. En VMYSL comprobar:
1. Login válido/inválido, Mostrar/Ocultar, Cancelar.
2. Menú, Acerca de, maximizado, ambos botones de acceso, salir.
3. Administrador: listar ODBC y DSN, seleccionar, crear/editar/borrar
   únicamente perfiles de prueba, validar puerto y campos, volver.
4. Conectar usando el perfil/DSN de prueba, abrir base y tabla, verificar
   columnas, registros y paginación inicial/anterior/siguiente/final,
   tamaño y actualización. Abrir otra conexión, cerrar con X y volver.
5. Verificar estadísticas en dashboard y liberar la conexión al salir.

Al instalar, conservar una copia de los PRG y del ejecutable de Fix04b
para poder volver atrás. El script elimina las copias del piloto con
nombres _obj / _objects solo si su SHA256 corresponde al ZIP de Fix05
y todas las compilaciones han pasado. Si fueron editadas por el
usuario, avisa y no las elimina.
