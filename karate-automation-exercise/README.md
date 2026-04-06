# Karate API Test Automation - Account Operations

Automatización de pruebas API para los endpoints de gestión de cuentas de usuario en `https://automationexercise.com`.

## Descripción del Proyecto

Suite de pruebas BDD (Behavior-Driven Development) usando **Karate DSL** para validar las operaciones CRUD (Create, Read, Update, Delete) en la API de gestión de cuentas de usuarios y la lista de productos. Incluye:

- **27 escenarios de prueba** organizados en 4 feature files
- **Cobertura integral** de happy paths, edge cases y manejo de errores
- **Data-driven testing** con múltiples conjuntos de datos
- **Helpers reutilizables** para generación de datos de prueba

### Endpoints Testeados

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/createAccount` | Crear nueva cuenta de usuario |
| PUT | `/api/updateAccount` | Actualizar datos de cuenta existente |
| DELETE | `/api/deleteAccount` | Eliminar cuenta de usuario |
| GET | `/api/productsList` | Obtener lista de productos disponibles |

---

## Requisitos Previos

### Software Requerido
- **Java Development Kit (JDK)**: version 11 o superior
  ```bash
  java -version  # Verificar instalación
  ```
- **Apache Maven**: version 3.6.0 o superior
  ```bash
  mvn -version   # Verificar instalación
  ```
- **Git** (opcional, para clonar repositorio)

### Verificar Instalación
```bash
java -version
# Output: java version "11.0.x" (or higher)

mvn -version
# Output: Apache Maven 3.x.x
```

---

## Instalación y Configuración

### 1. Clonar o descargar el proyecto
```bash
cd test-karate-k6
cd karate-automation-exercise
```

### 2. Verificar estructura del proyecto
```
karate-automation-exercise/
├── pom.xml                              # Configuración Maven
├── README.md                            # Este archivo
├── src/
│   └── test/
│       ├── java/
│       │   └── com/automation/exercise/
│       │       ├── account/            # Feature files de cuentas
│       │       │   ├── create-account.feature
│       │       │   ├── put-update-account.feature
│       │       │   └── delete-account.feature
│       │       ├── products/           # Feature files de productos
│       │       │   └── list.products.feature
│       │       └── runner/
│       │           ├── AccountRunner.java
│       │           ├── CompleteTestRunner.java
│       │           └── karate-config.js
│       └── resources/
│           └── logback-test.xml        # Configuración de logging
└── target/                              # Resultados de ejecución
    └── karate-reports/
        └── karate-summary.html         # Reporte HTML
```

### 3. Descargar dependencias (opcional)
```bash
mvn clean install
```

---

## Cómo Ejecutar los Tests

### Opción 1: Ejecutar todos los tests (CRUD)
```bash
mvn test -Dtest=CompleteTestRunner
```

**Salida esperada:**
```
[INFO] Building karate-automation-exercise 1.0
[INFO] 
[INFO] --- maven-surefire-plugin:3.0.0:test (default-test) @ karate-automation-exercise ---
[INFO] 
[INFO] Results:
[INFO]
[INFO] Tests run: 27, Failures: 0, Errors: 0, Skipped: 0
[INFO] 
[INFO] BUILD SUCCESS
[INFO] ... time: 25.916 s
```

### Opción 2: Ejecutar solo tests de Account (CRUD)
```bash
mvn test -Dtest=AccountRunner
```

**Salida esperada:**
```
[INFO] Tests run: 23, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

### Opción 3: Ejecutar solo tests de un endpoint específico
```bash
# Solo POST (Create Account)
mvn test -Dtest=AccountRunner -Dkarate.options="src/test/java/com/automation/exercise/account/create-account.feature"

# Solo PUT (Update Account)
mvn test -Dtest=AccountRunner -Dkarate.options="src/test/java/com/automation/exercise/account/put-update-account.feature"

# Solo DELETE (Delete Account)
mvn test -Dtest=AccountRunner -Dkarate.options="src/test/java/com/automation/exercise/account/delete-account.feature"

# Solo Products List
mvn test -Dtest=CompleteTestRunner -Dkarate.options="src/test/java/com/automation/exercise/products/list.products.feature"
```

