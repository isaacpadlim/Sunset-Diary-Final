# Sunset Diary — Diario de atardeceres

Aplicación móvil desarrollada en **Flutter y Dart** para la asignatura **Programación para Dispositivos Móviles**, Universidad Anáhuac Mayab.

## 1. Descripción del proyecto

Sunset Diary es un diario personal para registrar y conservar recuerdos de atardeceres. Cada recuerdo puede incluir una fotografía, título, lugar, descripción, fecha, ubicación geográfica, calificación y estado de favorito.

La aplicación combina almacenamiento local mediante **SQLite** con comunicación web a través de una **API REST desarrollada en Node.js y Express**, conectada a **PostgreSQL**.

## 2. Problema que resuelve

Las fotografías almacenadas en la galería del teléfono no siempre conservan la historia, la fecha o la ubicación que las hace especiales. Sunset Diary permite reunir esta información en un solo lugar para consultar y organizar los recuerdos de manera sencilla.

## 3. Funcionalidades

1. **Galería de recuerdos:** visualización de atardeceres registrados, organizados por fecha.
2. **Gestión local de recuerdos:** creación, consulta, edición y eliminación de registros almacenados en SQLite.
3. **Cámara y galería:** captura, selección y reemplazo de fotografías mediante `image_picker`.
4. **Dictado por voz:** conversión de voz a texto para redactar descripciones, con reconocimiento en español mediante `speech_to_text`.
5. **Geolocalización:** captura de coordenadas con GPS o ingreso manual de latitud y longitud mediante `geolocator`.
6. **Consulta de ubicaciones:** apertura de coordenadas en Google Maps mediante `url_launcher`.
7. **Fecha y hora:** selección y modificación de la fecha de cada recuerdo.
8. **Calificación y favoritos:** valoración de recuerdos de 1 a 5 estrellas e identificación de favoritos.
9. **Autenticación biométrica:** protección del acceso mediante `local_auth`, incluido Face ID en dispositivos compatibles.
10. **Exportación JSON:** generación y compartición de un archivo con los datos de los recuerdos locales.
11. **Comunicación web:** envío opcional de recuerdos a una API REST conectada a PostgreSQL.
12. **Gestión remota:** consulta, creación, edición y eliminación de registros almacenados en PostgreSQL mediante solicitudes HTTP.

Los registros locales y remotos se administran por separado; no existe sincronización automática entre ambas bases de datos.

## 4. Arquitectura del proyecto

El código está organizado en modelos, pantallas, servicios y widgets reutilizables.

```text
sunset_diary/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── sunset.dart
│   ├── screens/
│   │   ├── auth_screen.dart
│   │   ├── home_screen.dart
│   │   ├── add_sunset_screen.dart
│   │   ├── detail_screen.dart
│   │   ├── edit_sunset_screen.dart
│   │   ├── server_sunsets_screen.dart
│   │   └── edit_server_sunset_screen.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── biometric_service.dart
│   │   ├── database_service.dart
│   │   ├── export_service.dart
│   │   ├── image_service.dart
│   │   ├── location_service.dart
│   │   └── speech_service.dart
│   └── widgets/
│       └── location_date_fields.dart
└── backend/
    └── server.js
```

1. **Modelo:** `Sunset` representa la información de cada recuerdo.
2. **Presentación:** las pantallas administran la navegación, los formularios, la galería y la visualización de registros.
3. **Persistencia local:** `DatabaseService` gestiona SQLite y las fotografías almacenadas en el dispositivo.
4. **Comunicación web:** `ApiService` consume los endpoints HTTP de Express, que utiliza `pg` para acceder a PostgreSQL.
5. **Servicios del dispositivo:** `LocationService`, `BiometricService`, `ImageService` y `SpeechService` definen interfaces para el acceso a GPS, biometría, imágenes y reconocimiento de voz.
6. **Componentes reutilizables:** `LocationDateFields` agrupa los controles de ubicación y fecha; `ExportService` genera el archivo JSON.

Esta estructura separa responsabilidades y reduce el acoplamiento de las pantallas con las bibliotecas que acceden al hardware, principalmente mediante el principio de inversión de dependencias.

### 4.1. Flujo de información

```text
Usuario
  └── Aplicación Flutter
       ├── DatabaseService ── SQLite y fotografías locales
       ├── ApiService ── HTTP ── Node.js/Express ── PostgreSQL
       ├── ExportService ── Archivo JSON
       └── Servicios del dispositivo ── Cámara, GPS, voz y Face ID
```

