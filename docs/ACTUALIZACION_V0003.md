# HarbourRust – incremento V0003 (26/12/2026)

Base: HarbourRust_V0002.zip, compilador hbc 0.12.0. No sustituye el proyecto
completo, no cambia Cargo.toml, no incorpora DLL ni ejecutables. Aplicar
el ZIP incremental sobre la raíz del respaldo V0002.

## Cambios

- COM: reconocimiento de VT_DATE (7), VT_CY (6) y VT_DECIMAL (14).
  Usa VariantTimeToSystemTime, VarR8FromCy y VarR8FromDec de oleaut32.
  DATE se entrega como fecha Harbour (tag 11, YYYYMMDD), sin parte horaria.
  CURRENCY y DECIMAL se convierten al formato numerico binary64 existente;
  se conservan cuatro decimales de CY y hasta 15 de escala de DECIMAL
  para presentación. Es una conversion con posible redondeo, no un motor
  decimal exacto para contabilizar importes. No se agrega conversion
  inversa de fechas Harbour a COM ni soporte de VARIANT BYREF.
  Los HRESULT de conversion fallida se registran en ComError().
- HB_CStr admite fechas tipadas y fechas dentro de Dyn, usando DToC y el
  formato de fecha activo. VMYSL utiliza esta ruta para valores de fecha.
- SubStr admite una fuente Dyn (variable o HB_DefaultValue) en Windows x64
  ordinario sin hilos ni macros, con posiciones y longitudes I64.
  Sigue siendo una operacion de bytes; conserva copia de la fuente mientras
  evalua los limites. Valores no-cadena usan el error Win32 del runtime.
  La ruta de Linux se conserva.
- GUI: UI_PasswordEditNew(form, texto, izquierda, arriba, ancho, alto)
  crea EDIT con ES_PASSWORD y reutiliza cText y el tipo de los EDIT.
  VMYSL ya usa el campo enmascarado para su contraseña. MsgStop(texto)
  muestra un cuadro MB_ICONERROR; el sonido depende de la configuracion
  y volumen del sistema. No es un sistema de autenticacion.
- respaldo.bat excluye carpetas de perfiles *.WebView2. El respaldo base
  tenia aproximadamente 13 MB de datos de navegacion y cache de WebView2.
  No se borra el respaldo original ni se cambian contador y nombres.

## Comparacion con HarbourBuilder

Se revisaron README, source/core/classes.prg, source/cpp/hb_db_real.cpp,
source/backends/cocoa/cocoa_mysql.c y samples/projects/loginapp y mysql.
El IDE es un cliente de Harbour tradicional: usa HB_FUNC, hbapi/hbapiitm
y el runtime de Harbour para sus controles y datos. No es un compilador
de Rust, por lo que copiar sus archivos no elimina las restricciones del
checker y del generador de HarbourRust.

- El ejemplo loginapp confirma el patrón de formularios, eventos y acceso
  a cText. Se agregaron controles nativos propios compatibles con las
  convenciones existentes de HarbourRust, no el login de demostración
  de HarbourBuilder con contraseñas fijas.
- En Windows, hb_db_real.cpp contiene HBMYSQL_OPEN/CLOSE/EXEC/QUERY/FIELDS/
  ERROR/LASTID/TABLES, con carga de libmysql.dll, y PostgreSQL mediante
  libpq.dll. Existe backend macOS de MySQL y clases TMySQL/TMariaDB.
  Son referencias adecuadas para una futura capa nativa de conectividad.
- TSQLServer: su método Open solo devuelve error pidiendo FreeTDS; no hay
  implementación lista en esa clase para trasladar. No se copió ninguna
  DLL, runtime C++, código binario ni dependencia del IDE.
- Los temas CLASSIC, MODERN, KMANAGER, DARK y SYSTEM ya están implementados
  en el respaldo; se mantuvieron sin regenerar archivos gráficos.

## Pendientes conservados expresamente

- STATIC inicializado con NIL en Windows: el almacenamiento persistente
  tiene restricciones de tipos y referencias; el backend Windows no
  tiene todas las rutas de liberacion que usa Linux. No se quita la
  proteccion sin una prueba real del compilador.
- '+' concatenando Dyn con cadenas directamente como argumento de
  GUI/COM: el checker lo rechaza deliberadamente porque la ABI de
  argumentos no libera todos los temporales si falla una expresion.
  La concatenacion tipada y la concatenacion materializada en LOCAL
  permanecen. No se cambia de forma global la inferencia sin probarla.
- Conectores directos MySQL y SQL Server; DECIMAL exacto para facturacion,
  conservar hora en DATE cuando corresponda; modulo de facturacion y
  autenticacion contra base de usuarios.

## Verificacion

Pruebas ejecutadas en Linux con GCC, usando el ensamblador real de las
rutinas contra APIs Win64 simuladas:

    bash tests/com-native/run_mock_variant.sh
    bash tests/gui-native/run_mock.sh --login-only

Ambas pasan. En la segunda se comprueba ES_PASSWORD, lectura de cText,
MB_ICONERROR y que MsgInfo mantiene su comportamiento. La prueba de
VARIANT verifica DATE, CY, DECIMAL, signo, mantisa alta, HRESULT, NULL y R8.

La prueba GUI completa falla antes de llegar a los nuevos controles:
fake_createfont espera peso 700; el respaldo V0002 original reproduce
la misma falla. No se alteró esa aserción ni se afirma que la suite
completa pasó.

Este entorno no dispone de cargo/rustc ni de Windows. Falta compilar
Rust, comprobar el ensamblador PE interno y ejecutar los PRG en Windows.
Se incluyen pruebas y comandos para ello:

    cargo test --bin hbc com_native
    cargo test --bin hbc gui_native
    cargo build --release
    powershell -ExecutionPolicy Bypass -File .\tests\dyn-substr\run_windows.ps1
    powershell -ExecutionPolicy Bypass -File .\tests\com-native\run.ps1 -SkipExcel
    .\target\release\hbc.exe .\tests\gui-native\login_controls.prg login_controls.exe
    .\login_controls.exe
    .\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
    .\vmysl_hr.exe

En el visor, consultar una tabla con DATE, DECIMAL y NULL, y comprobar
que no aparezcan errores COM y que los importes se visualicen con escala.
Los mocks no sustituyen esta prueba con ADO real.
