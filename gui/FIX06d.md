# Fix06d — evidencia escalar local en metodos GUI

Base Fix06c. El log Windows confirma compilacion de las tres pruebas
method_transfer_fix06c, method_string_fix06b y form_inherit_fix06.
VMYSL avanza hasta tcombobox__item: argumento 1 objeto en una llamada
con parametro sin evidencia. El indice es un LOCAL tipado I64
(ej. i := Int(::oProfileDriverCombo:Value)); al pasarlo a Item(i)
se omitia su evidencia, y se activaba DEFAULT_DYN.

Se amplia la evidencia a I64, Bool y Str comprobados en metodos
ordinarios cuando el llamador ya tiene su firma inferida. Los
constructores y sus reenvios sinteticos mantienen el contrato
anterior. No se convierte cualquier Dyn en evidencia ni se retira
la proteccion de objetos. La evidencia de Int(...) y StrOwn
introducida en los Fix06b/c se conserva.

Para el caso siguiente de Browse:SetCell, que recibe cadenas propias
y valores locales etiquetados obtenidos de COM/GUI, se permite el
puente ya existente DYNARG-1 en un parametro StrOwn de un metodo
GUI Windows. Codegen existente comprueba tags de cadena 2/4 y
copia la cadena; rechaza cualquier otro tag. No se aplica a
parametros byref, temporales, ni Str prestado. Sin cambios de ABI
ni codigo de emision. No modifica VMYSL ni sus clases/temas.

Nueva prueba: Item(i) sin indice literal en esa posicion, GetCell y
SetCell con indices locales, cadena propia, cadena Dyn de una
propiedad nativa y conservacion del valor del llamador.

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06d.ps1
    .\target\gui-native\control_args_fix06d.exe
    .\target\gui-native\method_transfer_fix06c.exe
    .\target\gui-native\method_string_fix06b.exe
    .\target\gui-native\form_inherit_fix06.exe
    .\vmysl_hr.exe

La compilacion real de esta correccion sigue pendiente (no existe
cargo/rustc/Windows en el entorno de entrega). Ejecutar solo los
binarios compilados con exito. No se da por resuelta toda la
inferencia dinamica; el cambio se limita a los casos documentados.
