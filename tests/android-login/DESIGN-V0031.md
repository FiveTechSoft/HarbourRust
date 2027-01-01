# V0031 — presentación Android
Aplicar sobre V0030. Solo cambia el backend visual TLogin.java. Conserva el generador, paquete, firma, PRG y comportamiento de autenticación preliminar (rechaza todas las credenciales). Diseño azul marino, tarjeta, campos y botones redondeados, scroll y tratamiento de insets. Sin WebView. FLAG_SECURE se conserva. No se implementan temas seleccionables ni autenticación real.

Prueba Windows: powershell -ExecutionPolicy Bypass -File .\tools\build-android-login.ps1
Luego adb install -r .\target\android-login\login.apk y adb shell am start -n org.harbourrust.login/.TLogin
Verificar teclado, rotación, pantalla pequeña, mostrar clave, recordar usuario, intentos, cancelar y recuperación. No se ha compilado con SDK ni probado físicamente en el entorno de entrega.
