# Automatización de Pruebas Web – Demoblaze (POM)

## 1. Descripción del proyecto

Este proyecto implementa la suite de pruebas E2E automatizadas para **Demoblaze** utilizando **Behavior-Driven Development (BDD)** con **Cucumber / Gherkin** y una arquitectura **Page Object Model (POM)** modular sobre **Ruby 3.4**, **Capybara** y **Selenium WebDriver**.

La automatización cubre navegación, catálogo de productos, registro, inicio y cierre de sesión, carrito de compras, formularios (`Contact`, `About us`), carrusel y flujo completo de compra (`23` features, `99` escenarios ejecutables), incluyendo un subconjunto etiquetado con `@smoke` para validación rápida.

## 2. Tecnologías y herramientas utilizadas

| Tecnología / Herramienta | Aplicación |
|---|---|
| Ruby 3.4 + Bundler 4.x | Lenguaje y gestión de dependencias de la suite. |
| Cucumber 9.2.1 + Gherkin | Ejecución de escenarios BDD y reportes `HTML` / `JSON`. |
| Capybara 3.40.0 + Selenium WebDriver 4.x | Interacción y sincronización adaptativa (cero `sleep`). |
| Google Chrome (headed / headless) | Navegador bajo prueba con perfiles en `cucumber.yml`. |
| RSpec + SimpleCov (`>= 80%`) | Pruebas unitarias de `lib/` y *Architecture Fitness Functions*. |
| RuboCop (`CC <= 3`) | Calidad estática y límite estricto de complejidad ciclomática. |

## 3. Organización del proyecto (Page Object Model)

- **`config/test_config.yml`:** Configuración externa (`base_url`, `browser`, `headless`, `default_max_wait_time`, sobrescribible vía variables de entorno).
- **`lib/demoblaze/config/`:** `SuiteConfig` con carga y validación *Fail Fast*.
- **`lib/demoblaze/pages/`:** `BasePage`, `HomePage`, `ProductPage`, `CartPage` y componentes reutilizables en `pages/components/` (`NavigationBar`, `LoginModal`, `SignUpModal`, `OrderModal`, `PurchaseConfirmationDialog`, `ContactModal`, `AboutUsModal`, `CarouselComponent`).
- **`lib/demoblaze/support/`:** `DriverFactory`, `PageFactory`, `TestDataFactory` y `FailureReporter`.
- **`lib/demoblaze/architecture/`:** `FitnessChecker` (reglas automáticas de frontera POM, cero `sleep`, cero selectores en `.feature`, cero Singletons/globales).
- **`features/`:** Escenarios Gherkin (`.feature`), `step_definitions/` delegando únicamente al POM y `support/` (`env.rb`, `test_world.rb`, `hooks.rb`).
- **`spec/`:** Pruebas unitarias (`spec/unit/`) y pruebas de arquitectura (`spec/architecture/fitness_spec.rb`).
- **`bin/verify_quality_gates.sh`:** Compuerta ejecutable *Fail Fast* (`rubocop` + `rspec` + `cucumber --dry-run`).
- **`reports/` (ignorado en Git):** Reportes `cucumber_report.html`, `cucumber_report.json` y capturas en `reports/screenshots/`.

## 4. Instalación

```bash
bundle install
ruby -v
bundle -v
```

## 5. Ejecución de pruebas y perfiles (`cucumber.yml`)

Todos los comandos se ejecutan desde la raíz del proyecto:

### Suite completa en modo `headless` (`0` reintentos, recomendado local/CI)

```bash
bundle exec cucumber -p headless
```

### Modo visible `default` (`headed`, `0` reintentos)

```bash
bundle exec cucumber -p default --tags @smoke
```

### Modo `ci` (`headless`, `--retry 1`, reportes `HTML` + `JSON`)

```bash
bundle exec cucumber -p ci
```

### Ejecutar una funcionalidad específica o validar sin navegador

```bash
bundle exec cucumber -p headless features/F014_checkout_purchase.feature
bundle exec cucumber -p headless --dry-run
```

## 6. Compuerta de calidad (RuboCop + RSpec + SimpleCov + Fitness)

```bash
./bin/verify_quality_gates.sh
```

También pueden ejecutarse individualmente:

```bash
bundle exec rubocop
bundle exec rspec
```

## 7. Reportes y evidencias de fallo

Cada ejecución genera automáticamente:
- `reports/cucumber_report.html`: reporte visual con capturas PNG y contexto JSON embebidos ante fallos.
- `reports/cucumber_report.json`: salida estructurada consumible por pipelines CI.
- `reports/screenshots/<scenario>_<timestamp>.png`: capturas generadas automáticamente por `FailureReporter` cuando un escenario falla, acompañadas de un registro JSON estructurado (`timestamp`, `scenario_name`, `status`, `current_url`, `last_page_action`, `error_message`).

## 8. Consideraciones

- Demoblaze (`https://www.demoblaze.com`) debe estar accesible y con conexión a Internet.
- Las credenciales de cuenta de prueba (`TestAccountCredentials`) se declaran explícitamente en los escenarios `.feature` por requisito de trazabilidad académica.
- `reports/` y `coverage/` están excluidos del control de versiones mediante `.gitignore`.
