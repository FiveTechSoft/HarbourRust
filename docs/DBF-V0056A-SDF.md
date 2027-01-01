# V0056A — COPY TO SDF (subconjunto nativo)
Base: V0055B acumulada en HarbourRust_V0048.zip. La validación final
de esa base y de este incremento en Windows corresponde al propietario.

## Uso
```harbour
USE Clientes
COPY TO "Clientes.txt" SDF
CLOSE DATABASES
```
También admite COPY TO nombre SDF y COPY TO (cRuta) SDF. La función
HrDbExportSdf(cRuta) retorna lógico; la orden aborta ante rechazo.
La extensión omitida es .txt para el comando y .sdf para la función;
se admiten explícitamente .txt y .sdf. Nunca sobrescribe archivos.

TDBFTable incorpora ExportSdf(cPath) bajo -DHR_DBF_SDF, usando
EnterArea y restaurando el área previa, con cLastError según contrato.
No se modifica ninguna aplicación ni se introduce una clase nueva.

## Contrato
Una fila por registro, anchuras físicas de cada descriptor C/N/F/D/L,
sin marca de borrado, cabecera, separador, BOM ni EOF DOS; CRLF final.
C conserva exactamente los bytes y espacios, rechaza CR/LF, NUL,
DEL y demás controles salvo TAB. N/F decimal exacto justificado a
derecha, escala del descriptor; blancos significan cero; overflow
rechazado. D YYYYMMDD o ocho espacios. L T/F según el decodificador.
No se convierte codepage.

Se reutiliza el recorrido de vista de V0055A (orden, filtro, scope y
SET DELETED), buffer de transferencia, creación exclusiva, decodificadores
y encoders existentes. Rechaza relaciones, área compartida, memo, tipos
no soportados. El cursor y los archivos fuente se preservan.
Límite del buffer: 1 GiB; no streaming ni garantía de interoperabilidad
con un Harbour real. Sin cláusulas adicionales, RDD externo ni ARM64.
No se modifica el ABI previo; nuevo hrdbf_app_export_sdf(path,len,strict).
Windows requiere ASM regenerado (marcador HRDBF_V0056A_SDF).
No se distribuye ASM Windows viejo ni binarios.

## Validación
Linux x86-64: cargo release PASS (9 warnings previos); test específico
SDF PASS, incluyendo NTX/CDX, filtros, scopes, clase, 600 registros,
preservación de archivos y rechazo de caracteres de control.
Win64 GCC ms_abi mock PASS; no PE64 físico.
