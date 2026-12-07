# FinTrack — Aplicación Móvil de Finanzas Personales (Flutter + API Laravel)

**FinTrack** es una aplicación móvil multiplataforma desarrollada en **Flutter** (con gestión de estado mediante `Provider` y persistencia local con `sqflite`) conectada a una **API REST en Laravel** para la gestión integral de finanzas personales: registro y seguimiento de **ingresos**, **egresos** y **ahorros**, definición de **metas de ahorro** (a corto y largo plazo), visualización de **estadísticas**, administración de **categorías**, búsqueda/filtrado y cambio de tema claro/oscuro.



---

## Tabla de Contenidos

1. [Arquitectura del Proyecto](#arquitectura-del-proyecto)
2. [Integración con la API de Laravel](#integración-con-la-api-de-laravel)
3. [Estructura de Carpetas y Rutas en Flutter](#estructura-de-carpetas-y-rutas-en-flutter)
4. [Instalación, Ejecución y Reseteo de Base de Datos](#instalación-ejecución-y-reseteo-de-base-de-datos)
5. [Capturas de Pantalla](#capturas-de-pantalla)


---

## Arquitectura del Proyecto

El sistema sigue una arquitectura cliente-servidor con soporte de datos locales:

- **Frontend Móvil (Flutter):**
  - **Gestión de estado:** `Provider` (`AuthProvider`, `FinanceProvider`, `ThemeProvider`).
  - **Persistencia local / caché offline:** `sqflite` para almacenar y sincronizar información local cuando no hay conexión o al refrescar.
  - **Interfaz de usuario:** Diseño adaptable a modo claro y modo oscuro (`ThemeToggleButton` / `ThemeProvider`), con navegación inferior (`NavigationBar` + `IndexedStack`) y modales/diálogos para creación y edición rápida.
- **Backend API (Laravel):**
  - **Repositorio de la API en GitHub:** `[https://github.com/SSSG7Y/INF_662_SeguraSaulo_API_REST]` 
  - **Endpoints REST:** Autenticación de usuario, gestión de categorías y CRUD de transacciones (`ingreso`, `egreso` y `ahorro`) serializadas mediante Resources.

---

## Integración con la API de Laravel

El backend en Laravel expone los recursos necesarios para autenticar al usuario y administrar su historial financiero.

### Endpoints / Rutas de API utilizadas

| Método | Ruta / Endpoint (ejemplo) | Descripción |
| :--- | :--- | :--- |
| `POST` | `/api/login` | Autentica al usuario con correo y contraseña y devuelve el token de acceso. |
| `POST` | `/api/logout`  | Revoca o invalida la sesión/token actual del usuario. |
| `GET` | `/api/transactions` | Obtiene el listado de transacciones (`ingreso`, `egreso`, `ahorro`) del usuario autenticado. |
| `POST` | `/api/transactions` | Crea una nueva transacción (soporta `type: 'ahorro'`, `category_id` nullable y `description` nullable). |
| `PUT` / `PATCH` | `/api/transactions/{id}` | Actualiza una transacción o ahorro existente. |
| `DELETE` | `/api/transactions/{id}` | Elimina una transacción o ahorro por su ID. |
| `GET` | `/api/categories` | Lista las categorías disponibles para ingresos y egresos. |
| `POST` / `PUT` / `DELETE` | `/api/categories` | Administración de categorías desde la vista de categorías. |

### Cambios clave en el modelo y migración de `transactions` (Laravel)

- **`description` (`nullable`):** Permite añadir detalles descriptivos opcionales en transacciones y ahorros (por ejemplo, *"Compra de la semana"* o el motivo de un ahorro).
- **`category_id` (`nullable`):** Permite registrar transacciones de tipo `'ahorro'` sin obligar a asignar una categoría de ingreso/egreso tradicional.
- **Tipo `'ahorro'`:** Validación y lógica habilitadas en la API junto con `'ingreso'` y `'egreso'`.
- **Serialización en Resources:** Asegura que campos como `description`, `type`, `amount`, `date` y marcas de tiempo (`created_at`) se serialicen correctamente hacia Flutter.

---

## Estructura de Carpetas y Rutas en Flutter

### Estructura principal en `lib/`

```text
lib/
├── main.dart                         # Punto de entrada, configuración de Providers y temas
├── models/
│   ├── category_model.dart           # Modelo de categorías
│   └── transaction_model.dart        # Modelo de transacciones (ingreso, egreso, ahorro) y parseo de fecha/hora local
├── providers/
│   ├── auth_provider.dart            # Estado de autenticación (login, token, loading, errorMessage)
│   ├── finance_provider.dart         # Estado financiero (transacciones, categorías, CRUD, offline/sqflite)
│   └── theme_provider.dart           # Control de tema claro / oscuro
├── screens/
│   ├── login_screen.dart             # Pantalla de inicio de sesión rediseñada con soporte de tema
│   ├── home_screen.dart              # Panel principal: resumen, metas, filtros, ahorros, transacciones y logout
│   ├── stats_screen.dart             # Pantalla de estadísticas y progreso frente a la meta de ahorro
│   ├── categories_screen.dart        # Gestión de categorías
│   ├── search_screen.dart            # Búsqueda y filtrado por categoría, fecha o monto
│   └── transaction_detail_screen.dart# Detalle completo de cada transacción/ahorro
└── widgets/
    ├── summary_card_widget.dart      # Tarjeta de resumen (ingresos, egresos, balance, ahorro y meta)
    ├── theme_toggle_button.dart      # Botón para alternar modo claro/oscuro
    └── transaction_tile_widget.dart  # Elemento de lista para cada transacción con acciones de editar/eliminar
```

### Rutas de navegación utilizadas en la aplicación

La navegación se gestiona principalmente mediante `Navigator.of(context)` con `MaterialPageRoute` y navegación por pestañas en `HomeScreen`:

- **Pantalla de Login (`LoginScreen`):**
  - Acceso inicial o tras cerrar sesión (`pushReplacement` hacia `HomeScreen` al iniciar sesión; `pushAndRemoveUntil` limpiando la pila al cerrar sesión desde `HomeScreen`).
- **Pantalla Principal (`HomeScreen`) con 3 pestañas (`NavigationBar` + `IndexedStack`):**
  - **Pestaña 0 — Resumen (`_buildOverviewTab`):** Muestra el saldo (`ingresos - egresos`), totales de ingresos, egresos y ahorros, progreso hacia la meta de ahorro, barra de búsqueda rápida, filtro segmentado (`Todos`, `Ingresos`, `Egresos`, `Ahorro`), listado de transacciones y botones flotantes para **Nuevo ahorro** (`Icons.savings`) y **Nueva transacción** (`Icons.add`).
  - **Pestaña 1 — Estadísticas (`StatsScreen`):** Recibe `metaAhorro` y muestra métricas y gráficos comparativos.
  - **Pestaña 2 — Categorías (`CategoriesScreen`):** Administrar categorías disponibles.
- **Pantallas secundarias invocadas desde `HomeScreen`:**
  - **Búsqueda (`SearchScreen`):** Se abre al tocar el campo de búsqueda (`initialTypeFilter: _typeFilter`) y recarga datos al volver.
  - **Detalle de Transacción (`TransactionDetailScreen`):** Se abre al tocar un elemento de la lista (`TransactionTileWidget`) para consultar tipo, descripción, categoría, fecha, hora e ID.

---




## Instalación, Ejecución y Reseteo de Base de Datos

### Backend (Laravel)

```bash
# Instalar dependencias (si es necesario)
composer install

# Configurar .env y clave de aplicación
cp .env.example .env
php artisan key:generate

# Resetear base de datos y ejecutar seeders
php artisan migrate:fresh --seed

# Limpiar caché de configuración y levantar servidor
php artisan config:clear
php artisan serve
```

> **Comandos útiles para resetear datos y refrescar seeders:**
> - Resetear todo y correr todos los seeders: `php artisan migrate:fresh --seed`
> - Resetear y correr un seeder específico: `php artisan migrate:fresh --seeder=NombreDelSeeder`
> - Re-ejecutar seeders sin recrear tablas: `php artisan db:seed`

### Frontend (Flutter — FinTrack)

```bash
# Obtener paquetes
flutter pub get

# Limpiar compilaciones previas si renombraste el proyecto
flutter clean

# Ejecutar la aplicación
flutter run
```

---

## Capturas de Pantalla

Reemplaza los enlaces de ejemplo por las rutas o URLs de tus capturas de pantalla:

- **Pantalla de Inicio de Sesión (`LoginScreen`):**
  `![Pantalla de Login](/capturas/login.png)`
- **Pantalla Principal / Resumen (`HomeScreen`):**
  `![Resumen](/capturas/resumen.png)`
- **Formulario nueva transaccion (`Nueva transaccion`):**
  `![Nueva transaccion](/capturas/formulario.png)`
- **Detalle de Transacción (`TransactionDetailScreen`):**
  `![Detalle Transacción](/capturas/detalle.png)`
- **Estadísticas y Categorías (`StatsScreen` / `CategoriesScreen`):**
  `![Estadísticas](/capturas/estadisticas.png)![Categorias](/capturas/categoria.png)`

---

