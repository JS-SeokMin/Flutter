# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

**Problema:** las actividades académicas dispersas dificultan saber qué sigue
pendiente y qué ya se completó.

**Usuario objetivo:** estudiantes que organizan tareas y entregas académicas
semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para planificar lo que debo hacer.
   Criterio: cada tarjeta muestra el título, la prioridad y el estado.
2. Como estudiante, quiero abrir una tarea para consultar sus datos completos.
   Criterio: al tocar una tarjeta, el detalle muestra su ID, descripción,
   prioridad, estado y usuario.
3. Como estudiante, quiero crear tareas para registrar nuevos pendientes.
   Criterio: un formulario guarda una tarea válida y esta aparece en la lista.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en la lista y en el detalle.
5. Como estudiante, quiero eliminar una tarea terminada para mantener mi lista
   organizada. Criterio: después de confirmar, la tarea ya no aparece en la
   lista.

### Modelo de datos

`Task` contiene `id` (entero único), `title` (texto), `description` (texto),
`priority` (Alta, Media o Baja), `isCompleted` (booleano) y `userId` (entero que
identifica al usuario de prueba). Los datos actuales son locales y no requieren
inicio de sesión.

### Pantallas previstas

- **Lista:** tarjetas con título, prioridad y estado; en el futuro incluirá la
  acción para crear una tarea.
- **Detalle:** ID, descripción, prioridad, estado y usuario; posteriormente
  ofrecerá acciones para editar o eliminar.
- **Formulario:** pantalla futura con campos para título, descripción y
  prioridad, usada para crear y editar tareas.

### Requisitos no funcionales

- La navegación y los estados de tarea deben expresarse con textos
  comprensibles.
- Un ID inexistente debe mostrar un mensaje en vez de cerrar la aplicación.

### Contrato de API previsto

Estos endpoints son requisitos para una API propia futura. TaskFlow ya consulta
datos desde la API de práctica descrita en la sección *API de tareas*.

| Método | Endpoint | Operación |
| --- | --- | --- |
| GET | `/tasks` | Listar tareas |
| GET | `/tasks/:id` | Consultar el detalle de una tarea |
| POST | `/tasks` | Crear una tarea |
| PATCH | `/tasks/:id` | Actualizar parcialmente una tarea |
| DELETE | `/tasks/:id` | Eliminar una tarea |

## Arquitectura de la sesión 6

La aplicación organiza las tareas por funcionalidad en `lib/features/tasks/`:
`domain` contiene el modelo `Task`, `data` define el contrato y el repositorio
local, y `presentation` contiene el ViewModel y las pantallas de lista y detalle.
`lib/app/` configura las rutas y `lib/core/` contiene el tema compartido.

La lista y el detalle comparten un `TasksViewModel` entregado por Provider.
Al cambiar el estado desde el detalle, el ViewModel guarda la tarea en el
repositorio y notifica a ambas vistas. El repositorio es local y solo mantiene
los cambios en memoria; al reiniciar la aplicación se cargan los valores
iniciales.

La lista integra `TaskSearchControls` para buscar por título, mostrar solo las
tareas pendientes y limpiar ambos filtros. El filtrado se realiza en
`TasksViewModel` sobre las tareas ya cargadas.

## API de tareas

TaskFlow consulta las tareas por HTTP con Dio desde `TaskApiService`.

- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoint:** `GET /todos?userId=3`
- **Campos que llegan:** `userId`, `id`, `title`, `completed`
- **Valores que completa TaskFlow:** `description` toma "Sin descripción (API)"
  y `priority` toma "Sin prioridad (API)", porque esta API de práctica no entrega
  esos campos.
- **Filtro elegido:** `userId = 3`, definido en la constante `userId` de
  `TaskApiService`.
- **Estado local:** marcar una tarea como completada solo modifica la copia en
  memoria de `RemoteTaskRepository`; al reiniciar la aplicación se vuelve a leer
  el valor del servidor.

## Preferencia local de nombre

La pantalla **Configuración** guarda el nombre mostrado en el dispositivo con
`SharedPreferencesAsync` bajo la clave `user_name`. Si todavía no hay un nombre
guardado, muestra **Estudiante**. Esta es una preferencia local no sensible y
no representa una sesión autenticada ni almacena credenciales o tokens.

## Estados de carga, vacío y error

La pantalla principal (`TaskListScreen`) distingue cuatro estados gestionados por `TasksViewModel`:

- **Carga:** Mientras `isLoading` es verdadero, muestra un `CircularProgressIndicator` y bloquea peticiones simultáneas.
- **Éxito:** Con conexión activa y datos disponibles para `userId = 3`, muestra la lista de tareas con soporte para deslizar hacia abajo (`RefreshIndicator`) y botón de actualización en la barra superior.
- **Búsqueda y filtros:** `TaskSearchControls` permite buscar por título y mostrar solo tareas pendientes; **Limpiar filtros** restablece ambos controles. Si no hay coincidencias, la lista lo indica sin reemplazar el estado vacío del servidor.
- **Vacío:** Se comprobó cambiando temporalmente `userId = 9999` en `TaskApiService`. El servidor devuelve una lista vacía (`[]`) y la vista muestra *"Todavía no hay tareas para mostrar."* junto al botón **Actualizar**.
- **Error y reintento:** `RemoteTaskRepository` traduce los fallos mediante `TaskFailure` para mostrar mensajes claros con el botón **Reintentar**: *"Revisa tu conexión a internet."* al apagar la red, *"El servidor tardó demasiado."* por tiempo de espera agotado y *"La API respondió con HTTP 404."* ante rutas inexistentes. Además, `isSaving` deshabilita acciones mientras hay una escritura en curso.

## Operaciones CRUD

TaskFlow usa HTTP con Dio para crear, editar, completar y eliminar tareas:

- `POST /todos` crea una tarea con `title`, `completed` y `userId`.
- `PATCH /todos/:id` actualiza el título y el estado completado.
- `DELETE /todos/:id` elimina la tarea seleccionada.

La aplicación confirma cada escritura solo después de recibir respuesta de la
API. JSONPlaceholder simula las operaciones POST, PATCH y DELETE, pero no
conserva los cambios para consultas posteriores: al reiniciar o recargar, la
lista vuelve a los datos originales del servidor.

## Pruebas automatizadas

El proyecto incluye pruebas unitarias y de widgets en `test/` (`task_model_test.dart`,
`tasks_view_model_test.dart`, `task_widgets_test.dart` y `settings_screen_test.dart`)
que utilizan repositorios *fake* en memoria (`FakeTaskRepository` y `FakeUserPreferences`)
para verificar la conversión de JSON, el manejo de errores, la validación del formulario
y la persistencia local sin depender de internet.