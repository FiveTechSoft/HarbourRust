# V0004 revisión 02 — distribución y superficies
Aplicar sobre V0003 con el incremental V0004 preliminar. Este ZIP sustituye tres archivos y agrega esta nota.
- VMYSL: navegación lateral, cuatro indicadores de mayor tamaño, área central de bases/tablas y registros. Conserva callbacks y consultas ADO anteriores.
- Runtime: fondo de ventana DASHBOARD mediante WM_ERASEBKGND y GDI, texto estático claro, paleta de Browse y encabezado DASHBOARD, botones violetas. Invalida controles al cambiar tema.
- CARD VALUE: superficie de botón nativo sin callback; no es todavía una clase CARD independiente. SIDEBAR se compone de botones. No se implementaron gráficas reales, iconos vectoriales ni búsqueda nueva en esta revisión.
- No regenerar src/hrgui_win.s con gui/generate_win.py: los cambios son directos sobre el ensamblador acumulado; el generador no está sincronizado.
- Pruebas: clang COFF Win64 ensambló correctamente; run_mock.sh pasó ODBC, modal stack, WM_QUIT y ABI V6. No hay Cargo ni Windows real en este entorno; falta compilar PRG y verificar visualmente, conexión y cambio de estilo en Windows. Las pruebas mock no validan el resultado visual.
