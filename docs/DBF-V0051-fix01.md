# V0051 fix01 — nombres únicos en prueba B16B6
El reporte Windows aportado por Benjamín indica que la fase NTX pasó, y
la siguiente compilación CDX no pudo sobrescribir probe.exe por un
bloqueo del sistema (OS error 32). No llegó a ejecutar el caso CDX.
La prueba reutilizaba nombres de fuente y ejecutable. Se asigna ahora un
basename consecutivo para cada compilación dentro de la misma carpeta
temporal, manteniendo fixtures y verificaciones idénticos.
No se modifica el compilador, ASM, runtime o biblioteca, ni se ignoran
errores de compilación/ejecución. No requiere recompilar hbc.
Prueba aislada en Linux con hbc V0051: PASS (NTX/CDX, clase, bytes y
rechazos). Windows pendiente de repetir por el propietario.
Aplicar sobre V0051 y repetir check_b16b6_skipunique.py y el gate B16F.
