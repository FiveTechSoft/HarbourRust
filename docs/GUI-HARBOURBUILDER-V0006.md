# HarbourRust GUI V0006 — WebView2 Win64 y demostraciones visuales

Incremental sobre V0005. No contiene ejecutables, DLL ni motores de terceros.
Conserva el motor Win32 anterior y añade un host WebView2 real mediante COM.
Se necesita Microsoft Edge WebView2 Runtime y WebView2Loader.dll x64 junto
al EXE; el runtime no es generado por HarbourRust.

## Prueba en Windows (PowerShell, raíz del proyecto)

```powershell
cargo build --release
.\target\release\hbc.exe .\tests\gui-native\webview_v6.prg webview_v6.exe
.\tests\gui-native\setup_webview2.ps1
.\webview_v6.exe
Get-Item .\webview_v6.exe, .\WebView2Loader.dll | Select-Object Name, Length
```

Si la política de ejecución bloquea el script, se puede usar
`powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\gui-native\setup_webview2.ps1`
(solo para esa ejecución). El script descarga el paquete oficial Microsoft.Web.WebView2
versión 1.0.3650.58 desde NuGet, verifica que la DLL sea PE AMD64 y verifica
Authenticode cuando hay firma. No modifica una DLL ya existente ni instala el runtime.
Para descargar el runtime si falta:
https://developer.microsoft.com/microsoft-edge/webview2/#download-section

El mapa se abre inicialmente. Pulsa HTML, Mapa, Globo y Escena 3D; arrastra
con el mouse y utiliza la rueda. Pulsa Estado: 2 significa listo. Pulsa
Evaluar JS y después Resultado para ver el JSON en consola. El botón Internet
es optativo y solicita https://example.com. Las tres demos no necesitan internet.

## API

| Función | Comportamiento |
|---|---|
| UI_WebViewNew(parent,x,y,w,h) | Crea host nativo y solicita entorno/controlador COM asíncronos. NIL en fallo inmediato. |
| UI_WebViewLoad(h,url) | Navegación a URL. |
| UI_WebViewLoadHTML(h,html,base) | HTML directo; base debe ser cadena vacía. |
| UI_WebViewGoBack / GoForward / Reload / Stop(h) | Historial, recarga, parada. |
| UI_WebViewGetUrl(h) | URL actual. |
| UI_WebViewCanGoBack / CanGoForward(h) | Disponibilidad del historial. |
| UI_WebViewEvaluateJS(h,js) | Solicita evaluación asíncrona. Alias UI_WebViewEvalJS. |
| HrGuiWebViewStatus(h) | 1 inicializando, 2 listo, -1 fallo. |
| HrGuiWebViewError(h) / HrGuiWebLastError() | HRESULT firmado de error por host / último error del motor web. |
| HrGuiWebScriptStatus(h) | 0 sin solicitud, 1 pendiente, 2 resultado listo, -1 fallo. |
| HrGuiWebScriptResult(h) | Resultado JSON cuando está listo. |
| HrGuiWebViewDemo(h,mode) | 1 mapa, 2 globo, 3 escena. |

Se acepta una navegación pendiente mientras inicializa (la última reemplaza
la anterior). El host adapta el rectángulo del controlador al panel, cierra
y libera sus referencias COM al destruirlo. El loader y la inicialización STA
permanecen hasta terminar el proceso; callbacks estáticos no se reutilizan
por seguridad frente a finalizaciones tardías. Límite: 16 hosts durante la vida
del proceso, una evaluación JS en curso por host, entradas de hasta 4095
unidades UTF16, resultados JS hasta 3999 unidades UTF16. No se ofrece un
puente de mensajes JS hacia PRG ni eventos de navegación completos todavía.
El adaptador de clase gui/webclasses.prg es experimental y opcional.

## Demostraciones originales integradas

- Mapa: cuadrícula de latitud/longitud, marcadores, zoom y arrastre;
  hrMapSetRegion(lon,lat,zoom), hrMapAddPin(lon,lat,name), hrMapClearPins().
  No incluye cartografía, calles, geocodificación ni rutas.
- Globo: proyección de esfera, cuadrícula, marcadores, rotación y arrastre;
  hrGlobeSetRegion(lon,lat), hrGlobeAutoRotate(bool). Sin fotos de satélite.
- Escena 3D: geometría procedural cúbica y piramidal, proyección en perspectiva,
  rotación y zoom; hrSceneSetObject("cube"/"pyramid"), hrSceneOrbit(x,y).
  No es un motor completo de modelos 3D ni importa archivos/texturas.

Son páginas Canvas originales integradas en el EXE, ejecutadas mediante
WebView2. No equivalen a la implementación completa de TMap, TEarthView
ni TScene3D de HarbourBuilder. Los otros sistemas operativos están pendientes.

## Validación

`bash tests/gui-native/run_mock.sh`: PASS en Linux/GCC (ABI Microsoft x64
simulada): regresión V1-V5, loader ausente, creación asíncrona, QI, navegación
encolada, dimensiones, historial, resultados JS, cierre y callback tardío.
JavaScript de las tres páginas: sintaxis comprobada con Node.
La compilación real de hbc/PE64 y la prueba con WebView2 en Windows están
pendientes: no había Cargo/Rust ni runtime WebView2 en este entorno.
`tests/gui-native/run.ps1` incluye compilación de webview_v6, no ejecuta
automáticamente la demo web porque requiere la DLL.

Referencia oficial:
https://learn.microsoft.com/microsoft-edge/webview2/get-started/win32
