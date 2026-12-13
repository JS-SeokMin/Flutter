# TaskFlow

TaskFlow ayuda a estudiantes a organizar tareas y entregas académicas
semanales, consultar su avance y mantener una lista de pendientes. La app
permite consultar, buscar, filtrar, crear, editar, completar y eliminar tareas.

## Requisitos

- Flutter SDK con Dart `3.13.7` o posterior compatible con `pubspec.yaml`.
- Android SDK y un emulador o teléfono Android para ejecutar la versión móvil.
- Conexión a Internet para consultar JSONPlaceholder.

## Instalación y ejecución

Desde la raíz del repositorio:

```shell
flutter pub get
flutter run
```

Para comprobar el proyecto:

```shell
dart format lib test
flutter analyze
flutter test
```

## Arquitectura

La aplicación separa presentación, lógica de estado, acceso a datos y modelo:

```text
View → ViewModel → Repository → TaskApiService → JSONPlaceholder
```

- `lib/main.dart`: construye el repositorio remoto y proporciona `TasksViewModel`.
- `lib/app/taskflow_app.dart`: configura el tema y las rutas con `GoRouter`.
- `lib/features/tasks/domain/task.dart`: modelo `Task` y conversión JSON.
- `lib/features/tasks/data/`: contrato `TaskRepository`, repositorio remoto y
  `TaskApiService` (Dio). `LocalTaskRepository` contiene datos locales de apoyo,
  pero la app arranca con `RemoteTaskRepository`.
- `lib/features/tasks/presentation/`: `TasksViewModel`, lista, detalle,
  formulario y controles de búsqueda/filtro.
- `lib/core/`: tema, preferencias de usuario, pantalla de configuración y
  errores de dominio (`TaskFailure`).
- `test/`: pruebas del modelo, ViewModel, widgets y preferencias.

Las rutas principales son `/` (lista), `/new` (crear tarea),
`/task/:id` (detalle) y `/settings` (configuración). El ViewModel comparte los
datos entre lista y detalle. La búsqueda por título y el filtro de pendientes
se aplican a las tareas cargadas. La lista muestra estados de carga, error,
vacío y resultados; permite reintentar o actualizar.

## Funcionalidades

- La lista muestra título y prioridad; al tocar una tarjeta se abre su detalle
  con ID, descripción, prioridad, estado y usuario.
- El formulario valida título, descripción y prioridad antes de crear.
- Desde el detalle se puede completar o reactivar una tarea, editar su título y
  eliminarla tras confirmar.
- Configuración guarda el nombre localmente con `SharedPreferencesAsync` bajo
  `user_name`. Si no se ha guardado un nombre, muestra “Estudiante”. No es una
  sesión autenticada ni almacena credenciales.
- La app muestra mensajes de éxito o error para las operaciones de escritura.

## API y limitaciones

`TaskApiService` usa Dio con la URL base
[`https://jsonplaceholder.typicode.com`](https://jsonplaceholder.typicode.com)
y consulta las tareas del usuario `3`.

| Método | Endpoint | Uso |
| --- | --- | --- |
| GET | `/todos?userId=3` | Cargar tareas |
| POST | `/todos` | Crear con `title`, `completed` y `userId` |
| PATCH | `/todos/:id` | Actualizar `title` y `completed` |
| DELETE | `/todos/:id` | Solicitar la eliminación |

La respuesta de lectura incluye `userId`, `id`, `title` y `completed`.
TaskFlow mapea `completed` a `isCompleted`; como la API no entrega
`description` ni `priority`, la app completa esos campos con “Sin descripción
(API)” y “Sin prioridad (API)”. En las tareas creadas, la descripción y la
prioridad se conservan en la copia de memoria de la app, pero no se envían a la
API.

JSONPlaceholder es un servicio de demostración: acepta las solicitudes de
escritura y devuelve respuestas, pero no guarda los cambios permanentemente.
Las modificaciones se reflejan en la sesión actual; al volver a cargar los
datos o reiniciar la app, se consulta el estado original del servidor. El ID de
usuario consultado (`3`) está definido en `TaskApiService`. No se requiere una
clave API.

## Pruebas y calidad

`flutter analyze` revisa estáticamente el código y `flutter test` ejecuta las
pruebas automatizadas. Las pruebas usan repositorios y preferencias *fake* para
comprobar la conversión de datos, filtros, estados de carga/error, validación
del formulario y configuración sin depender de la red.

## Capturas

Las capturas de la aplicación están en [`docs/capturas/`](docs/capturas/) y se
describen en [`docs/entrega-final.md`](docs/entrega-final.md):

- [Lista de tareas](docs/capturas/01-lista.png)
- [Detalle de una tarea](docs/capturas/02-detalle.png)
- [Formulario y validación](docs/capturas/03-formulario.png)
- [Error recuperable y Reintentar](docs/capturas/04-error.png)

## Contrato previsto para una API propia

El siguiente contrato pertenece al diseño futuro y no es el que usa actualmente
la aplicación:

| Método | Endpoint | Operación |
| --- | --- | --- |
| GET | `/tasks` | Listar tareas |
| GET | `/tasks/:id` | Consultar el detalle |
| POST | `/tasks` | Crear una tarea |
| PATCH | `/tasks/:id` | Actualizar parcialmente |
| DELETE | `/tasks/:id` | Eliminar una tarea |

El modelo `Task` representa `id`, `title`, `description`, `priority`,
`isCompleted` y `userId`. Las actividades CRUD actuales se realizan contra
`/todos` de JSONPlaceholder, no contra este contrato futuro.
