# B15C — búsqueda, filtros y orden integrado en TDataSource

Base acumulada V0037 (B14D6 fix01, B14D7 y B14D8 aprobados en Windows).
Perfil optativo: definir `HR_DBF_DATASOURCE_VIRTUAL_QUERY` además del
perfil de Browse/DBGrid virtual existente. También se puede usar el perfil
de consola DBF sin GUI para las mismas operaciones sobre el origen.

## Sintaxis y semántica

No se crean clases, controles externos, caché de filas ni expresiones
de macro del usuario. El formulario sigue usando el mismo TDataSource.

```harbour
// DBF e índice ya abiertos por su propietario, Browse/Grid ya vinculados.
// El índice 1 corresponde, por ejemplo, al campo CLAVE.
IF oSource:SetOrder(1)
   oSource:Search("B")             // prefijo nativo, primera clave visible
ENDIF
oSource:FilterBy(1, "=", "B")      // igualdad C, con padding DBF
oSource:FilterBy(2, ">=", "20.00") // N, comparador de decimal exacto
oSource:FilterBy(3, "=", .T.)      // L, lógico
oSource:ClearFilter()
oSource:SetOrder(0)              // orden físico
```

- `SetOrder(n)`: selecciona orden numérico existente 1..OrderCount o 0
  para orden natural. Ordena en la navegación RDD, no en el ListView;
  mueve al primer registro visible y recarga conteo/selección. No crea
  índices implícitos, ni interpreta clicks de cabecera como un orden
  no existente. Conserva estado de scopes y filtros propios del RDD.
- `Search(cKey)`: busca texto/prefijo sobre índice de carácter activo
  (no vacío, longitud <= tamaño de clave). Reutiliza Seek y aplica
  visibilidad nativa. Si no existe, deja EOF y deselecciona las vistas;
  devuelve .F. El orden no activo, clave no C, o valor inválido son
  rechazados sin mover el registro. No hace búsqueda general por
  subcadena, ni búsqueda sobre índices numéricos o fechas.
- `FilterBy(nField,cOperator,xValue)`: reemplaza el filtro del área
  con un único criterio validado, y navega al primer registro visible.
  No concatena criterios sucesivos. Campos C, L, N hasta posición 127.
  C: igualdad/desigualdad exacta y sensible a mayúsculas, literal
  ASCII imprimible y ancho 1..60 bytes (el bytecode de la RDD ocupa
  a lo sumo 64 bytes incluyendo el NOT); se rellena con blancos
  al ancho del campo sin truncamiento. Una cadena con ambas clases de
  comilla se rechaza. Campos L: =, ==, <>, != y valores lógicos.
  Campos N: =, ==, <>, !=, <, <=, >, >=, ancho hasta 16 y escala hasta
  16; decimal sin exponente ni agrupación, coeficiente escalado de hasta
  17 dígitos y sin redondeo. Se permiten número o texto decimal
  validado; un valor numérico cuya representación no conserva su
  valor se rechaza. No se aceptan F/D/M ni expresiones libres de
  usuario, puesto que la RDD nativa puede abortar ante sintaxis inválida.
- `ClearFilter()`: quita filtro y vuelve a GoTop, sin tocar orden,
  scopes ni SET DELETED. `FilterText()`: devuelve expresión actual
  del área (vacía si no hay filtro).
- Filtros y orden pertenecen al área compartida por los controles,
  no al Browse individual. No hay soporte de orden/filtro sobre
  snapshots ADO/arrays en este perfil.
- El origen verifica CanNavigate antes de cambiar consulta (guardia
  de controles sucios y vistas/registro desfasados). Tras un cambio
  usa AfterMove y su cancelación de edición de celda, sincronización
  del formulario, conteo y selección de Browse y Grid. La ruta
  virtual conserva su mapeo original vía OrdKeyCount/OrdKeyNo/OrdKeyGoto.
- Cambios de orden/filtros hechos directamente por otra instancia,
  modificaciones externas de contenido y concurrencia siguen requiriendo
  refresco explícito. La vista no materializa las filas, pero contar
  y buscar ordinal filtrado puede recorrer el archivo: no se promete
  latencia constante con filtros, scopes o registros borrados.
  No se cambia la política de edición por separado de B15A/B15B.

## Pruebas

```powershell
python -u .\tests\dbf-v0008\check_b15c_virtual_query.py --compiler $hbc --mingw-bin C:\mingw64\bin
python -u .\tests\dbf-v0008\check_b15c_virtual_query.py --compiler $hbc --mingw-bin C:\mingw64\bin --gui
```

En Linux: el mismo script sin --gui ejecuta sobre DBF/NTX real y comprueba
orden físico/índice, búsquedas con y sin coincidencia, filtros C/N/L,
rechazos recuperables, área independiente, y bytes DBF intactos.
Con --gui --compile-only en Linux se compila todo el programa PE64.
Windows real pendiente (no inferido a partir de compilación cruzada).
