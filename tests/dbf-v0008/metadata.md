# Metadatos DBF

El adaptador nativo x86-64 consulta la estructura de la tabla activa por posición entera, desde 1. FieldName y FieldType devuelven copias de las cadenas. FieldLen devuelve el ancho físico y FieldDec los decimales del descriptor. También acepta hb_FieldType, hb_FieldLen y hb_FieldDec. Sin tabla o fuera de rango devuelve cadena vacía o cero. No admite el RDD externo ni argumentos Dyn.

Desde la raíz de HarbourRust, con el compilador actualizado, ejecuta en PowerShell

```powershell
.\target\release\hbc.exe .\tests\dbf-v0008\metadata.prg metadata.exe
if ($LASTEXITCODE -eq 0) { .\metadata.exe }
```

Compara las líneas con metadata.txt ignorando los espacios de presentación. Las dos tablas se abren en modo de solo lectura.

En Linux x86-64, `sh tests/dbf-v0008/check_metadata.sh` verifica los tamaños de los bloques de áreas de Windows y Linux y ejecuta la rutina ensamblada contra el adaptador de Linux con GCC. Si se regeneran los adaptadores, verifica los desplazamientos de hrdbf_area y hrdbf_field y los tamaños de hrdbf_wa antes de distribuir. Esta prueba directa no compila el PRG.
