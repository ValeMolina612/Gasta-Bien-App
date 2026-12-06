# Gasta Bien

App móvil en Flutter para administrar el presupuesto semanal, los gastos reales, el ahorro y el historial.

## Flujo de pantallas

```
Bienvenida ─┬─ Comenzar ──► Registro ──► Configuración inicial ──► Pantalla principal
            └─ Ya tengo cuenta ──► Inicio de sesión ───────────────────┘
```

Pantalla principal (barra de navegación inferior):

| Pestaña | Qué hace |
|---|---|
| Resumen | Saldo disponible, barra de avance, cuánto puedes gastar por día y gasto por categoría. Avisa si las actividades pendientes no te alcanzan. |
| Gastos | Registrar gasto (concepto, monto, categoría). Desliza a la izquierda para borrar. |
| Actividades | Crear y editar actividades, elegir categoría, registrar monto real, estado y gasto hormiga. |
| Ahorro | Meta, progreso, aportaciones, retiros y lista de movimientos. |
| Más | Gastos fijos, categorías, historial, gastos hormiga, cierre semanal y perfil. |

Menú ⋮ de la barra superior: cambiar presupuesto y cerrar sesión.

## Estructura del código

```
lib/
├── main.dart            Arranque y tema
├── theme.dart           Paleta, degradado y formato de pesos
├── models.dart          Gasto, Actividad, MetaAhorro, ElementoLista, Usuario
├── app_state.dart       Estado global (ChangeNotifier) y guardado en la nube
├── config/supabase_config.dart  URL y clave pública de Supabase
├── services/nube.dart   Conexión con Supabase (cuentas y tablas)
├── services/notificaciones.dart Recordatorio diario
├── widgets/comunes.dart Campos, botones y tarjetas reutilizables
└── screens/
    ├── welcome_screen.dart   register_screen.dart   login_screen.dart
    ├── setup_screen.dart     home_screen.dart
    └── summary_tab.dart  expenses_tab.dart  activities_tab.dart
        savings_tab.dart  management_screens.dart  splash_screen.dart
```

## Base de datos (Supabase)

La app guarda las cuentas y todos los datos en Supabase:

- **Autenticación**: registro e inicio de sesión con correo y contraseña (`lib/services/nube.dart`).
- **Tablas** (`supabase/esquema.sql`): `perfiles`, `categorias`, `gastos_fijos`, `actividades`, `gastos`, `semanas`, `movimientos_ahorro` y `lista`.
- **Seguridad**: Row Level Security activado; cada usuario solo puede ver y modificar sus propias filas.
- **Guardado automático**: cada cambio se sube a la nube unos instantes después (Más → Perfil → Base de datos muestra la hora del último guardado y el botón «Sincronizar»).

### Configurar

1. Crea un proyecto en [supabase.com](https://supabase.com).
2. En **SQL Editor** pega y ejecuta todo `supabase/esquema.sql`.
3. En **Authentication → Sign In / Providers → Email** desactiva «Confirm email» si quieres entrar sin confirmar el correo.
4. En **Project Settings → API** copia la URL y la clave pública (*publishable* / *anon*) en `lib/config/supabase_config.dart`. Nunca uses la clave *secret* ni *service_role*.

Si `supabase_config.dart` sigue diciendo `PEGA_AQUI`, la app funciona sin base de datos y los datos solo viven en memoria.

## Ejecutar en el navegador (Edge)

```powershell
flutter pub get
flutter run -d edge
```

## Pantallas completadas

- Splash Screen con redirección según sesión.
- Administración de gastos fijos y categorías (crear, editar, activar o desactivar).
- Detalle de actividad con categoría, monto real, estado y marca de gasto hormiga.
- Seguimiento de ahorro con aportaciones y retiros.
- Historial y detalle de semanas cerradas.
- Acumulado de gastos hormiga.
- Cierre confirmado de semana sin borrar el historial.
- Perfil y preferencias básicas.

## Comprobar el proyecto

Desde la raíz ejecuta:

```powershell
flutter pub get
flutter analyze
flutter test
```

## Ejecutar en un teléfono

El proyecto incluye las plataformas nativas `android/` e `ios/`.

### Android

1. Instala [Android Studio](https://developer.android.com/studio) y, desde el SDK Manager, instala el Android SDK, Platform-Tools y un emulador (o conecta un teléfono Android).
2. Activa las **Opciones de desarrollador** y la **Depuración USB** en el teléfono.
3. En la raíz del proyecto ejecuta:

   ```powershell
   flutter doctor
   flutter devices
   flutter run
   ```

   Si aparecen varios dispositivos, indica el teléfono con `flutter run -d <id>`.

### iPhone

Para compilar y cargar la aplicación en un iPhone se necesita macOS con Xcode. Abre el proyecto en `ios/Runner.xcworkspace`, configura el equipo de firma de Apple y ejecuta:

```bash
flutter run -d <id-del-iphone>
```

Desde Windows se puede preparar el código iOS, pero no compilarlo ni instalarlo en un iPhone.
