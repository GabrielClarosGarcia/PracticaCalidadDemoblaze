# Automatización de Pruebas Web – Demoblaze

## 1. Descripción del proyecto

Este proyecto consiste en el desarrollo de una suite de pruebas automatizadas para **Demoblaze**, una aplicación web de comercio electrónico que permite explorar productos, gestionar usuarios y realizar compras en línea.

El objetivo principal es verificar automáticamente el correcto funcionamiento de las funcionalidades de la aplicación, identificando posibles errores y comprobando que las operaciones respondan de acuerdo con los resultados esperados.

Para ello, se implementó una solución basada en **Behavior-Driven Development (BDD)**, utilizando Cucumber y Gherkin para describir los comportamientos esperados, y Ruby, Capybara y Selenium WebDriver para ejecutar las pruebas sobre el navegador.

La automatización comprende funcionalidades de navegación, catálogo de productos, registro, inicio y cierre de sesión, carrito de compras, formularios y proceso de compra.

## 2. ¿Qué hace el proyecto?

La suite permite ejecutar pruebas automatizadas que verifican diferentes comportamientos de Demoblaze:

- **Navegación:** comprueba la carga de la página principal, navegación entre secciones y funcionamiento de los elementos de la interfaz.
- **Catálogo de productos:** verifica la visualización de categorías, productos, tarjetas, detalles y precios.
- **Gestión de usuarios:** comprueba los formularios de registro, inicio de sesión y cierre de sesión, incluyendo validaciones.
- **Carrito de compras:** verifica la incorporación y eliminación de productos, cálculo de totales y comportamiento del carrito.
- **Proceso de compra:** comprueba los formularios, datos del cliente, importes y confirmación de las compras.
- **Formularios y secciones informativas:** verifica el comportamiento de los formularios y las secciones de contacto e información de la aplicación.

Además, cuenta con un conjunto de pruebas identificado mediante la etiqueta `@smoke`, que permite comprobar rápidamente las funcionalidades esenciales después de realizar cambios en la aplicación.

## 3. Tecnologías y herramientas utilizadas

| Tecnología / Herramienta | Aplicación |
|---|---|
| Ruby 3.0.2 | Lenguaje de programación utilizado para implementar las pruebas. |
| Cucumber 9.2.1 | Framework para ejecutar escenarios de pruebas BDD. |
| Gherkin | Lenguaje utilizado para describir los escenarios. |
| Capybara 3.40.0 | Interacción y validación de elementos de la aplicación web. |
| Selenium WebDriver 4.x | Automatización del navegador. |
| Google Chrome | Navegador utilizado para ejecutar las pruebas. |
| Bundler 2.2.22 | Administración de dependencias del proyecto. |
| Visual Studio Code | Entorno de desarrollo. |
| Git y GitHub | Control de versiones y almacenamiento del repositorio. |
| Trello | Organización, planificación y seguimiento de las actividades del equipo. |

## 4. Organización del proyecto

El proyecto mantiene una estructura modular para facilitar el mantenimiento y la reutilización del código.

- **features/:** contiene los archivos `.feature`, donde se describen las funcionalidades y escenarios utilizando Gherkin.
- **features/step_definitions/:** contiene los archivos Ruby que implementan los pasos definidos en los escenarios.
- **features/support/:** contiene la configuración del entorno y los Hooks necesarios para la ejecución.
- **reports/:** almacena los reportes de ejecución.
- **screenshots/:** almacena las capturas de pantalla generadas durante las pruebas.

La implementación utiliza técnicas como Background, Scenario Outline, tablas de datos, selectores CSS y XPath, Hooks y validaciones específicas. También se emplea una organización basada en Page Object Model (POM) para favorecer la reutilización y el mantenimiento del código.

## 5. Requisitos previos

Antes de ejecutar el proyecto, se necesita:

- Ruby 3.0.2.
- Bundler 2.2.22.
- Google Chrome instalado.
- Visual Studio Code (recomendado).
- Conexión a Internet.
- Dependencias del proyecto instaladas.

## 6. Instalación y configuración

Abrir la carpeta del proyecto en Visual Studio Code y acceder a una terminal desde el directorio raíz.

Instalar las dependencias:

```bash
bundle install
```

Verificar las versiones:

```bash
ruby -v
bundle -v
```

Una vez instaladas las dependencias, el entorno estará preparado para ejecutar las pruebas.

## 7. ¿Cómo ejecutar las pruebas?

Todos los comandos siguientes deben ejecutarse desde la carpeta raíz del proyecto.

### Ejecutar todas las pruebas

```bash
bundle exec cucumber --publish-quiet
```

Este comando ejecuta todos los escenarios automatizados disponibles en el proyecto.

### Ejecutar únicamente el Smoke Test

```bash
bundle exec cucumber --tags @smoke --publish-quiet
```

Ejecuta exclusivamente los escenarios identificados con la etiqueta `@smoke`, permitiendo verificar rápidamente las funcionalidades esenciales de la aplicación.

### Ejecutar una funcionalidad específica

```bash
bundle exec cucumber features/F014_checkout_purchase.feature --publish-quiet
```

Permite ejecutar únicamente los escenarios contenidos en el archivo indicado.

### Validar los escenarios sin ejecutar el navegador

```bash
bundle exec cucumber --dry-run --publish-quiet
```

Permite comprobar la definición y asociación de los pasos sin realizar las interacciones con la aplicación.

## 8. Reportes y evidencias

Durante la ejecución, Cucumber muestra los resultados de los escenarios y pasos, indicando cuáles fueron exitosos y cuáles presentaron errores.

Para generar un reporte de ejecución en formato TXT:

```bash
bundle exec cucumber --format pretty --out reports/test-report.txt --publish-quiet
```

Las capturas de pantalla generadas mediante los Hooks permiten respaldar la ejecución y facilitar el análisis de los escenarios que presentan fallos.

Los reportes y evidencias se encuentran organizados en sus respectivas carpetas dentro del proyecto.

## 9. Consideraciones

- La aplicación Demoblaze debe estar disponible durante la ejecución.
- Se requiere conexión a Internet.
- Las pruebas utilizan información ficticia para realizar las operaciones.
- Los resultados pueden variar si la aplicación modifica su interfaz o comportamiento.
- Se recomienda ejecutar el Smoke Test después de realizar cambios importantes para comprobar que las funcionalidades esenciales continúan operativas.

## 10. Equipo de desarrollo

Proyecto académico desarrollado en la asignatura de Gestión de Calidad de Sistemas.

**Aplicación bajo prueba:** Demoblaze.

**Metodología:** Behavior-Driven Development (BDD).

**Lenguaje:** Ruby.

**Framework:** Cucumber.

**Herramientas de automatización:** Capybara y Selenium WebDriver.
