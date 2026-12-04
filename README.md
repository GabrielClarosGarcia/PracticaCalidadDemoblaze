# Automatización de Pruebas – Demoblaze

## 1. Descripción del proyecto

Este proyecto consiste en el desarrollo de una suite de pruebas automatizadas para la aplicación web [Demoblaze](https://www.demoblaze.com/), una tienda virtual de demostración que permite visualizar productos, navegar por categorías, gestionar un carrito de compras y realizar compras.

El objetivo principal es verificar el correcto funcionamiento de las funcionalidades principales de la aplicación mediante pruebas automatizadas, utilizando el enfoque **Behavior-Driven Development (BDD)** y el lenguaje Gherkin.

Las pruebas simulan las acciones que realizaría un usuario real, verificando tanto los flujos exitosos como diferentes situaciones y comportamientos de la aplicación.

## 2. Objetivos

- Automatizar las funcionalidades principales de Demoblaze.
- Verificar la navegación y visualización del catálogo de productos.
- Validar el funcionamiento del registro, inicio y cierre de sesión.
- Comprobar las operaciones del carrito de compras.
- Verificar los formularios de contacto y compra.
- Validar los precios, cantidades y totales de los productos.
- Implementar pruebas Smoke, funcionales y End-to-End.
- Mejorar la mantenibilidad y reutilización del código mediante Page Object Model.

## 3. Aplicación bajo prueba (AUT)

| Característica | Descripción |
|---|---|
| Aplicación | Demoblaze |
| Tipo | Tienda virtual de demostración |
| URL | https://www.demoblaze.com/ |
| Plataforma | Aplicación web |
| Tipo de pruebas | Automatización funcional y End-to-End |

## 4. Tecnologías y herramientas utilizadas

| Tecnología | Utilidad |
|---|---|
| Ruby 3.0.2 | Lenguaje de programación |
| Cucumber 9.2.1 | Ejecución de escenarios BDD |
| Gherkin | Descripción de escenarios de prueba |
| Capybara 3.40.0 | Interacción y validación de elementos web |
| Selenium WebDriver 4.x | Automatización del navegador |
| Google Chrome | Navegador utilizado para las pruebas |
| Bundler 2.2.22 | Gestión de dependencias |
| Git y GitHub | Control de versiones y colaboración |
| Visual Studio Code | Entorno de desarrollo |
| Trello | Organización y seguimiento de tareas |

## 5. Funcionalidades automatizadas

La suite contempla las siguientes áreas funcionales:

### 5.1 Página principal y navegación
- Carga de la página principal.
- Visualización de categorías y productos.
- Navegación mediante el menú principal.
- Navegación mediante los botones del navegador.
- Funcionamiento del carrusel de imágenes.
- Actualización de la página y conservación del catálogo.

### 5.2 Catálogo de productos
- Filtrado por categorías: Phones, Laptops y Monitors.
- Navegación entre páginas del catálogo.
- Visualización de tarjetas de productos.
- Verificación de nombres, precios y descripciones.
- Visualización de detalles de los productos.

### 5.3 Gestión de usuarios
- Registro de usuarios.
- Validación de campos obligatorios.
- Inicio de sesión.
- Cierre de sesión.
- Validación de credenciales y mensajes de respuesta.

### 5.4 Carrito de compras
- Agregar productos al carrito.
- Agregar varios productos diferentes.
- Agregar productos duplicados.
- Verificar nombres y precios.
- Calcular el total de la compra.
- Eliminar productos.
- Verificar la persistencia del carrito después de actualizar la página.

### 5.5 Formularios y proceso de compra
- Visualización del formulario de contacto.
- Validación del envío de mensajes.
- Visualización del formulario Place Order.
- Validación de campos y controles.
- Verificación de información obligatoria.
- Confirmación de compras.
- Validación del importe y los datos de confirmación.

### 5.6 Pruebas End-to-End
Se implementan escenarios que verifican el proceso completo de compra, desde la selección de productos en el catálogo hasta su incorporación al carrito, validación del importe, llenado del formulario y confirmación de la compra.

## 6. Estructura del proyecto

La organización del repositorio sigue una separación de responsabilidades para facilitar el mantenimiento y la ampliación de las pruebas.

```text
PracticaCalidadDemoblaze/
│
├── features/
│   ├── F001_homepage.feature
│   ├── F002_product_categories.feature
│   ├── ...
│   │
│   ├── step_definitions/
│   │   ├── homepage_steps.rb
│   │   ├── authentication_steps.rb
│   │   ├── checkout_steps.rb
│   │   ├── cart_steps.rb
│   │   └── ...
│   │
│   └── support/
│       ├── env.rb
│       └── hooks.rb
│
├── reports/
│   └── screenshots/
│
├── Gemfile
├── Gemfile.lock
├── Rakefile
└── README.md
```

**Descripción de los componentes:**

- **features/:** contiene los archivos `.feature`, donde se describen los escenarios mediante Gherkin.
- **step_definitions/:** contiene las implementaciones Ruby que relacionan los pasos Given, When y Then con las acciones de automatización.
- **support/:** contiene la configuración del entorno y los mecanismos de soporte para la ejecución.
- **Page Objects:** encapsulan los localizadores y las operaciones de las páginas, facilitando la reutilización del código.
- **reports/:** almacena evidencias de ejecución, como capturas de pantalla de escenarios fallidos.
- **Gemfile:** define las dependencias del proyecto.
- **Gemfile.lock:** registra las versiones de las dependencias instaladas.
- **Rakefile:** permite organizar y ejecutar tareas del proyecto.
- **README.md:** documenta el proyecto y sus instrucciones de ejecución.

## 7. Instalación y configuración del entorno

### 7.1 Requisitos previos

Antes de ejecutar el proyecto se necesita:

- Ruby 3.0.2.
- Bundler 2.2.22.
- Google Chrome instalado.
- Git.
- Conexión a Internet.
- Las dependencias especificadas en el Gemfile.

### 7.2 Clonar el repositorio

Clonar el repositorio desde GitHub y acceder a la carpeta del proyecto:

```bash
cd PracticaCalidadDemoblaze
```

### 7.3 Verificar las versiones

```bash
ruby -v
bundle -v
```

### 7.4 Instalar Bundler

Si todavía no se encuentra instalado:

```bash
gem install bundler -v 2.2.22
```

### 7.5 Instalar las dependencias

Desde la raíz del proyecto ejecutar:

```bash
bundle install
```

Este comando instala las gemas necesarias para ejecutar las pruebas automatizadas.

## 8. Ejecución de las pruebas

Todos los comandos deben ejecutarse desde la raíz del proyecto.

### 8.1 Ejecutar toda la suite

```bash
bundle exec cucumber --publish-quiet
```

Ejecuta todos los escenarios automatizados disponibles.

### 8.2 Ejecutar únicamente el Smoke Test

```bash
bundle exec cucumber --tags @smoke --publish-quiet
```

Ejecuta únicamente los escenarios identificados con la etiqueta `@smoke`, que cubren funcionalidades esenciales de la aplicación.

### 8.3 Ejecutar una funcionalidad específica

Ejemplo:

```bash
bundle exec cucumber features/F014_checkout_purchase.feature --publish-quiet
```

### 8.4 Ejecutar un escenario específico

Se puede ejecutar un escenario indicando el archivo y el número de línea:

```bash
bundle exec cucumber features/F014_checkout_purchase.feature:29 --publish-quiet
```

### 8.5 Verificar los escenarios sin ejecutarlos

```bash
bundle exec cucumber --dry-run --publish-quiet
```

Permite revisar los escenarios detectados y su correspondencia con las definiciones de pasos sin realizar la interacción con el navegador.

### 8.6 Generar un reporte de Smoke Test

Para guardar el resultado de la ejecución en un archivo:

```bash
bundle exec cucumber --tags @smoke --format pretty --out smoke-report.txt --publish-quiet
```

El archivo `smoke-report.txt` contendrá el resultado de la ejecución para su revisión y presentación como evidencia.

## 9. Estrategias y técnicas de automatización

Durante el desarrollo se aplican las siguientes técnicas:

**BDD y Gherkin:** permiten describir el comportamiento esperado desde la perspectiva del usuario.

**Given-When-Then:** estructura los escenarios en contexto, acción y resultado esperado.

**Background:** permite reutilizar pasos comunes de preparación dentro de una funcionalidad.

**Scenario Outline:** permite ejecutar un mismo escenario con diferentes conjuntos de datos mediante tablas Examples.

**Tablas de datos:** facilitan la validación de varios productos, campos y valores sin duplicar pasos.

**Selectores CSS y XPath:** permiten localizar elementos específicos del DOM para realizar interacciones y verificaciones.

**Validaciones rigurosas:** se comprueban nombres, precios, cantidades, mensajes, estados de formularios y resultados de las operaciones, evitando limitar las pruebas a verificar únicamente la existencia de elementos.

**Page Object Model (POM):** separa las interacciones y localizadores de la lógica de los escenarios, favoreciendo la reutilización y el mantenimiento.

**Hooks:** permiten ejecutar acciones durante el ciclo de vida de las pruebas, incluyendo la captura de evidencias cuando se producen fallos.

## 10. Evidencias y resultados

Los resultados de las ejecuciones se muestran en la terminal mediante Cucumber, indicando:

- Cantidad de escenarios ejecutados.
- Escenarios aprobados y fallidos.
- Cantidad de pasos ejecutados.
- Tiempo total de ejecución.

Las capturas de pantalla generadas ante fallos se almacenan en:

```text
reports/screenshots/
```

Los reportes de ejecución deben conservarse como evidencia del funcionamiento de la suite y presentarse junto con la documentación del proyecto.

## 11. Consideraciones

- La aplicación Demoblaze debe estar disponible para realizar las pruebas.
- Se requiere conexión a Internet durante la ejecución.
- Los escenarios de autenticación utilizan una cuenta de prueba configurada por el equipo.
- Los datos introducidos en los formularios de compra son datos ficticios para pruebas.
- No se deben almacenar contraseñas reales ni información sensible dentro del repositorio.
- Los resultados pueden variar si la aplicación bajo prueba modifica su interfaz o comportamiento.

## 12. Equipo de trabajo

Proyecto académico desarrollado en la asignatura de Gestión de Calidad de Sistemas.

**Proyecto:** Automatización de pruebas funcionales de Demoblaze.

**Metodología:** Behavior-Driven Development (BDD).

**Herramientas principales:** Ruby, Cucumber, Capybara y Selenium WebDriver.