## 5. Navegación e interfaz

La aplicación utiliza componentes de Material 3, formularios, listas desplazables y navegación entre pantallas mediante `Navigator`. Los recuerdos se presentan en una galería visual con animaciones `Hero` para la transición hacia el detalle.

Los formularios incluyen campos de texto, controles numéricos para coordenadas, selector de fecha y hora, calificación y selección de favorito.

## 6. Almacenamiento y comunicación web

### 6.1. Almacenamiento local

Los recuerdos se almacenan en la base de datos `sunset_diary.db` mediante SQLite. Las fotografías se conservan en el directorio privado de la aplicación y se relacionan con cada registro mediante su ruta. La información local puede exportarse a un archivo JSON.

### 6.2. Almacenamiento remoto

El servidor utiliza Node.js, Express y PostgreSQL para registrar y consultar recuerdos mediante una API REST.

| Método | Endpoint | Función |
|---|---|---|
| GET | `/api/health` | Consultar el estado del servidor |
| GET | `/api/db-check` | Verificar la conexión con PostgreSQL |
| GET | `/api/sunsets` | Consultar recuerdos remotos |
| POST | `/api/sunsets` | Registrar un recuerdo remoto |
| PUT | `/api/sunsets/:id` | Modificar un recuerdo remoto |
| DELETE | `/api/sunsets/:id` | Eliminar un recuerdo remoto |

El servidor se ejecuta en una red local. Para utilizar las funciones remotas, el dispositivo debe poder comunicarse con la computadora que aloja la API.

## 7. Tecnologías utilizadas

1. **Aplicación móvil:** Flutter, Dart y Material 3.
2. **Base de datos local:** `sqflite`, `path` y `path_provider`.
3. **Cámara y fotografías:** `image_picker`.
4. **Reconocimiento de voz:** `speech_to_text`.
5. **Ubicación y mapas:** `geolocator` y `url_launcher`.
6. **Autenticación:** `local_auth`.
7. **Exportación de datos:** JSON y `share_plus`.
8. **Fechas:** `intl`.
9. **Servidor web:** Node.js y Express.
10. **Base de datos remota:** PostgreSQL y `pg`.

## 8. Ejecución del proyecto

### 8.1. Aplicación Flutter

1. Instalar Flutter y configurar un dispositivo compatible.
2. Clonar el repositorio e instalar las dependencias:

```bash
git clone https://github.com/isaacpadlim/Sunset-Diary-Final.git
cd Sunset-Diary-Final
flutter pub get
```

3. Verificar la instalación y ejecutar la aplicación:

```bash
flutter analyze
flutter devices
flutter run
```

Si existen varios dispositivos disponibles:

```bash
flutter run -d <ID_DEL_DISPOSITIVO>
```

Para ejecutar en un iPhone físico se requiere macOS, Xcode configurado y firma de desarrollo.

### 8.2. Servidor web

1. Instalar Node.js y PostgreSQL.
2. Crear la base de datos y configurar las credenciales de conexión requeridas por `backend/server.js` en un archivo local `backend/.env`.
3. Iniciar el servidor:

```bash
cd backend
npm install
npm start
```

4. En otra terminal, ejecutar Flutter con la dirección IP local de la computadora:

```bash
flutter run -d <ID_DEL_DISPOSITIVO> --dart-define=API_BASE_URL=http://<IP_DEL_SERVIDOR>:3000
```

La aplicación y el servidor deben encontrarse en una red con conectividad entre ambos. Las credenciales del archivo `.env` no deben publicarse en el repositorio.

## 9. Manejo de errores y pruebas

La aplicación utiliza operaciones asíncronas y manejo de excepciones para la lectura de registros, el acceso a hardware y la comunicación HTTP. Se muestran mensajes ante errores de permisos, fallos de carga y problemas de conexión.

Se realizaron pruebas funcionales en un iPhone físico para validar cámara, galería, reemplazo de imágenes, dictado, GPS, coordenadas manuales, fechas, Face ID, almacenamiento local y navegación. También se probaron las operaciones GET, POST, PUT y DELETE de la API conectada a PostgreSQL.

La revisión estática del código se realiza con:

```bash
flutter analyze
```

## 10. Autor

**Isaac Padilla**  
Ingeniería en Tecnologías de la Información y Negocios Digitales  
Universidad Anáhuac Mayab
