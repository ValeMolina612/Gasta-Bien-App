# 💙 Gasta Bien

**Control del dinero semanal para estudiantes.**

Gasta Bien es una app móvil hecha con Flutter que te ayuda a saber, sin hacer cuentas a mano, cuánto dinero te queda en la semana y en qué se te está yendo. La pensamos para estudiantes foráneos, que reciben su dinero por semana y a mitad de semana ya no saben a dónde se fue.

> Proyecto de la materia **Desarrollo de aplicaciones móviles** · Universidad Tecnológica del Norte de Guanajuato (UTNG) · Dolores Hidalgo, Gto.

---

## ¿Para qué sirve?

La idea es simple: tú dices cuánto tienes para la semana, anotas lo que piensas hacer (comer fuera, pasajes, salidas, materiales) y cuando lo gastas de verdad lo registras. La app hace las cuentas y te avisa si el dinero no te va a alcanzar.

Lo que puedes hacer:

- **Ver tu saldo disponible** y cuánto puedes gastar por día para llegar al domingo.
- **Planear actividades** con su costo estimado, y cuando las marcas como realizadas la app te pregunta si de verdad se gastó y cuánto. Ese dinero se descuenta solo de tu disponible.
- **Registrar gastos** con concepto, monto y categoría, y ver en el Resumen en qué se gastó.
- **Detectar los gastos hormiga**, esos cafés y antojos chiquitos que sumados pesan, con una pantalla solo para ellos.
- **Ahorrar para una meta**, con aportaciones, retiros y progreso.
- **Cerrar la semana** y guardar el historial, para comparar cómo te fue una semana contra otra.
- **Guardar tus datos en la nube** (Supabase) para no perderlos al cerrar la app.
- **Recibir un recordatorio diario** para que no se te olvide registrar tus gastos.

---

## 📸 Así se ve

> Capturas tomadas por el equipo mientras usábamos la app.

| Bienvenida | Crear cuenta | Resumen |
|:--:|:--:|:--:|
| ![Bienvenida](docs/capturas/01-bienvenida.png) | ![Registro](docs/capturas/02-registro.png) | ![Resumen](docs/capturas/03-resumen.png) |

| Actividades | ¿Sí se gastó? | Gastos |
|:--:|:--:|:--:|
| ![Actividades](docs/capturas/04-actividades.png) | ![Confirmar gasto](docs/capturas/05-confirmar-gasto.png) | ![Gastos](docs/capturas/06-gastos.png) |

| Gastos hormiga | Ahorro | Historial de semanas |
|:--:|:--:|:--:|
| ![Hormiga](docs/capturas/07-hormiga.png) | ![Ahorro](docs/capturas/08-ahorro.png) | ![Historial](docs/capturas/09-historial.png) |

| Perfil y recordatorio | Datos en Supabase |
|:--:|:--:|
| ![Perfil](docs/capturas/10-perfil.png) | ![Supabase](docs/capturas/11-supabase.png) |

---

## 🧭 Cómo se usa (flujo de pantallas)

```
Bienvenida ─┬─ Comenzar ──► Registro ──► Configuración inicial ──► Pantalla principal
            └─ Ya tengo cuenta ──► Inicio de sesión ───────────────────┘
```

La pantalla principal tiene una barra de navegación abajo:

| Pestaña | Qué hace |
|---|---|
| **Resumen** | Saldo disponible, barra de avance, cuánto puedes gastar por día, gasto por categoría y en qué se gastó. Avisa si tus actividades pendientes no te alcanzan. |
| **Gastos** | Registrar un gasto con concepto, monto y categoría. Desliza a la izquierda para borrarlo. |
| **Actividades** | Crear y editar actividades, elegir categoría y marcar si se gastó, cuánto, y si fue gasto hormiga. |
| **Ahorro** | Meta, progreso, aportaciones, retiros y lista de movimientos. |
| **Más** | Gastos fijos, categorías, historial, gastos hormiga, cierre de semana y perfil. |

---

## 🛠️ Tecnologías

| Para qué | Qué usamos |
|---|---|
| App | Flutter (Dart) |
| Base de datos y cuentas | Supabase (Auth + PostgreSQL con seguridad por usuario, RLS) |
| Recordatorios | `flutter_local_notifications` |
| Plataformas | Android, iOS, Web y Windows |

---

## ✅ Requisitos

