# COM nativo autónomo, Windows x64 (experimental)

## Instalación y prueba
Aplicar este ZIP incremental sobre HarbourRust-main original. Si se aplicó
el incremento experimental previo con DLL, los archivos runtime/hrcom.rs
y runtime/hrcom_adapter.s de ese incremento pueden borrarse: ya no se
referencian. No se necesitan archivos de ELEBEN.

Construir el compilador una vez, en la máquina de desarrollo:

```powershell
cargo build --release
cargo test --bin hbc
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\com-native\run.ps1
```

El compilador ya construido es portable. No llama a rustc, cargo, GCC,
as, ld ni dlltool al compilar estos PRG. El script reduce PATH a los
directorios de Windows durante la prueba y verifica que no aparece DLL
auxiliar. Excel debe estar instalado y registrado; si no, pasar
`-SkipExcel` al script, declarando esa prueba omitida. Para probar en
otra máquina, copiar hbc.exe y el PRG:

```powershell
.\hbc.exe .\tests\com-native\ado.prg ado.exe --target=windows
.\ado.exe
```

## Superficie
CreateObject(cProgId), ComGet(o,cNombre,...), ComCall(o,cNombre,...),
ComSet(o,cNombre,v), ComRelease(o), ComReleaseAll(), ComError().
También o:Propiedad, o:Metodo(...), o:Propiedad := valor para locales
con origen COM reconocido. COMERROR() devuelve cadena vacía si tuvo
éxito la última operación, o descripción/HRESULT hexadecimal si falló.
CreateObject y consultas devuelven NIL al fallar; liberación devuelve
lógico. GetIDsOfNames y Invoke se llaman en la vtable IDispatch.
ComCall y los envíos con dos puntos usan METHOD|PROPERTYGET; ComGet
usa PROPERTYGET; ComSet usa PROPERTYPUT.

## Arquitectura
src/com_native.rs baja los nombres públicos y los mensajes de receptores
con origen COM a llamadas internas. El compilador reutiliza el
marshaler de casillas Dyn (registro interno de nombres), sin emitir
thunks Extend, sin agregar EXTERNAL a Prog, sin invocar el puente C.
src/hrcom_win.s contiene las rutinas x64 insertadas en la salida de
Rust antes de la poda, ensambladas por hasm y escritas por hpe.
El PE importa las funciones de kernel32 ya admitidas más
WideCharToMultiByte. LoadLibraryA/GetProcAddress resuelven solamente
ole32.dll y oleaut32.dll, bibliotecas del sistema Windows.
No se emiten import libraries ni DLL auxiliares. No existe código C
nuevo en el runtime. El compilador no necesita el SDK COM.
Las bibliotecas Windows y los servidores COM registrados sí son
requisitos de ejecución; Excel no viene incluido con Windows.

COM inicializa STA en el hilo principal, llama IDispatch por su vtable,
convierte argumentos en VARIANTARG en orden inverso, libera VARIANT con
VariantClear, y convierte strings UTF-8/BSTR con las API del sistema.
Soporta NIL, enteros, bool, strings, F32/F64 de retorno, F64 de entrada,
y objetos IDispatch. Las referencias COM son handles numéricos
reservados (no punteros expuestos, no clase OLE completa). Una copia
del handle comparte entrada; liberar invalida sus alias. La salida
normal de Main libera todas las referencias y desinicializa COM.
El contador de 4096 handles no se recicla; el rango reservado comienza
en -9007199254740992. No usar ese rango para números ordinarios en COM.

## Límites
Windows x64, ruta PE interna, un hilo, sin runtime macro, sin EXTERNAL
explícitos. No SAFEARRAY, VT_UNKNOWN, decimal, currency, fecha COM,
parámetros por referencia/omitidos especiales, eventos, propiedad PUTREF,
TOleAuto ni inferencia general de receptores COM desde funciones
externas al ámbito; usar ComGet/ComCall explícitos con esos receptores.
Máximo 32 argumentos de Invoke. No contiene conectores de MySQL,
SQL Server u Oracle; ADO necesita proveedor/driver apropiado.
La prueba ADO usa objeto y propiedades, no abre base de datos remota.
No hay compatibilidad OLE en Linux. La liberación no garantiza cierre
de aplicaciones que mantienen referencias externas: llamar Quit/Close.
Sin recuperación detallada EXCEPINFO; HRESULT principal.

## Validación real
El entorno de preparación Linux no dispone de rustc/cargo, Wine ni
servidores Windows. GNU as ensambló las rutinas x64 (se cambió solo
la directiva de sección a ELF para esta prueba). Un arnés de prueba
local con ABI Win64 simulada comprobó crear, obtener, escribir,
invocar, orden inverso de argumentos, objeto devuelto, float, liberar,
handle inválido, HRESULT y cierre. Resultado PASS. El arnés no
integra ni se distribuye como parte del runtime.
No se ha ejecutado el ensamblador interno Rust, compilado hbc,
ejecutado la suite Rust o corrido ADO/Excel reales. El test unitario
native_runtime_assembles_with_internal_pe_writer y el script Windows
quedan incluidos para validarlo. No se afirma compatibilidad completa.
