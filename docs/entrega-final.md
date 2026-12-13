# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/JS-SeokMin/Flutter
- APK: `app-release.apk`, adjunto en la plataforma de entrega.
- Problema que resuelve: Centraliza la gestión de tareas y permite llevar un seguimiento claro de los estados, evitando la dispersión de información.
- Usuario objetivo: Usuarios que necesitan organizar y monitorear sus pendientes de manera estructurada.
- Historial: El repositorio cuenta con al menos 16 commits registrados.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/01-lista.png)
- **Listado remoto:** Muestra las tareas consultadas desde la API de práctica, separadas por su prioridad, con la posibilidad de buscar títulos y filtrar por pendientes.

![Detalle de una tarea](capturas/02-detalle.png)
- **Detalle de una tarea:** Despliega la información completa del ítem seleccionado (ID, descripción, prioridad, estado y usuario) y habilita acciones para marcarla como completada, editar su título o eliminarla.

![Formulario y validación](capturas/03-formulario.png)
- **Formulario y validación:** Presenta el formulario de creación de tareas con los campos de título, descripción y selector de prioridad, junto con las reglas de validación antes de guardar.

![Error recuperable y Reintentar](capturas/04-error.png)
- **Error recuperable y Reintentar:** Maneja las excepciones de red y API mostrando un mensaje claro, sin bloquear la interfaz, y ofrece un botón Reintentar para recuperar la consulta.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: `https://jsonplaceholder.typicode.com` con `GET /todos?userId=3`, `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`.
- Flujo comprobado: Carga inicial de tareas remotas, consulta de detalle, filtrado en memoria, persistencia local del nombre en `/settings` y operaciones con confirmación.
- Pruebas: `flutter analyze` sin errores y `flutter test` superando las pruebas automatizadas.
- Limitación conocida: JSONPlaceholder simula las escrituras pero no persiste los cambios en el servidor; además, la preferencia de configuración es local y no una sesión autenticada.
