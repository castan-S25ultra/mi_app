# Sistema de Reportes Escolares

<p align="center"><img src="logo.png" width="120" alt="Logo SRE"></p>

App móvil (iOS) para que los alumnos reporten problemas de su escuela —computadoras sin funcionar, internet, mobiliario, limpieza— y para que la administración los atienda, los asigne al personal y dé seguimiento hasta resolverlos.

## ¿Por qué esta idea?

En las escuelas los problemas se avisan de palabra o por mensajes sueltos, y nadie sabe si ya se atendieron. Esta app da un solo lugar donde:

- el alumno reporta con foto, ubicación y prioridad, y ve en qué va su reporte;
- la administración ve todo ordenado por urgencia y categoría, asigna responsables y resuelve;
- todos reciben avisos dentro de la app cuando algo cambia.

## Capturas

| | | | |
|---|---|---|---|
| ![](imagen1.png) | ![](imagen2.png) | ![](imagen3.png) | ![](imagen4.png) |
| ![](imagen5.png) | ![](imagen6.png) | ![](imagen7.png) | ![](imagen8.png) |

## Roles

| Rol | Qué puede hacer |
|---|---|
| **Alumno** | Crear reportes con foto, ver su estado y línea de tiempo, estadísticas, notificaciones y perfil. |
| **Personal** | Ver los reportes que le asignaron y cambiar su estado. |
| **Administrador** | Ver todos los reportes, filtrar, asignar (uno o varios), cambiar estado y prioridad, notas internas, mensajes al alumno, gestionar personal y categorías. |

## Descarga e instalación (iOS)

La plataforma es **solo iOS**. El `.ipa` no está firmado, por lo que se instala con una herramienta de sideloading y un Apple ID gratuito.

**Descarga directa del último release:**

```
https://github.com/castan-S25ultra/mi_app/releases/latest/download/sistemasdereportesescolares.ipa
```

**Prerrequisitos**

- iPhone con iOS 15 o superior y un cable USB.
- Una computadora (Windows, macOS o Linux).
- Un Apple ID (basta el gratuito).
- [iloader](https://github.com/nab138/iloader) o [Sideloadly](https://sideloadly.io/), e iTunes/Apple Devices en Windows.

**Pasos**

1. Descarga `sistemasdereportesescolares.ipa` del enlace anterior.
2. Conecta el iPhone y abre iloader (o Sideloadly).
3. Inicia sesión con tu Apple ID e instala el `.ipa`.
4. En el iPhone: **Ajustes → General → VPN y administración de dispositivos**, confía en tu Apple ID.
5. Abre la app. Con Apple ID gratuito la instalación dura 7 días y hay que volver a instalarla.

## Cómo funciona

1. El usuario se registra o inicia sesión (Firebase Authentication). Todo registro nuevo es **Alumno**.
2. Según el rol guardado en Firestore, la app abre el flujo de Alumno o el de Administrador/Personal.
3. Los reportes viven en Firestore; la foto se comprime y se guarda dentro del propio documento.
4. Al asignar, cambiar estado o responder, se crea una notificación dentro de la app para el alumno.
5. Las reglas de seguridad de Firestore limitan quién puede leer o cambiar cada dato.

Estados de un reporte: **Pendiente → En proceso → Resuelto**. Prioridades: Baja, Media, Alta, Urgente.

### Crear el primer administrador

Las cuentas nuevas son Alumno. Para el primer administrador: regístrate en la app y, en Firebase Console → Firestore → `usuarios` → tu documento, cambia el campo `rol` a `Administrador`. Desde ahí, en **Perfil → Gestionar personal**, el administrador cambia el rol de los demás usuarios.

## Stack tecnológico

- **Flutter / Dart** (SDK ^3.13)
- **Firebase Authentication** y **Cloud Firestore**
- `image_picker` para fotos
- **GitHub Actions** (runner macOS) para compilar y publicar el `.ipa`

## Estructura

```
lib/
├── main.dart     # inicio, login, registro y selección de flujo por rol
├── alumno.dart   # pantallas y componentes del alumno
└── admin.dart    # pantallas del administrador / personal (part of alumno.dart)
firestore.rules.txt   # reglas de seguridad de Firestore
.github/workflows/    # compilación y release automático
```

## Desarrollo

**Requisitos:** Flutter SDK, un editor (VS Code) y, para probar en iOS, macOS con Xcode.

```bash
git clone https://github.com/castan-S25ultra/mi_app.git
cd mi_app
flutter pub get
flutter run
```

**Firebase:** el proyecto usa `sistema-app-3c936`. Para usar uno propio, crea una app iOS en Firebase con el bundle ID `com.example.sistemaReportesEscolares`, coloca su `GoogleService-Info.plist` en `ios/Runner/` y publica `firestore.rules.txt` en Firestore → Reglas.

**Permisos iOS** (`ios/Runner/Info.plist`): `NSPhotoLibraryUsageDescription` y `NSCameraUsageDescription`.

## Compilar

**Automático (recomendado):** cada push a `main` ejecuta el workflow de GitHub Actions, compila la app en macOS, genera `sistemasdereportesescolares.ipa` y lo publica en el Release más reciente.

**Manual:**

```bash
flutter build ios --release --no-codesign
mkdir Payload
cp -r build/ios/iphoneos/Runner.app Payload/
zip -r sistemasdereportesescolares.ipa Payload
```

## Autor

Jesús Castán · UPRR Mobile Programming