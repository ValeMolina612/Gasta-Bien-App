# Gasta Bien

## Publicación de la app

https://valemolina612.github.io/Gasta-Bien-App/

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



##  Así se ve

> Capturas 

| Bienvenida | Crear cuenta | Resumen |
|:--:|:--:|:--:|
|  <img width="300" height="800" alt="image" src="https://github.com/user-attachments/assets/a67db4e2-4cfd-46ac-abcc-3a3384d78aae" /> | <img width="300" height="800" alt="image" src="https://github.com/user-attachments/assets/6aefef24-1968-4cc0-a2fd-be7890b06f56" /> | <img width="615" height="887" alt="image" src="https://github.com/user-attachments/assets/25a19a99-ad3d-4a46-b2e6-26a9712e1a04" />|

| Actividades | ¿Sí se gastó? | Gastos |
|:--:|:--:|:--:|
| <img width="617" height="887" alt="image" src="https://github.com/user-attachments/assets/ed6020fd-71d3-4a57-b453-8d856b0ff683" /> | <img width="512" height="442" alt="image" src="https://github.com/user-attachments/assets/ea814207-1c7b-45d9-8028-66d087783eea" /> | <img width="623" height="886" alt="image" src="https://github.com/user-attachments/assets/71d280a4-e00e-41d6-b73e-fa5888d8fb14" />|

| Gastos hormiga | Ahorro | Historial de semanas |
|:--:|:--:|:--:|
|<img width="620" height="882" alt="image" src="https://github.com/user-attachments/assets/656fd21f-0e6f-4ff0-9c1b-07b381b02004" /> | <img width="621" height="885" alt="image" src="https://github.com/user-attachments/assets/5dbea213-a70e-4bf5-bab5-226c8211e4eb" /> | <img width="611" height="280" alt="image" src="https://github.com/user-attachments/assets/75694d22-103c-4c1a-831f-44180fb5894b" />|

| Perfil y recordatorio | Datos en Supabase |
|:--:|:--:|
| <img width="617" height="890" alt="image" src="https://github.com/user-attachments/assets/ac048c52-9fc1-44ff-981b-1f6693d9cbe4" /> | <img width="1916" height="955" alt="image" src="https://github.com/user-attachments/assets/45b5bb20-7e47-4a90-a7e1-a35f452144d1" />|

---

##  Cómo se usa 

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

##  Tecnologías

| Para qué | Qué usamos |
|---|---|
| App | Flutter (Dart) |
| Base de datos y cuentas | Supabase (Auth + PostgreSQL con seguridad por usuario, RLS) |
| Recordatorios | `flutter_local_notifications` |
| Plataformas | Android, iOS, Web y Windows |

---







##  Cómo correrlo

Necesitas tener instalado Flutter (con Dart 3 o más nuevo). Desde la carpeta del proyecto:

```
flutter pub get
flutter run
```

Para correr las pruebas automáticas:

```
flutter test
```

Para armar el APK de Android:

```
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

La app ya trae en `lib/config/supabase_config.dart` la URL y la clave pública de su proyecto de Supabase. Si quieres usar tu propio proyecto, corre `supabase/esquema.sql` en el SQL Editor de Supabase y cambia esos dos datos en el mismo archivo.

---

##  Seguridad

- La contraseña debe tener mínimo 8 caracteres, con mayúscula, minúscula, número y un signo especial.
- En Supabase cada usuario solo puede ver y modificar **sus propios datos** (políticas RLS).
- La clave que va en la app es la pública; las claves privadas nunca se suben al repositorio.



##  Estructura del proyecto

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
landing/                   Página de descarga de la app (GitHub Pages)
assets/                    Imágenes de la app
test/                      Pruebas automáticas
```

---


**Maestro:** Anastacio Rodríguez García

---

## Autores

- Jonathan Venancio Aguilar Hernandez ([@venancio377](https://github.com/venancio377))
- Valeria Molina Rosas ([@ValeMolina612](https://github.com/ValeMolina612))
