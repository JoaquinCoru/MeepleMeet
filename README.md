# MeepleMeet

## 1. Descripción general

MeepleMeet es una aplicación social para descubrir juegos de mesa, gestionar una ludoteca personal y organizar quedadas para jugar. Este repositorio contiene el cliente nativo para iOS del proyecto final del Swift Mastery Program.

La aplicación ofrece una experiencia para invitados y otra para usuarios con sesión iniciada. Desde sus cinco pestañas se puede explorar el catálogo, consultar juegos y quedadas, acceder a la ludoteca y gestionar el perfil. Los datos se obtienen del servidor MeepleMeetAPI.

## 2. Requisitos

- macOS con Xcode compatible con Swift 6.3 y el SDK de iOS 26.
- Simulador o dispositivo con iOS 26 o posterior.
- MeepleMeetAPI en ejecución para utilizar los datos de la aplicación.

## 3. Instrucciones de instalación

1. Abre `MeepleMeet.xcodeproj` con Xcode.
2. Comprueba que el paquete local `Mastery26` está disponible en la raíz del proyecto.
3. Sigue las instrucciones del README de MeepleMeetAPI para iniciar el servidor y, si lo deseas, cargar los datos de ejemplo.
4. Selecciona el esquema **MeepleMeet**, elige un simulador y ejecuta la aplicación.

En desarrollo, el cliente utiliza `http://localhost:8080/api/v1`. En un dispositivo físico, la dirección del servidor debe ser accesible desde el dispositivo y configurarse en `MeepleMeet/Interface/URL.swift`.

Para probar la sesión, puedes registrar un usuario desde la aplicación o utilizar uno de los usuarios de `MeepleMeetAPI/jsons/users.json` si has importado los datos . El JSON contiene sus credenciales.

## 4. Tecnologías

- **Swift 6 y SwiftUI** permiten implementar la interfaz declarativa y la navegación.
- **Observation** gestiona el estado de las vistas y sus modelos de presentación mediante `@Observable`.
- **Swift Concurrency** coordina las operaciones asíncronas con `async` y `await`.
- **Mastery26** es el paquete Swift local que aporta componentes de red y utilidades compartidas.
- **Swift Package Manager** integra el paquete local.
- **SwiftData** mantiene una copia local de la ludoteca. El modelo `LibraryGame` identifica cada juego por usuario y juego, y la aplicación sincroniza la copia con la API.
- **ModelActor** permite gestionar las operaciones de persistencia desde `LibraryActor`. Las vistas consultan los datos locales mediante `@Query`.
- **JWT y gestión de sesión** permiten identificar al usuario ante la API y restaurar su sesión al abrir la aplicación. La interfaz distingue entre invitados y usuarios con sesión iniciada.
- **MVVM** separa las vistas SwiftUI de la lógica de presentación de los modelos de vista y del acceso a datos mediante repositorios.
- **Estados de carga y error** permiten representar el resultado de las operaciones asíncronas en la interfaz.
- **SwiftUI Previews** y los datos de muestra facilitan la revisión visual de las pantallas.

## 5. Estructura

```text
MeepleMeet/
├── MeepleMeet.xcodeproj/  # Proyecto y esquema de Xcode
├── Mastery26/             # Paquete Swift local
└── MeepleMeet/
    ├── App/               # Entrada y navegación principal
    ├── DataModels/        # Modelos de datos de la aplicación
    ├── Interface/         # Direcciones de la API
    ├── Models/            # Modelos de juegos, quedadas y sesión
    ├── PreviewData/       # Datos para las previews
    ├── Repository/        # Acceso a datos y operaciones de sesión
    ├── Security/          # Representación de la sesión
    ├── ViewModels/        # Estado y lógica de presentación
    ├── Views/             # Pantallas y componentes SwiftUI
    └── Assets.xcassets/   # Recursos gráficos
```
