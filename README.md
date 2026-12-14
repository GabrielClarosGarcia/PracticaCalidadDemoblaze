# Automatización de Pruebas Web – Demoblaze (Page Object Model)

## 1. Descripción del proyecto

Suite de pruebas E2E automatizadas para **Demoblaze** (`https://www.demoblaze.com`) construida con **Behavior-Driven Development (BDD)** sobre **Cucumber / Gherkin** y una arquitectura **Page Object Model (POM) por composición** en **Ruby 3.4**, **Capybara** y **Selenium WebDriver**.

La suite cubre **23 archivos `.feature` (`99` escenarios ejecutables)** abarcando navegación principal e historial del navegador, catálogo de productos, categorías, paginación, carrusel, registro, inicio/cierre de sesión, carrito de compras, formularios (`Contact`, `About us` con video HTML5) y flujo completo de checkout/compra, además de un subconjunto rápido etiquetado con `@smoke` (`20` escenarios).

---

## 2. Tecnologías y métricas de calidad

| Tecnología / Herramienta | Propósito Técnico |
|---|---|
| **Ruby 3.4 + Bundler 4.1.1** | Runtime del proyecto y gestión reproducible de gemas (`Gemfile` + `erb`). |
| **Cucumber 9.2.1 + Gherkin** | Ejecución BDD, perfiles en `cucumber.yml` y reportes estructurados `HTML` y `JSON`. |
| **Capybara 3.40.0 + Selenium WebDriver 4.x** | Interacción con el DOM y sincronización adaptativa (`0` llamadas `sleep`). |
| **Google Chrome (`headed` / `--headless=new`)** | Navegador objetivo con soporte local y CI. |
| **RSpec + SimpleCov (`>= 80%`)** | `102` pruebas unitarias y de arquitectura con `verify_partial_doubles = true` (`96.2%` de cobertura sobre `lib/demoblaze/`). |
| **RuboCop (`CC <= 3`)** | Análisis estático estricto (`Metrics/CyclomaticComplexity: Max: 3`, `ClassLength: Max: 100`, `60/60` archivos con `0` ofensas). |

---

## 3. Arquitectura técnica

### 3.1 Estructura de directorios

```text
.
├── bin/
│   └── verify_quality_gates.sh        # Compuerta Fail Fast (RuboCop + RSpec + dry-run)
├── config/
│   └── test_config.yml                # Configuración externa (sobrescribible vía ENV)
├── features/
│   ├── *.feature                      # 23 features Gherkin puros (0 selectores CSS/XPath)
│   ├── step_definitions/*.rb          # 18 archivos delegando 100% al POM
│   └── support/
│       ├── env.rb                     # Bootstrap único de configuración y driver
│       ├── test_world.rb              # Contenedor DI por escenario
│       └── hooks.rb                   # Before/After con FailureReporter y ensure page.reset!
├── lib/demoblaze/
│   ├── config/suite_config.rb         # Carga y validación Fail Fast de configuración
│   ├── pages/                         # 4 páginas principales + 8 componentes POM
│   │   ├── base_page.rb
│   │   ├── home_page.rb
│   │   ├── product_page.rb
│   │   ├── cart_page.rb
│   │   └── components/
│   │       ├── navigation_bar.rb
│   │       ├── login_modal.rb
│   │       ├── sign_up_modal.rb
│   │       ├── order_modal.rb
│   │       ├── purchase_confirmation_dialog.rb
│   │       ├── contact_modal.rb
│   │       ├── about_us_modal.rb
│   │       └── carousel_component.rb
│   ├── support/
│   │   ├── driver_factory.rb          # Registro de Chrome + ChromeStorageResetWorkaround
│   │   ├── page_factory.rb            # Fábrica de páginas/componentes por escenario (DI)
│   │   ├── test_data_factory.rb       # Generación de usuarios únicos para registro
│   │   └── failure_reporter.rb        # Captura PNG + diagnóstico JSON resiliente
│   └── architecture/
│       └── fitness_checker.rb         # Motor de reglas de arquitectura
├── spec/
│   ├── spec_helper.rb                 # RSpec + SimpleCov (mínimo 80%)
│   ├── architecture/fitness_spec.rb   # Architecture Fitness Functions (0 allowlist)
│   └── unit/                          # Pruebas unitarias de config, pages, components y support
├── cucumber.yml                       # Perfiles default, headless y ci
└── .rubocop.yml                       # Reglas de estilo y complejidad (CC <= 3)
```

### 3.2 Componentes clave del diseño