### Opción 4: Ejecutar solo pruebas con tags específicos
```bash
# Solo tests de happy path
mvn test -Dtest=CompleteTestRunner -Dkarate.options="--tags @happy-path"

# Solo tests de smoke
mvn test -Dtest=CompleteTestRunner -Dkarate.options="--tags @smoke"

# Solo tests críticos
mvn test -Dtest=CompleteTestRunner -Dkarate.options="--tags @critical"

# Solo tests de edge cases
mvn test -Dtest=CompleteTestRunner -Dkarate.options="--tags @edge-case"

# Solo tests de data-validation
mvn test -Dtest=CompleteTestRunner -Dkarate.options="--tags @data-validation"
```

### Opción 5: Ejecutar en modo verbose (para debugging)
```bash
mvn test -Dtest=CompleteTestRunner -X
```

---

## Interpretación de Resultados

### Reporte HTML Interactivo
Después de ejecutar los tests, abrir el reporte en el navegador:
```bash
# En macOS
open target/karate-reports/karate-summary.html

# En Linux
xdg-open target/karate-reports/karate-summary.html

# En Windows
start target/karate-reports/karate-summary.html
```

El reporte muestra:
- Estado de cada escenario (PASSED/FAILED)
- Tiempo de ejecución por escenario
- Gráficos de tendencia
- Detalles de request/response
- Timeline de ejecución

### Salida en Consola
```
---------------------------------------------------------
feature: classpath:com/automation/exercise/runner/../account/create-account.feature
scenarios:  7 | passed:  7 | failed:  0 | time: 4.1234
---------------------------------------------------------

feature: classpath:com/automation/exercise/runner/../account/put-update-account.feature
scenarios:  8 | passed:  8 | failed:  0 | time: 5.6789
---------------------------------------------------------

feature: classpath:com/automation/exercise/runner/../account/delete-account.feature
scenarios:  8 | passed:  8 | failed:  0 | time: 6.2266
---------------------------------------------------------

feature: classpath:com/automation/exercise/runner/../products/list.products.feature
scenarios:  4 | passed:  4 | failed:  0 | time: 3.8901
---------------------------------------------------------

Karate version: 1.4.1
======================================================
elapsed:  28.54 | threads:    1 | thread time: 25.34 
features:     4 | skipped:    0 | efficiency: 0.87
scenarios:   27 | passed:   27 | failed: 0
======================================================

BUILD SUCCESS
```

---

## Descripción de Tests por Endpoint

### POST /api/createAccount - Crear Cuenta (7 escenarios)

| Escenario | Tag | Descripción |
|-----------|-----|-------------|
| CRITERIO-1.1 | @happy-path @smoke @critical | Crear cuenta con datos válidos |
| CRITERIO-1.2 | @happy-path @reproducibility | Crear múltiples cuentas (idempotencia) |
| CRITERIO-1.3 | @edge-case @duplicate-email | Rechazar email duplicado |
| CRITERIO-1.4 | @edge-case @validation-error | Rechazar campos faltantes |
| Data-Driven x3 | @data-validation | Crear cuentas con diferentes nombres |

**Datos de Prueba:**
```
Email: Generado aleatoriamente (UUID)
Password: pass_123
Nombre: Alice Cooper, Bob Wilson, Charlie Brown
Teléfono: +1-555-0100 (REQUERIDO)
```

**Validación:**
- HTTP Status: 200
- Response Code: 201 (éxito)
- Message: "User created!"

---

### PUT /api/updateAccount - Actualizar Cuenta (8 escenarios)

| Escenario | Tag | Descripción |
|-----------|-----|-------------|
| CRITERIO-1.1 | @happy-path @smoke @critical | Actualizar todos los campos |
| CRITERIO-1.2 | @happy-path @partial-update | Actualizar solo firstname |
| CRITERIO-1.3 | @data-integrity @critical | Verificar persistencia de datos |
| CRITERIO-1.4 | @edge-case @auth-error | Rechazar contraseña incorrecta |
| CRITERIO-1.5 | @edge-case @not-found-error | Rechazar cuenta inexistente |
| Data-Driven x3 | @data-validation | Actualizar cuentas con diferentes datos |

