# VMYSL – FIX01 de V0003
Error observado en Windows al seleccionar facturas: COM HRESULT 0x80020009
durante el SELECT COUNT. Es una excepción de IDispatch y no identifica
por sí misma la causa MySQL. No es un error de lectura de fechas o decimales.

Cambios solamente en el PRG del visor:
* Validación de los nombres de base/tabla devueltos por el Browse.
* Nombres y SQL en cadenas locales tipadas y concatenaciones simples, con
  identificadores MySQL escapados. COUNT conserva CAST a texto y tiene alias.
* Ante error, conserva HRESULT, intenta leer ADO Connection.Errors(0)
  Description, y muestra la consulta SQL exacta y el detalle en un MsgStop.
  Si ADO no devuelve detalle, se muestra de todas formas HRESULT y SQL.
  No muestra cadena de conexión ni contraseña.
* Mantiene navegación, conteo, orden de clave primaria y contraseña oculta.

Aplicar sobre V0003, cerrar el visor antes de reemplazar el PRG.
No es necesario reconstruir hbc.exe:
    .\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
    .\vmysl_hr.exe

Validación: comparación de la fuente y prueba Python de los fragmentos SQL,
incluido escape de identificador con backtick. No dispone de Rust/hbc/Windows
ni conexión a la base del usuario. La causa definitiva está pendiente de
reproducir el error con el diagnóstico o confirmar que la tabla abre.
