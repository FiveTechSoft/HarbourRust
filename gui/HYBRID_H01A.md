# H01A - TLogin Universal

Base: V0022 + H01 + fix01 + fix02.
Implementado en fuente: propiedad lShowPassword y botón Ver / ocultar clave; reutiliza TPasswordEdit.TogglePassword. El rechazo sigue limpiando y enmascarando la clave.
Las otras propiedades nuevas son exclusivamente reservas de API, sin efecto funcional: recordar usuario, recuperación, doble autenticación, Microsoft, Google, correo, WhatsApp, SMS, TOTP. No habilitan acceso. El login sigue rechazando todas las credenciales.
Prueba manual: escribir clave, alternar dos veces, comprobar máscara y texto, enviar y comprobar limpieza, cancelar. Probar también lShowPassword=.F.
Pendiente: compilación y ejecución Windows; no se dispone de cargo ni MinGW en este entorno. No probado Linux/macOS/Web.
