# V0056B fix01 — evaluación constante de ASM grande

Base: V0056B acumulada (Windows: 31 PASS, 0 FAIL, 2 SKIP según
ejecución aportada por Benjamín).

El macro lf_str! de src/hbc.rs escanea cada byte de los archivos ASM
para rechazar CR/CRLF. Al crecer los blobs, el lint de Rust
long_running_const_eval provoca error aunque el bucle sea finito.

Se permite exclusivamente ese lint en la constante de comprobación.
No se desactiva el assert CRLF ni ningún control general del compilador.
No se modifica el código emitido, el motor DBF ni la ABI.
No requiere regeneración ASM por sí solo.

Prueba independiente con el macro real: blob LF >850 KB aceptado con
-D long_running_const_eval; blob CRLF rechazado por el assert.
Cargo build --release, sin RUSTFLAGS: PASS en Linux.
Windows físico pendiente. Ejecutar normalmente cargo build --release.