**Campos Actualizables:**
- firstname, lastname
- address1, address2
- city, state, zipcode
- country

**Validación:**
- HTTP Status: 200
- Response Code: 200 (éxito)
- Message: "User updated!"

---

### DELETE /api/deleteAccount - Eliminar Cuenta (8 escenarios)

| Escenario | Tag | Descripción |
|-----------|-----|-------------|
| CRITERIO-1.1 | @happy-path @smoke @critical | Eliminar cuenta con credenciales válidas |
| CRITERIO-1.2 | @edge-case @data-removal | Verificar no reutilización de cuenta |
| CRITERIO-1.3 | @edge-case @auth-error | Rechazar contraseña incorrecta |
| CRITERIO-1.4 | @edge-case @not-found-error | Rechazar cuenta inexistente |
| CRITERIO-1.5 | @idempotence @critical | Verificar idempotencia (DELETE dos veces) |
| Data-Driven x3 | @data-validation | Eliminar cuentas con diferentes datos |

**Validación:**
- HTTP Status: 200
- Response Code: 200 (éxito)
- Message: "Account deleted!"
- Posterior: Cuenta no debe poder ser reutilizada

---

### GET /api/productsList - Obtener Lista de Productos (4 escenarios)

| Escenario | Tag | Descripción |
|-----------|-----|-------------|
| CRITERIO-1.1 & 1.3 | @smoke @critical | Validación Integral (Contrato, Datos y Performance) |
| CRITERIO-1.2 | @edge-case | Manejo de Errores HTTP |
| Sub-objetos | @data-validation | Validación Exhaustiva de Estructura |
| Tipos de Datos | @regression | Validación de Tipos Según Especificación |

**Validación:**
- HTTP Status: 200
- Response Code: 200 (éxito)
- Estructura: Catálogo de productos con validación de schema
- Performance: Response time validado contra SLA
- Data Quality: Tipos de datos validados en estructura completa

---

## Configuración Técnica

### karate-config.js
Archivo de configuración global que define:

```javascript
// Variables de entorno
var env = karate.env || 'dev';

// Base URL
var baseUrl = 'https://automationexercise.com';

// Timeouts
var readTimeout = 5000;
var connectTimeout = 5000;

// Helper: Generar email único
function randomEmail() {
  return 'test-' + java.util.UUID.randomUUID().toString() + '@automationexercise.com';
}

// Helper: Datos de creación de cuenta
function testUserData(email) {
  return {
    name: 'Alice Cooper',
    email: email,
    password: 'pass_123',
    title: 'Mr',
    firstname: 'Alice',
    lastname: 'Cooper',
    company: 'Test Company',
    address1: '123 Main Street',
    address2: 'Suite 100',
    country: 'United States',
    state: 'California',
    city: 'Los Angeles',
    zipcode: '90001',
    mobile_number: '+1-555-0100'
  };
}

// Helper: Datos de actualización
function testUserUpdateData() {
  return {
    firstname: 'Jane',
    lastname: 'Smith',
    address1: '456 Oak Avenue',
    city: 'San Francisco',
    state: 'California',
    zipcode: '94102',
    country: 'United States'
  };
}
```

### pom.xml - Dependencias Principales
```xml
<dependencyManagement>
  <dependencies>
    <dependency>
      <groupId>com.intuit.karate</groupId>
      <artifactId>karate-apache</artifactId>
      <version>1.4.1</version>
      <scope>test</scope>
    </dependency>
    <dependency>
      <groupId>com.intuit.karate</groupId>
      <artifactId>karate-junit5</artifactId>
      <version>1.4.1</version>
      <scope>test</scope>
    </dependency>
  </dependencies>
</dependencyManagement>
```

## Métricas de Cobertura

| Aspecto | Cobertura |
|---------|-----------|
| Endpoints | 4/4 (100%) |
| Operaciones CRUD | 4/4 (CREATE, READ, UPDATE, DELETE) |
| Happy Paths | 4/4 (Account Operations + Products List) |
| Edge Cases | 10+ escenarios |
| Error Handling | 7+ escenarios |
| Data-Driven | 9 ejemplos Account + 4 Product Validation |
| **Total Escenarios** | **27** |
