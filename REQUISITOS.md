# Sunset Diary — Requisitos y reglas de negocio

**Proyecto:** Sunset Diary — Diario de atardeceres  
**Asignatura:** Programación para Dispositivos Móviles  
**Autor:** Isaac Padilla  
**Universidad:** Universidad Anáhuac Mayab

## 1. Descripción general

Sunset Diary es una aplicación móvil que permite documentar recuerdos de atardeceres mediante fotografías, descripciones, fechas, calificaciones y ubicaciones geográficas. La solución incorpora almacenamiento local en SQLite y comunicación con una API REST para registrar y consultar información en PostgreSQL.

## 2. Objetivos

### 2.1. Objetivo general

Desarrollar una aplicación móvil en Flutter que permita registrar, organizar y consultar recuerdos de atardeceres mediante funciones del dispositivo, almacenamiento persistente y servicios web.

### 2.2. Objetivos específicos

1. Implementar una interfaz intuitiva para crear, consultar, editar y eliminar recuerdos.
2. Integrar cámara, galería, GPS, reconocimiento de voz y autenticación biométrica.
3. Almacenar los recuerdos localmente mediante SQLite y permitir su exportación en formato JSON.
4. Implementar una API REST para registrar y administrar información en PostgreSQL.
5. Organizar el código mediante modelos, servicios, widgets y pantallas, reduciendo dependencias directas del hardware.

## 3. Alcance

La aplicación permite gestionar recuerdos locales con fotografías, título, lugar, descripción, fecha y hora, coordenadas, calificación y favorito. Incluye captura o selección de fotografías, dictado de texto, consulta de ubicaciones en mapas y autenticación biométrica.

También permite enviar registros de manera opcional a un servidor local, consultar los recuerdos remotos y realizar operaciones de creación, edición y eliminación mediante servicios web.

No contempla sincronización automática entre SQLite y PostgreSQL, gestión de cuentas en la nube ni respaldo o restauración automática de los datos.

## 4. Requisitos funcionales

| ID | Requisito | Descripción |
|---|---|---|
| RF-01 | Consultar recuerdos locales | Mostrar los recuerdos registrados en una galería desplazable. |
| RF-02 | Crear recuerdos | Registrar título, lugar, descripción, fecha y fotografía. |
| RF-03 | Editar recuerdos | Modificar los datos de un registro local existente. |
| RF-04 | Eliminar recuerdos | Permitir eliminar registros locales. |
| RF-05 | Capturar fotografías | Tomar imágenes con la cámara del dispositivo. |
| RF-06 | Seleccionar fotografías | Elegir fotografías desde la galería. |
| RF-07 | Reemplazar fotografías | Actualizar la fotografía de un recuerdo existente. |
| RF-08 | Dictar descripciones | Convertir voz a texto y permitir detener el reconocimiento. |
| RF-09 | Obtener coordenadas | Consultar la ubicación mediante GPS. |
| RF-10 | Introducir coordenadas | Permitir capturar latitud y longitud manualmente. |
| RF-11 | Consultar mapas | Abrir la ubicación registrada en Google Maps. |
| RF-12 | Seleccionar fecha y hora | Permitir asignar y modificar la fecha y hora del recuerdo. |
| RF-13 | Calificar recuerdos | Asignar una puntuación de 1 a 5 estrellas. |
| RF-14 | Marcar favoritos | Identificar un recuerdo como favorito. |
| RF-15 | Autenticar al usuario | Solicitar autenticación local con los mecanismos disponibles en el dispositivo. |
| RF-16 | Exportar registros | Generar un archivo JSON de recuerdos locales para compartir. |
| RF-17 | Enviar registros al servidor | Permitir el envío opcional de un recuerdo mediante HTTP POST. |
| RF-18 | Consultar registros remotos | Recuperar y mostrar los recuerdos almacenados en PostgreSQL mediante HTTP GET. |
| RF-19 | Editar registros remotos | Actualizar información remota mediante HTTP PUT. |
| RF-20 | Eliminar registros remotos | Eliminar información remota mediante HTTP DELETE. |
| RF-21 | Navegar entre pantallas | Permitir el acceso a galería, creación, detalle, edición y registros del servidor. |
| RF-22 | Manejar errores | Informar sobre permisos denegados, fallos de almacenamiento o problemas de conexión. |

