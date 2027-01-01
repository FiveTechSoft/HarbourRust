# Diagnóstico de UI_FormNew con DBF activo

La prueba Windows anterior llegó a Formulario: NIL, error: 1, antes de abrir
el archivo DBF. No se ha confirmado aún la causa en Windows. Se alinean
explícitamente los nombres de clases UTF-16 y se comprueba correctamente
ATOM de RegisterClassExW (16 bits).

El diagnóstico no modifica el contrato de HrGuiError(). Los nuevos
HrGuiFormStage(), HrGuiWinError() y HrGuiFormArgTag(n) informan de la
última creación de formulario. Etiquetas esperadas: 4, 0, 0.

- 0: formulario creado.
- 101: LoadLibraryA(user32).
- 110–141: GetProcAddress de user32 (orden de apis en gui/generate_win.py).
- 150: LoadLibraryA(kernel32).
- 151: resolución de GetModuleHandleW.
- 152: GetModuleHandleW.
- 153: RegisterClassExW.
- 202: límite de handles.
- 203: conversión del título UTF-8/UTF-16.
- 204/205: etiqueta del ancho/alto.
- 206: CreateWindowExW.

HrGuiWinError devuelve GetLastError recogido inmediatamente cuando falla
una API de inicialización o de creación de ventana; cero no implica que
un error de validación o conversión sea inexistente.

Pruebas simuladas GCC: regresión V1–V3, registro de clase fallido, creación
fallida, ancho con tipo incorrecto y creación exitosa. Pendiente prueba
de compilación y ejecución PE64 con DBF en la computadora Windows.