Antes de correr el proyecto necesitas:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado (`flutter doctor` sin errores graves).
- Visual Studio Code con las extensiones de **Flutter** y **Dart**.
- Para probar en celular: Android Studio con un emulador, o un teléfono Android con **Depuración USB**. Si no tienes, puedes probar en **Microsoft Edge** (web).
- Una cuenta gratuita de [Supabase](https://supabase.com) (solo si quieres guardar datos en la nube).

---

## 🚀 Cómo instalarlo y correrlo

1. **Clona el repositorio**

   ```powershell
   git clone https://github.com/ValeMolina612/Gasta-Bien-main-main.git
   cd Gasta-Bien-main-main
   ```

2. **Descarga las dependencias**

   ```powershell
   flutter pub get
   ```

3. **Conecta tu base de datos (opcional, pero recomendado)**

   1. Crea un proyecto en Supabase.
   2. En **SQL Editor** pega y ejecuta todo el contenido de [`supabase/esquema.sql`](supabase/esquema.sql). Ahí se crean las tablas y los permisos.
   3. En **Authentication → Sign In / Providers → Email** desactiva **Confirm email**.
   4. Copia tu **Project URL** y tu **Publishable key** (Project Settings → API Keys) y pégalos en [`lib/config/supabase_config.dart`](lib/config/supabase_config.dart).

   > ⚠️ Usa solo la clave **publishable** (o *anon*). Nunca la *secret* ni la *service_role*.

   Si no pegas nada, la app funciona igual, pero los datos solo viven mientras está abierta.

4. **Ejecuta la app**

   ```powershell
   flutter run
   ```

   Elige el dispositivo cuando te lo pida (emulador, teléfono o Edge). También puedes elegirlo directo con `flutter run -d <id>`.

### Probar en Android

```powershell
flutter doctor
flutter devices
flutter run -d <id-del-telefono>
```

### Generar el APK

```powershell
flutter build apk --release
```

El archivo queda en `build\app\outputs\flutter-apk\app-release.apk`.

### iPhone

Para compilar en iPhone se necesita macOS con Xcode: abre `ios/Runner.xcworkspace`, configura el equipo de firma de Apple y ejecuta `flutter run -d <id-del-iphone>`.

---

## 🧪 Pruebas

```powershell
flutter analyze
flutter test
```

Las pruebas automáticas revisan la validación de la contraseña, que un gasto realmente baje el dinero disponible, el corte de semana y el formato de las fechas.

---

## 🔐 Seguridad

- La contraseña debe tener mínimo 8 caracteres, con mayúscula, minúscula, número y un signo especial.
- En Supabase cada usuario solo puede ver y modificar **sus propios datos** (políticas RLS).
- La clave que va en la app es la pública; las claves privadas nunca se suben al repositorio.

---

## 📁 Estructura del proyecto

```
lib/
├── main.dart              Arranque de la app
├── theme.dart             Colores, degradado, formato de pesos y fechas
├── models.dart            Gasto, Actividad, MetaAhorro, ElementoLista, Usuario
├── app_state.dart         Estado global y sincronización con la nube
├── config/
│   └── supabase_config.dart   URL y clave pública de Supabase
├── services/
│   ├── nube.dart              Conexión con Supabase (cuentas y datos)
│   └── notificaciones.dart    Recordatorio diario
├── widgets/
│   └── comunes.dart           Campos, botones, tarjetas y validación de contraseña
└── screens/
    ├── splash_screen.dart  welcome_screen.dart  register_screen.dart
    ├── login_screen.dart   setup_screen.dart    home_screen.dart
    ├── summary_tab.dart    expenses_tab.dart    activities_tab.dart
    ├── savings_tab.dart    checklist_tab.dart   management_screens.dart
supabase/
└── esquema.sql            Tablas, permisos y seguridad de la base de datos
docs/
└── capturas/              Capturas de pantalla de la app
test/                      Pruebas automáticas
```

---

## 👥 Equipo

| Integrante | Usuario de GitHub | Qué hizo |
|---|---|---|
| _Nombre completo_ | [@ValeMolina612](https://github.com/ValeMolina612) | _Ej. pantallas, base de datos, README_ |
| _Nombre completo_ | _@usuario_ | _…_ |
| _Nombre completo_ | _@usuario_ | _…_ |

**Docente:** Anastacio Rodríguez García

---

## 🗺️ Lo que sigue

- Publicar la app en Google Play.
- Gráficas para comparar semanas.
- Modo oscuro.

---

Hecho con cariño (y con poco dinero a mitad de semana) por estudiantes de la UTNG 💙