## 5. Reglas de negocio

| ID | Regla de negocio |
|---|---|
| RN-01 | Cada recuerdo local debe contar con un identificador único administrado por SQLite. |
| RN-02 | Para guardar un recuerdo deben completarse los campos obligatorios del formulario y seleccionarse una fotografía. |
| RN-03 | La calificación, cuando se registra, debe estar comprendida entre 1 y 5 estrellas. |
| RN-04 | Un recuerdo puede marcarse o desmarcarse como favorito. |
| RN-05 | La ubicación puede obtenerse mediante GPS o registrarse manualmente. |
| RN-06 | Las fotografías se almacenan en el dispositivo y se asocian a los recuerdos locales mediante su ruta. |
| RN-07 | El registro local en SQLite y el registro remoto en PostgreSQL son operaciones independientes. |
| RN-08 | El envío al servidor es opcional y requiere conexión con la API REST. |
| RN-09 | Las modificaciones locales no actualizan automáticamente los registros remotos, ni viceversa. |
| RN-10 | La consulta y administración de registros remotos requieren disponibilidad del servidor y PostgreSQL. |
| RN-11 | El archivo JSON exportado contiene la información local disponible al momento de la exportación. |
| RN-12 | El acceso a cámara, fotografías, micrófono, GPS y biometría depende de los permisos y capacidades del dispositivo. |

## 6. Requisitos no funcionales

| ID | Requisito | Descripción |
|---|---|---|
| RNF-01 | Usabilidad | La interfaz debe permitir una navegación clara entre las funciones principales. |
| RNF-02 | Persistencia | Los recuerdos locales deben conservarse al cerrar y volver a abrir la aplicación. |
| RNF-03 | Rendimiento | Las consultas de datos y las solicitudes HTTP deben ejecutarse de forma asíncrona. |
| RNF-04 | Mantenibilidad | El código debe organizarse en modelos, servicios, pantallas y widgets reutilizables. |
| RNF-05 | Desacoplamiento | El acceso a funciones de hardware debe realizarse mediante interfaces de servicio. |
| RNF-06 | Manejo de excepciones | Las operaciones con hardware, almacenamiento y red deben contemplar errores frecuentes. |
| RNF-07 | Seguridad local | El acceso a la aplicación debe utilizar los mecanismos de autenticación disponibles en el dispositivo. |
| RNF-08 | Configuración | Las credenciales de PostgreSQL deben mantenerse fuera del código publicado. |

## 7. Datos y almacenamiento

### 7.1. Recuerdos locales

La entidad `Sunset` contiene los datos del recuerdo: identificador, título, lugar, descripción, fecha, ruta de fotografía, latitud, longitud, favorito y calificación. Los registros se almacenan en SQLite y las fotografías en el directorio de la aplicación.

### 7.2. Recuerdos remotos

Los registros enviados al servidor se almacenan en PostgreSQL. La aplicación se comunica con ellos mediante una API REST desarrollada en Node.js y Express.

### 7.3. Archivo JSON

La exportación genera un archivo JSON con los datos de los recuerdos locales. Este archivo puede compartirse mediante las opciones del sistema operativo.

## 8. Componentes de la solución

1. **Aplicación móvil:** interfaz desarrollada en Flutter y Dart.
2. **Base de datos local:** SQLite para persistencia de recuerdos.
3. **Servicios del dispositivo:** cámara y galería, GPS, reconocimiento de voz y autenticación biométrica.
4. **API REST:** servidor Node.js y Express para la comunicación HTTP.
5. **Base de datos remota:** PostgreSQL para almacenamiento y consulta de registros del servidor.
6. **Exportación:** generación de archivos JSON para compartir los recuerdos locales.
