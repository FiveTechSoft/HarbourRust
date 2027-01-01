# B16E — Ensamblador interno y línea base de rendimiento
Base: HarbourRust_V0042.zip (SHA-256 e783e014b76d9731bebb539e5d74f7d715c5e775966fc9b399dbd16e1989c9c1), incluye B16B1/B2/B3 hasta V0045. Instalar primero.
- src/hasm.rs: SSE2 de GCC (punpcklqdq, punpckldq, pcmpeqd, paddb, paddd, psubd, pandn, psrldq, movhps, movd memoria). Se conserva la lista de importaciones Win32 actual. Sin cambio ABI, GUI, login, web o Android.
- Benchmark sintético 1.000/5.000 filas, NTX/CDX: construcción de índice y tres aperturas/conteos/100 seeks; resultados y bytes readonly validados. Tiempo de pared incluye arranque, apertura y cierre; caché no controlada. No afirma mejora de velocidad ni mide CPU/RAM.
## Linux x86-64
Cargo release (9 avisos previos), tests SSE2 2/2, B12C PRG nativo sin --external-as y rechazo de formas inválidas PASS. B15F 13/13 (GUI y Win64 simulados), 4 combinaciones B16E PASS. Evidencia adjunta.
## Windows
cargo test --bin hbc hasm::gcc_sse_forms_tests
cargo build --release
python -u .\tests\dbf-v0008\check_b16e_perf.py --compiler .\target\release\hbc.exe --mingw-bin C:\mingw64\bin --report B16E-new.json

Pendientes: Windows real, Harbour externo, archivos grandes/compartidos, instrumentación CPU/RAM, fallos de escritura, NetErr y aprobación del usuario. No se considera cerrado B16E.
