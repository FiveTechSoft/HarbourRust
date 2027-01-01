# Dashboard Buttons V0001 (experimental, opt-in)
Base: HarbourRust V0008, compatible con la cadena DBF hasta B06D_fix01.
No se modifican los archivos DBF ni sus pruebas. El respaldo contiene un
renderer de botones owner-drawn GDI y los temas 0–4; los scripts v7 contienen
parte del tema 5, pero ese tema no estaba habilitado en el ensamblador
acumulado usado por hbc. Se reutiliza la infraestructura existente.

## API
- GuiSetTheme("DASHBOARD") o GuiFormTheme(nForm,5).
- UI_SetProp(nButton,"nButtonStyle",n): 0 principal, 1 secundario,
  2 peligro. UI_GetProp devuelve el rol. Solo se admiten botones registrados,
  no se admiten valores fuera del rango.
- TButton:nButtonStyle: propiedad de la clase original, no de una clase nueva.
- Constantes HR_THEME_DASHBOARD y HR_BUTTON_PRIMARY/SECONDARY/DANGER en
  los encabezados declarativos.
- Los roles son persistentes al alternar temas durante la vida del boton;
  solo se dibujan con tema DASHBOARD. Los temas 0–4 conservan su dibujo.
- El nuevo tema usa rellenos indigo, suaves o rojo suave, contorno,
  redondeo de 20 unidades, estados presionado/deshabilitado y foco interior.
  Browse conserva fondo claro y tiene encabezado indigo.

## Fuentes
Se modifica directamente src/hrgui_win.s, el runtime acumulado.
Se sincronizan los cambios correspondientes en gui/generate_win.py y
gui/v7_*.py modificados, sin regenerar el archivo completo (la divergencia
preexistente entre el generador y el ensamblador acumulado permanece).
**No ejecutar gui/generate_win.py** para esta entrega.

## Pruebas ejecutadas en Linux
- Ensamblado y enlace de la ABI Win64 bajo mocks GNU y ejecución de
  tests/gui-native/run_mock.sh --dashboard-buttons: OK.
  Comprueba colores de los roles, presionado, deshabilitado, geometria,
  foco, restauracion del DC, rechazo de propiedades invalidas, persistencia
  de roles y retorno a temas heredados.
- tests/gui-native/run_mock.sh: OK (ODBC, modal stack, WM_QUIT, Fix03,
  evento de Browse y ABI V6).
- tests/gui-native/run_mock.sh --window-layout: OK.
- Sintaxis Python de los emitters modificados: OK.

No hay Cargo, Windows ni hbc ejecutable en el entorno de preparación.
Falta validar compilación mediante hbc/ensamblador propio y apariencia
en Windows. No se declara aprobación visual ni regresión DBF ejecutada.
