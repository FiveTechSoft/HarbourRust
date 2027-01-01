# V0004 preliminar — Dashboard VMYSL
Aplicar sobre HarbourRust_V0003.zip. No sustituye el Dashboard Engine completo.
- Indicadores del visor conectado: bases y tablas listadas (tope previo 10000), COUNT exacto de tabla cuando válido, consultas de paginación contabilizadas por el visor y ocupación de página. No ejecuta SQL adicional ni abre otra conexión.
- CARD, BADGE, ICON, SIDEBAR y SEARCHBOX son alias declarativos de controles existentes, no controles pintados especializados. PANEL y BROWSE ya existían. La barra de página es textual; CHART BAR/LINE/PIE/DONUT nativos y búsqueda funcional quedan pendientes.
- DASHBOARD (5) usa la paleta oscura de Browse y fuentes/botones modernos existentes. No es un tema oscuro integral. SET STYLE OF handle TO id acepta controles y formularios; -1 hereda. SET APPLICATION STYLE TO "DASHBOARD" configura globalmente. IDs 0 CLASSIC, 1 MODERN, 2 KMANAGER, 3 DARK, 4 SYSTEM, 5 DASHBOARD. Cambio en el visor sin recrear controles. El layout conserva navegación y añade una franja superior, no un menú lateral completo.
- El generador original no reproduce el ensamblador acumulado (faltan 11 símbolos). Se parcheó directamente el ensamblador original, conservando sus símbolos, y se actualizaron los módulos de temas Python. No regenerar src/hrgui_win.s hasta reconciliar el generador.
- Pruebas: ensamblado COFF x64 con clang y mock Linux de GUI/ODBC/modal, incluyendo tema 5 global/formulario/control. Sin cargo, compilación PRG, Windows real ni servidor ADO disponibles.

## Windows PowerShell (desde raíz)
```powershell
cargo build --release
.\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
```
Verificar login, DSN, selección de base y tabla, indicadores, navegación, cambio de estilos y cierre. No usar como versión final sin estas pruebas.
