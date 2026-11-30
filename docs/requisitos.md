# Sunset Diary 2.0 — Requisitos y reglas de negocio

**Asignatura:** Programación de Dispositivos Móviles  
**Proyecto:** Examen ordinario — Aplicación móvil con comunicación web  
**Tecnologías propuestas:** Flutter, Dart, Node.js, Express, PostgreSQL y SQLite.

## 1. Descripción del proyecto

Sunset Diary es una aplicación móvil diseñada para registrar y conservar atardeceres como recuerdos personales. Cada entrada incluye una fotografía, título, lugar, fecha, descripción y coordenadas geográficas.

Para el proyecto final se ampliará la aplicación existente mediante comunicación con servicios web REST, permitiendo registrar y consultar información desde una base de datos PostgreSQL, además del almacenamiento local que ya utiliza SQLite.

## 2. Problema que resuelve

Las fotografías de atardeceres suelen quedar mezcladas con otras imágenes del teléfono, perdiéndose el contexto de dónde fueron tomadas y qué hacía especial cada momento.

Sunset Diary permite organizar fotografías y experiencias en un diario digital, asociando información descriptiva y geográfica a cada recuerdo.

## 3. Objetivo general

Desarrollar una aplicación móvil en Flutter que integre recursos del dispositivo, almacenamiento local y comunicación con servicios web para registrar y consultar recuerdos de atardeceres.

## 4. Alcance

El proyecto incluirá:

- Autenticación local con Face ID.
- Registro y consulta de atardeceres.
- Captura de fotografías con cámara o galería.
- Dictado de descripciones mediante micrófono.
- Captura de coordenadas GPS y apertura de Google Maps.
- Almacenamiento local mediante SQLite.
- Edición y eliminación de recuerdos.
- Campo de favorito y calificación numérica.
- Exportación de registros a un archivo JSON local.
- API REST desarrollada con Node.js y Express.
- Registro y consulta de información en PostgreSQL mediante HTTP.
- Manejo de errores de conexión y validación de formularios.

La primera integración web sincronizará los datos del recuerdo. Las fotografías permanecerán almacenadas localmente en el dispositivo; su subida a un servidor podrá implementarse como una ampliación posterior.

## 5. Requisitos funcionales

| ID | Requisito |
|---|---|
| RF01 | Permitir autenticación local antes de acceder al diario. |
| RF02 | Mostrar una galería de atardeceres con desplazamiento vertical. |
| RF03 | Registrar un atardecer con fotografía, título, lugar, fecha y descripción. |
| RF04 | Capturar fotografías desde la cámara o seleccionarlas de la galería. |
| RF05 | Permitir dictar descripciones mediante reconocimiento de voz. |
| RF06 | Capturar las coordenadas GPS actuales del dispositivo. |
| RF07 | Consultar las coordenadas almacenadas mediante Google Maps. |
| RF08 | Guardar y recuperar registros localmente con SQLite. |
| RF09 | Consultar el detalle de cada recuerdo mediante navegación entre pantallas. |
| RF10 | Editar y eliminar recuerdos existentes. |
| RF11 | Permitir marcar un recuerdo como favorito y asignarle una calificación de 1 a 5. |
| RF12 | Exportar los registros a un archivo JSON en el dispositivo. |
| RF13 | Registrar datos de un atardecer en PostgreSQL mediante una petición HTTP POST. |
| RF14 | Consultar los registros del servidor mediante una petición HTTP GET. |
| RF15 | Mostrar mensajes cuando una petición web falle o no exista conexión. |

## 6. Reglas de negocio

| ID | Regla |
|---|---|
| RN01 | Cada recuerdo debe tener un título y un lugar. |
| RN02 | Cada recuerdo debe incluir una fotografía. |
| RN03 | El usuario debe autorizar los permisos necesarios para utilizar cámara, micrófono y GPS. |
| RN04 | La calificación, cuando se capture, será un número entero entre 1 y 5. |
| RN05 | Un recuerdo puede marcarse o desmarcarse como favorito. |
| RN06 | La eliminación de un recuerdo requiere confirmación del usuario. |
| RN07 | Las fotografías se almacenan en una carpeta privada de la aplicación. |
| RN08 | Los registros locales deben permanecer disponibles al cerrar y volver a abrir la aplicación. |
| RN09 | Las peticiones web deben validar la información antes de guardarla en PostgreSQL. |
| RN10 | Si el servicio web no está disponible, la aplicación debe informar el error sin perder automáticamente los registros locales. |
| RN11 | Una ubicación GPS obtenida al registrar una fotografía antigua corresponde a la posición actual del dispositivo, no necesariamente al lugar original de la imagen. |

## 7. Arquitectura propuesta

La aplicación estará organizada en:

**Presentación:** pantallas Flutter encargadas de mostrar información, formularios y navegación.

**Modelo:** clase `Sunset`, que representa la información del recuerdo.

**Servicios locales:** SQLite, acceso a cámara, micrófono, GPS y almacenamiento de imágenes.

**Servicio de comunicación web:** cliente HTTP encargado de enviar y recibir información en formato JSON.

**Backend:** Node.js y Express, responsables de atender solicitudes REST y validar los registros.

**Base de datos del servidor:** PostgreSQL, encargada de almacenar y consultar los datos enviados mediante la API.

## 8. Requisitos no funcionales

- Interfaz visual sencilla y consistente.
- Navegación fluida entre pantallas.
- Manejo de operaciones asíncronas sin bloquear la interfaz.
- Validación de datos y manejo de excepciones.
- Organización del código por responsabilidades.
- No almacenar credenciales privadas dentro del código publicado.
- Mantener una copia funcional del proyecto anterior.
- Realizar pruebas en un iPhone físico.

## 9. Entregables

- Documento PDF con portada, motivación, objetivos, alcance, requerimientos, reglas de negocio y arquitectura.
- Código fuente Flutter y Dart.
- Backend Node.js y Express.
- Script SQL de PostgreSQL.
- Evidencia del almacenamiento local y de la comunicación web.
- Video demostrativo de la aplicación y explicación de las partes principales del código.