# DT Tracker · Seguridad antes de publicar

## Qué protege esta versión

La aplicación consulta el detector nativo de root o jailbreak antes de iniciar la sesión de Flutter y al volver al primer plano. Una detección impide abrir la interfaz. Si la comprobación falla o tarda más de ocho segundos, la interfaz queda oculta hasta que una nueva comprobación tenga éxito. El modo desarrollador por sí solo no es motivo de bloqueo.

La comprobación local puede producir falsos positivos o pasar por alto un sistema modificado. No impide instalar un APK externo, no revoca tokens, no detiene todos los procesos nativos en segundo plano y no sustituye los controles del servidor.

## Controles externos pendientes de verificación

1. En [Play Console](https://support.google.com/googleplay/android-developer/answer/13857328), abrir **Protected with Play / App integrity → Store listing device checks** y seleccionar **Device integrity checks**. Verificar el alcance antes de activar el filtro. Google Play restringirá la distribución a dispositivos que superen la comprobación. Puede afectar a emuladores y a equipos sin certificación.
2. En iOS la aplicación solo puede decidir si permite el acceso después de instalarse. Verificar el arranque y la reanudación en iPhone físico. [Apple documenta las limitaciones de App Attest](https://developer.apple.com/documentation/devicecheck/assessing-fraud-risk).
3. Integrar [Firebase App Check](https://firebase.google.com/docs/app-check) con Play Integrity y App Attest, registrar las aplicaciones y validar también el token en la API propia. Medir primero los rechazos en pruebas. Activar la exigencia en producción sin habilitar antes los clientes compatibles interrumpiría el acceso legítimo. Mantener los controles de identidad, tenant y propiedad de cada recurso.
4. Validar en Firebase y Google Cloud las huellas de **Play App Signing** para Google Sign-In y Maps. Restringir cada clave de Maps por aplicación y API. Las claves de cliente se pueden extraer del paquete.

## Datos que requieren atención

| Datos | Exposición posible | Comprobación pendiente |
| --- | --- | --- |
| Coordenadas, recorridos, geocercas, matrículas, identificadores de rastreador y ubicaciones compartidas | Pueden revelar domicilio, horarios y relaciones personales. Las cachés locales pueden sobrevivir al cierre de sesión. | Probar con dos usuarios y dos entornos que las reglas desplegadas aíslan los recursos. Revocar el acceso compartido y comprobar el resultado en ambos dispositivos. |
| Nombre, correo, UID y fotos de perfil o vehículo | Las URL de descarga de Firebase Storage actúan como enlaces de acceso. La aplicación almacena imágenes en caché. | Revisar caducidad o revocación de enlaces, eliminación de imágenes y limpieza de cachés al cambiar de cuenta. |
| Tokens de sesión, PIN de desvinculación y datos de seguridad | Las reglas de Firestore permiten al dueño leer el documento completo de usuario. Restringir la escritura del campo security no oculta su contenido. | Confirmar que verificadores del PIN y secretos solo residen en documentos privados del servidor. Comprobar límites de intentos y revocación de sesiones. |
| Tokens push, UUID de instalación, nombre de geocerca e identificadores de eventos | Los mensajes que muestra directamente el sistema pueden aparecer en la pantalla bloqueada. El registro de un token anterior puede sobrevivir al cierre de sesión. | Enviar avisos genéricos sin ubicaciones ni nombres sensibles. Desvincular en el backend los tokens al cerrar sesión, cambiar de cuenta o revocar acceso. |
| Preferencias de usuario y vehículo seleccionado | SharedPreferences guarda identificadores locales sin cifrado propio. Android tiene las copias de seguridad de la app desactivadas. | No guardar credenciales en preferencias. Revisar transferencias entre dispositivos y copias de seguridad en iOS. |

## Prueba de aceptación

- Probar por instalación de Google Play con una cuenta de demostración. Rechazar ubicación y alertas, configurar el PIN si falta y consultar un vehículo con posición conocida.
- Abrir **Ajustes → Permisos opcionales**. Activar y revocar cada permiso por separado. Validar **Mi ubicación**, las alertas, el inicio de sesión de Google y las fotografías.
- Probar la vuelta desde segundo plano y desde los ajustes del sistema. Verificar el bloqueo en dispositivos de prueba con root o jailbreak conocidos, además de un dispositivo sin modificaciones.
- En macOS ejecutar `flutter pub get`, `cd ios && pod install` y validar la compilación firmada en Xcode. Revisar y versionar el `Podfile.lock` regenerado. El archivo anterior del repositorio no refleja los plugins actuales.