- **Page Object Model por composición (`lib/demoblaze/pages/`):**
  - **Páginas (`4`):** `BasePage` (navegación, alertas nativas, historial `back`/`forward`, recarga, reinicio de sesión y `wait_timeout`), `HomePage` (catálogo, categorías, snapshots de precios/nombres, paginación `#next2`/`#prev2`), `ProductPage` (detalle y `Add to cart` con alerta) y `CartPage` (tabla del carrito, columnas, ítems simples/duplicados, totales y `Place Order`).
  - **Componentes (`8`):** `NavigationBar`, `LoginModal`, `SignUpModal`, `OrderModal`, `PurchaseConfirmationDialog`, `ContactModal`, `AboutUsModal` (control de video HTML5) y `CarouselComponent`.
- **Configuración externa *Fail Fast* (`config/test_config.yml` + `SuiteConfig`):**
  - Centraliza `base_url`, `browser`, `headless` y `max_wait_time` (`0 < max_wait_time <= 10`), con sobrescritura por variables de entorno (`BASE_URL`, `BROWSER`, `HEADLESS`, `MAX_WAIT_TIME`) y validación inmediata con `ConfigurationError`.
- **Driver e infraestructura (`DriverFactory`, `PageFactory`, `TestDataFactory`):**
  - `DriverFactory` registra `:demoblaze_chrome` (`headed`) y `:demoblaze_chrome_headless` (`--headless=new`, `--window-size=1366,900`, `--disable-dev-shm-usage`), e incluye `ChromeStorageResetWorkaround` para compatibilidad de `Storage.clearDataForOrigin` entre Capybara `3.40.0` y Chrome `158/159+`.
  - `PageFactory` y `TestWorld` aplican **inyección de dependencias por escenario** (cero Singletons y cero variables globales `$...`). En `TestWorld`, `RSpec::Matchers` se incluye antes que `Capybara::DSL` para evitar colisión del método `within`.
- **Sincronización adaptativa (`0` llamadas `sleep`):**
  - Todas las esperas usan el timeout centralizado de Capybara (`wait_timeout`).
  - Los modales Bootstrap 4 (`OrderModal`, `ContactModal`, `AboutUsModal`) esperan de forma determinista a que la transición CSS `transform` de `.modal.show .modal-dialog` finalice (`none` o `matrix(1, 0, 0, 1, 0, 0)`), evitando clicks perdidos durante animaciones.
  - `HomePage#open` espera adaptativamente a `catalog_visible?` tras `visit('/index.html')` para garantizar que Demoblaze inicialice la cookie UUID de sesión invitada antes de navegar a `cart.html`.
- **Gobierno arquitectónico automatizado (`FitnessChecker` + `fitness_spec.rb`):**
  - Verifica automáticamente `4` reglas sin excepciones (`0` allowlist):
    1. `step_dom_boundary`: prohíbe llamadas DOM/Capybara directas en `features/step_definitions/`.
    2. `no_sleep`: prohíbe llamadas `sleep` en `lib/` y `features/`.
    3. `gherkin_no_selectors`: prohíbe selectores CSS/XPath dentro de `.feature`.
    4. `no_singletons_or_globals`: prohíbe `include Singleton`, `@@instance`, `def self.instance` y variables globales `$...`.

---

## 4. Requisitos previos e instalación

### Requisitos previos
- **Ruby `3.4+`** y **Bundler `4.x`**
- **Google Chrome** instalado y accesible en el sistema
- **Conexión a Internet** (la suite ejecuta pruebas E2E contra `https://www.demoblaze.com`)

### Paso a paso de instalación

1. Clonar el repositorio, situarse en la rama de trabajo y entrar al directorio del proyecto:
   ```bash
   git clone https://github.com/GabrielClarosGarcia/PracticaCalidadDemoblaze.git
   cd PracticaCalidadDemoblaze
   git checkout feat/pom-refactoring
   ```
2. Verificar herramientas instaladas:
   ```bash
   ruby -v
   bundle -v
   google-chrome --version
   ```
3. Instalar dependencias:
   ```bash
   bundle install
   ```
4. Verificar que la instalación y todas las compuertas estáticas/unitarias pasan antes de correr el navegador:
   ```bash
   ./bin/verify_quality_gates.sh
   ```

---

## 5. Cómo ejecutar la suite y las compuertas de calidad

Todos los comandos se ejecutan desde la raíz del proyecto.

### 5.1 Perfiles disponibles (`cucumber.yml`)

