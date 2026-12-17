# Arx

## Proyecto
- Nombre: Arx.
- Producto: gestor de contraseñas offline-first.
- Tecnologías: Flutter y Dart.
- Plataforma principal: Android.
- Plataforma futura: Windows.
- Flutter Web se utilizará exclusivamente para visualizar y probar la interfaz durante el desarrollo.

## Reglas de desarrollo
- Mantener el código modular, legible y mantenible.
- Evitar abstracciones innecesarias y sobreingeniería.
- Reutilizar componentes cuando sea apropiado.
- Respetar las convenciones de Flutter y Dart.
- No instalar dependencias sin justificar su necesidad y solicitar autorización.
- No modificar funcionalidades ajenas a la tarea solicitada.
- No realizar commits, pushes ni operaciones destructivas sin autorización explícita.
- No tomar decisiones importantes de arquitectura sin aprobación.
- Mantener la documentación sincronizada con la implementación.
- Ejecutar `flutter analyze` y `flutter test` después de cambios relevantes.

## Seguridad
- Priorizar la seguridad y privacidad.
- No implementar algoritmos criptográficos propios.
- No utilizar credenciales reales durante el desarrollo.
- No registrar contraseñas, claves criptográficas ni secretos en logs.
- No almacenar información sensible sin protección criptográfica adecuada.
- No introducir mecanismos inseguros como soluciones temporales.
- Separar los servicios específicos de plataforma de la interfaz.
- Las implementaciones simuladas para Web deberán utilizar exclusivamente datos ficticios.
- No considerar una funcionalidad segura únicamente porque compile o supere pruebas funcionales.

## Comunicación
- Responder en español.
- Utilizar inglés para identificadores de código.
- Entregar informes concisos.
- Indicar archivos modificados, resultados de pruebas, problemas pendientes y decisiones asumidas.
- Evitar repetir información que ya esté documentada.
