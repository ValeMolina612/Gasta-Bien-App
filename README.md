#  Gasta Bien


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
| ![Bienvenida] <img width="300" height="800" alt="image" src="https://github.com/user-attachments/assets/a67db4e2-4cfd-46ac-abcc-3a3384d78aae" />
 | ![Registro]<img width="300" height="800" alt="image" src="https://github.com/user-attachments/assets/6aefef24-1968-4cc0-a2fd-be7890b06f56" />
 | ![Resumen]  |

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
docs/
└── capturas/              Capturas de pantalla de la app
test/                      Pruebas automáticas
```

---

##  Equipo

| Integrante | Usuario de GitHub | Qué hizo |
|---|---|---|
| _Nombre completo_ | [@ValeMolina612](https://github.com/ValeMolina612) | _Ej. pantallas, base de datos, README_ |
| _Nombre completo_ | _@usuario_ | _…_ |
| _Nombre completo_ | _@usuario_ | _…_ |

**Docente:** Anastacio Rodríguez García
