# HarbourRust V0023A0 — Fundamento de arrays de objetos

Base acumulada V0021 B14A + FIX01 + V0022 B14B. Esta etapa no habilita
arrays de objetos en el lenguaje; prepara y prueba las operaciones de
propiedad que requiere el compilador antes de permitir esa sintaxis.

## Diseño

Un objeto HarbourRust es una referencia tag 13 a una instancia con
contador de referencias; no debe almacenarse como un entero ni como un
handle Win32. El futuro array local tipado tendrá un slot de dos palabras
(ptr,len), índice base uno, celdas de 16 bytes (tag13,puntero). Reutiliza
las funciones existentes hbc_aadd, hbc_free, hrobj_retain y hrobj_release.
Las primitivas A0 se deben llamar únicamente sobre un array propio de
objetos y referencias válidas. No se exponen al PRG ni se incluyen en el
binario del compilador mientras la inferencia/ABI no esté integrada.

- append: almacena una referencia y adquiere exactamente una posesión
  adicional; el crecimiento mueve celdas, no duplica referencias.
- get: índice base uno; devuelve referencia retenida, que deberá liberar
  el receptor. Índices fuera de rango devuelven NULL sin afectar estado.
- clear: vacía el slot y libera cada referencia adquirida, además de
  devolver el bloque mediante el liberador existente. Es idempotente.

No se añaden métodos falsos al código de las aplicaciones. No se cambia
la representación de arrays existentes, la ABI de clases ni se activa
el perfil B2 de arrays compartidos que actualmente es Linux-only.

## Siguientes fases (no implementadas en A0)

1. **A1:** inferencia de un array local homogéneo de una jerarquía de
   objetos, por ejemplo LOCAL a := {}; AAdd(a,o); Len(a); o := a[1].
   Introducir un tipo específico Ty::DArrObj(ci) y mantenerlo coherente
   en ambas pasadas de layout, en el checker, los generadores y los
   merges de control. Lecturas retenidas deben considerarse temporales
   poseídos en obj_fresh para evitar doble retención. Deshabilitar las
   rutas no medidas (escape, alias, arrays mixtos, excepción durante
   evaluación, multi-hilo, clonación, mutaciones todavía no soportadas).
2. **A2:** sustitución de celdas, ADel, ASize, AInsert, AClone, alias y
   paso/retorno de arrays; probar referencia compartida y orden de
   retener antes de liberar. Probar OOM, excepciones y cleanup.
3. **A3:** DATA aControls INIT {}, referencias compartidas y ciclo de vida
   entre arrays/objetos. La capa B2 actual no resuelve automáticamente
   ciclos objeto->array->objeto bajo refcount. Diseñar y probar raíces,
   recolección o propiedad acíclica explícita; no fingir que el soporte
   local resuelve DATA. Portar los perfiles necesarios a Windows.
4. **B14C:** usar el contrato AddControl/Refresh de HarbourBuilder en la
   clase TDataSource, sin timers artificiales ni duplicar referencias.

Los gates deberán comprobar compatibilidad con el Harbour real,
compilación Windows y Linux, memoria y regresiones de las clases y DBF.
El entorno de preparación no tiene Cargo/rustc ni MinGW/Wine; las pruebas
ASM del fundamento no equivalen a aprobar el compilador o el PRG.

## Evidencia y comandos

Se ejecutaron los dos cuerpos de hbc_aadd extraídos de los emisores reales
(Linux y Windows) junto al blob de objetos respectivo y las tres primitivas
A0. Ambos PASS en GCC/x86-64 Linux. Se sustituyeron únicamente las funciones
de asignación/liberación del host y rutas no usadas por stubs de prueba. Se
comprobó crecimiento 4→8→16, 20 ciclos de append/get/clear, 24 liberaciones
exactas de buffers, referencias repetidas, índice base uno, fuera de rango,
lookup retenido que sobrevive al clear, clear dos veces y reciclaje del slab.

```bash
bash tests/object-array-native/run_mock.sh
ASAN_OPTIONS=detect_leaks=0 bash tests/object-array-native/run_mock.sh --sanitize
```

También PASS el harness instrumentado ASan/UBSan con detección de fugas
deshabilitada: LeakSanitizer falla bajo ptrace en este entorno. Los contadores
explícitos de asignación/liberación y referencias de objetos se verificaron;
no se afirma una auditoría LSan ni instrumentación de todas las instrucciones
ASM. El harness usa una clase con DATA escalar, no objetos con DATA anidados.

En Windows, usar MinGW x64 (no requiere hbc ni Cargo):

```powershell
python .\tests\object-array-native\check_native.py --mingw-bin C:\mingw64\bin
```

El gate nativo Windows está preparado pero no fue ejecutado aquí.

## FIX01 — Compatibilidad del arnés con MinGW

El GCC de Windows del usuario produjo un error interno en choose_baseaddr
al compilar main de la prueba original. Para eliminar el uso de atributos
sysv_abi en C bajo MinGW, el arnés utiliza exclusivamente la ABI nativa de
Windows. Un puente ASM de pruebas traduce las llamadas de entrada y salida
al convenio interno HarbourRust, conserva RDI/RSI en las entradas y reserva
shadow space y alineación de stack en callbacks. El stub de clonación float
es deliberadamente no retornante (esta fixture no prueba DATA float).

No se modifica src/object_array.s ni el compilador. En Linux se volvieron a
ejecutar ambas variantes, incluida la ABI Microsoft mediante ms_abi en el
arnés del emisor Windows: PASS normal y ASan/UBSan (detect_leaks=0). El
ensamblador y ejecutable PE de MinGW real siguen pendientes de validación
en Windows. No se necesita reconstruir hbc para este gate.