| Perfil | Navegador | Reintentos | Reportes generados | Uso recomendado |
| :--- | :--- | :---: | :--- | :--- |
| **`headless`** | Chrome `--headless=new` | `0` | `HTML` + `JSON` | Ejecución completa local rápida y determinista. |
| **`default`** | Chrome visible (`headed`, `1366x900`) | `0` | `HTML` + `JSON` | Depuración visual y demos interactivas. |
| **`ci`** | Chrome `--headless=new` | `--retry 1` | `HTML` + `JSON` | Pipelines de integración continua (mantiene reintentos visibles en reportes). |

### 5.2 Comandos de ejecución E2E (Cucumber)

1. **Suite completa en modo `headless` (`99` escenarios, `0` reintentos):**
   ```bash
   bundle exec cucumber -p headless
   ```
2. **Smoke Test rápido (`20` escenarios críticos) en modo `headless` o visible (`default`):**
   ```bash
   bundle exec cucumber -p headless --tags @smoke
   bundle exec cucumber -p default --tags @smoke
   ```
3. **Ejecución en modo `ci` (`headless` + `--retry 1`):**
   ```bash
   bundle exec cucumber -p ci
   bundle exec cucumber -p ci --tags @smoke
   ```
4. **Ejecutar una funcionalidad o un escenario puntual:**
   ```bash
   bundle exec cucumber -p headless features/F014_checkout_purchase.feature
   bundle exec cucumber -p headless features/F001_homepage.feature:14
   ```
5. **Validar sintaxis Gherkin y mapeo de pasos sin abrir el navegador (`dry-run`):**
   ```bash
   bundle exec cucumber -p headless --dry-run --strict-undefined
   ```
6. **Sobrescribir parámetros de `config/test_config.yml` vía variables de entorno (`0 < MAX_WAIT_TIME <= 10`):**
   ```bash
   MAX_WAIT_TIME=8 bundle exec cucumber -p headless --tags @smoke
   ```

### 5.3 Compuerta de calidad (RuboCop + RSpec + SimpleCov + Fitness)

Ejecutar la compuerta completa (*Fail Fast*):
```bash
./bin/verify_quality_gates.sh
```

O ejecutar cada verificación por separado:
```bash
bundle exec rubocop                                # Calidad estática y complejidad (CC <= 3)
bundle exec rspec                                  # 102 specs + SimpleCov (>= 80%) + Fitness
bundle exec rspec spec/architecture/fitness_spec.rb # Solo Architecture Fitness Functions
bundle exec rspec spec/unit/config/cucumber_profiles_spec.rb # Contrato de cucumber.yml
```

---

## 6. Reportes estructurados y diagnóstico de fallos (`FailureReporter`)

Cada ejecución crea automáticamente `reports/screenshots/` y genera:
- **`reports/cucumber_report.html`:** reporte visual con estado por escenario, capturas PNG embebidas (`image/png`) y bloque diagnóstico (`text/plain`) ante cualquier fallo.
- **`reports/cucumber_report.json`:** salida estructurada para integración en CI (incluyendo intentos de `--retry 1` en perfil `ci`).
- **`reports/screenshots/<scenario_sanitizado>_<YYYYMMDD_HHMMSS>.png`:** captura automática creada por `FailureReporter` únicamente cuando `scenario.failed?`.

Ante un fallo, el hook `After` cierra alertas abiertas defensivamente, invoca `FailureReporter` —que emite una línea JSON en consola con exactamente 6 campos— y garantiza `page.reset!` dentro de un bloque `ensure` incluso si el driver falla al capturar la pantalla:

```json
{
  "timestamp": "2026-12-14T21:47:06Z",
  "scenario_name": "Return to the first catalog page",
  "status": "FAILED",
  "current_url": "https://www.demoblaze.com/index.html",
  "last_page_action": "HomePage#catalog_names(9)",
  "error_message": "..."
}
```

---

## 7. Consideraciones operativas

- `reports/` y `coverage/` están excluidos del control de versiones en `.gitignore`.
- Las credenciales de cuenta de prueba (`pruebaGrupo1` / `123456789`) se mantienen declaradas explícitamente en los escenarios `.feature` por trazabilidad académica.
- **Defecto externo conocido del sitio bajo prueba (`F003_catalog_pagination.feature:31`):** al pulsar `Previous` (`#prev2`) desde la página 2, el backend de Demoblaze responde con un error *off-by-one* omitiendo `"Samsung galaxy s6"` e incluyendo `"Apple monitor 24"`. La aserción original se preserva intacta para evitar falsos positivos.
