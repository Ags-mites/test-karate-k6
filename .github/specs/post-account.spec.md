---
id: SPEC-003
status: APPROVED
feature: post-account-create
created: 2026-04-06
updated: 2026-04-06
author: spec-generator
version: "1.0"
related-specs: ["SPEC-004", "SPEC-005"]
---

# Spec: POST Create Account

> **Estado:** `DRAFT` → aprobar con `status: APPROVED` antes de iniciar implementación.
> **Ciclo de vida:** DRAFT → APPROVED → IN_PROGRESS → IMPLEMENTED → DEPRECATED

---

## 1. REQUERIMIENTOS

### Descripción
Prueba automatizada que valida el endpoint POST /api/createAccount de automationexercise.com. Verifica que el servidor crea una nueva cuenta de usuario con los datos proporcionados, retorna código 201, y asegura reproducibilidad mediante email aleatorio para evitar conflictos de datos duplicados.

### Requerimiento de Negocio
El requerimiento original se define en `.github/requirements/post-account.md`:

- **Endpoint:** `POST /api/createAccount`
- **Base URL:** `https://automationexercise.com`
- **Formato de datos:** form-data
- **Objetivo:** Validar que se crea una nueva cuenta con datos válidos y email único.
- **Criterios de Aceptación:**
  - CA1: El endpoint es POST /api/createAccount
  - CA2: Se envían campos obligatorios como form-data (name, email, password, address, etc.)
  - CA3: Respuesta HTTP 201 con responseCode: 201 y mensaje "User created!"
  - CA4: Email aleatorio para reproducibilidad e idempotencia

### Historias de Usuario

#### HU-01: Crear nueva cuenta de usuario

```
Como:        Usuario Nuevo
Quiero:      enviar mis datos de registro al endpoint de creación de cuenta
Para:        obtener acceso a las funciones personalizadas de la plataforma

Prioridad:   Alta
Estimación:  M
Dependencias: Ninguna
Capa:        QA / Karate DSL (test de API, sin cambios en backend/frontend/DB)
```

#### Criterios de Aceptación — HU-01

**Happy Path: Creación exitosa**
```gherkin
CRITERIO-1.1: Crear cuenta con datos válidos y email único
  Dado que:  la API de automationexercise.com está disponible
             Y genero un email único (ej: random-uuid@example.com)
             Y tengo todos los campos obligatorios para registrar una cuenta:
               - name: "John Doe"
               - email: "unique-email@test.com"
               - password: "password123"
               - title: "Mr." (opcional)
               - birth_date: "1990-01-01" (opcional)
               - firstname: "John"
               - lastname: "Doe"
               - company: "ACME Corp" (opcional)
               - address1: "123 Main St"
               - address2: "Apt 4B" (opcional)
               - country: "United States"
               - state: "California"
               - city: "Los Angeles"
               - zipcode: "90001"
               - mobile_number: "+1-555-0123"
  Cuando:    realizo una petición POST a /api/createAccount
             Con todos los parámetros en form-data
             Y envío el header Content-Type: application/x-www-form-urlencoded
  Entonces:  recibo código HTTP 201 Created en el status code
             Y el campo responseCode en el cuerpo es 201
             Y el campo message contiene "User created!"
             Y el tiempo de respuesta es menor a 1000ms
             Y la cuenta se crea en la base de datos del servidor
```

**Happy Path: Reproducibilidad con email aleatorio**
```gherkin
CRITERIO-1.2: Generar email aleatorio para idempotencia de pruebas
  Dado que:  la API de automationexercise.com está disponible
             Y cada ejecución del test genera un email único (ej: usando UUID o timestamp)
  Cuando:    ejecuto el test múltiples veces con emails diferentes
  Entonces:  cada ejecución retorna HTTP 201
             Y no hay conflictos por email duplicado
             Y cada cuenta creada se registra exitosamente en el servidor
             Y el test es totalmente reproducible e idempotente
```

**Edge Case: Email única requerida**
```gherkin
CRITERIO-1.3: Rechazar cuenta cuando email ya existe
  Etiqueta:  @duplicate-email
  Dado que:  ya existe una cuenta registrada con email "existing@test.com"
  Cuando:    intento crear otra cuenta con el mismo email "existing@test.com"
  Entonces:  recibo código HTTP 200 o 400 (según comportamiento del API)
             Y el responseCode indica error (ej: 400, "User already exist!") 
             Y la segunda cuenta NO se crea
```

**Edge Case: Validación de campos requeridos**
```gherkin
CRITERIO-1.4: Rechazar cuando faltan campos obligatorios
  Etiqueta:  @validation-error
  Dado que:  la API de automationexercise.com está disponible
  Cuando:    intento crear una cuenta sin enviar el campo "email"
  Entonces:  recibo código HTTP 400
             Y el responseCode es 400
             Y el mensaje de error debe indicar qué campo falta
```

### Reglas de Negocio
1. **Email único requerido**: No se puede crear dos cuentas con el mismo email.
2. **Generación de email aleatorio**: El test debe generar un email único en cada ejecución (usar UUID, timestamp o número aleatorio).
3. **Campos obligatorios**: name, email, password, address1, country, state, city, zipcode son obligatorios.
4. **Formato form-data**: Los parámetros se envían como `application/x-www-form-urlencoded`, no como JSON body.
5. **HTTP 201 Created**: El endpoint debe retornar 201 como status code HTTP (no 200).
6. **ResponseCode en cuerpo**: El JSON debe incluir `responseCode: 201` y `message: "User created!"`.
7. **Performance**: El servidor debe responder en menos de 1000ms.
8. **Reproducibilidad**: El test debe ser idempotente (ejecutable múltiples veces sin fallos por datos duplicados).

---

## 2. DISEÑO

### Modelos de Datos

#### Estructura de respuesta esperada

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `responseCode` | integer | sí | === 201 | Código de respuesta (201 Created) |
| `message` | string | sí | contiene "User created!" | Mensaje de confirmación |

#### Estructura de request (form-data)

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `name` | string | sí | max 255 chars | Nombre completo del usuario |
| `email` | string | sí | email válido, único | Email único del usuario |
| `password` | string | sí | min 6 chars | Contraseña en texto plano (HTTPS required) |
| `title` | string | no | "Mr.", "Mrs.", "Miss", "Dr." | Título de cortesía |
| `birth_date` | string | no | YYYY-MM-DD | Fecha de nacimiento |
| `firstname` | string | no | max 100 chars | Primer nombre |
| `lastname` | string | no | max 100 chars | Apellido |
| `company` | string | no | max 255 chars | Empresa/Compañía |
| `address1` | string | sí | max 255 chars | Dirección principal |
| `address2` | string | no | max 255 chars | Dirección secundaria/Apartamento |
| `country` | string | sí | país válido | País de residencia |
| `state` | string | sí | max 100 chars | Estado/Provincia |
| `city` | string | sí | max 100 chars | Ciudad |
| `zipcode` | string | sí | max 10 chars | Código postal |
| `mobile_number` | string | no | formato +1-XXX-XXXX | Número de teléfono móvil |

#### Ejemplos de respuestas esperadas

**Creación exitosa (201):**
```json
{
  "responseCode": 201,
  "message": "User created!"
}
```

**Email duplicado (400):**
```json
{
  "responseCode": 400,
  "message": "User already exist!"
}
```

**Campo obligatorio faltante (400):**
```json
{
  "responseCode": 400,
  "message": "Email, password, firstname, lastname, address1, address2, city, state, zipcode, country, mobile_number are all required!"
}
```

### API Endpoints

#### POST /api/createAccount
- **Descripción**: Crea una nueva cuenta de usuario con datos de registro.
- **Base URL**: `https://automationexercise.com`
- **Auth requerida**: No
- **Request Content-Type**: `application/x-www-form-urlencoded`

- **Request Body (form-data):**
  ```
  name=John Doe&email=unique-email@test.com&password=password123&firstname=John&lastname=Doe&address1=123 Main St&city=Los Angeles&state=California&zipcode=90001&country=United States&mobile_number=+1-555-0123
  ```

- **Response 201 (Created — Success):**
  ```json
  {
    "responseCode": 201,
    "message": "User created!"
  }
  ```
  - Validaciones:
    - Status code HTTP es exactamente 201.
    - Campo `responseCode` es exactamente 201.
    - Campo `message` contiene "User created!".
    - La cuenta se crea en la base de datos del servidor.
    - Email único verificado en BD.
    - Tiempo de respuesta < 1000ms.

- **Response 400 (Bad Request — Duplicate email):**
  ```json
  {
    "responseCode": 400,
    "message": "User already exist!"
  }
  ```
  - Validaciones:
    - Status code HTTP es 400.
    - Campo `responseCode` es 400.
    - No se crea la segunda cuenta.

- **Response 400 (Bad Request — Missing required fields):**
  ```json
  {
    "responseCode": 400,
    "message": "Email, password, firstname, lastname, address1, address2, city, state, zipcode, country, mobile_number are all required!"
  }
  ```
  - Validaciones:
    - Status code HTTP es 400.
    - Mensaje de error describe qué campos faltan.

### Arquitectura y Dependencias
- **No requiere cambios en backend**: El endpoint ya existe en automationexercise.com.
- **Dependencias del proyecto Karate**:
  - POM.xml debe incluir: `com.intuit.karate:karate-junit5`, `io.rest-assured:rest-assured`
  - Configuración en `karate-config.js`:
    - Base URL configurable
    - Función para generar email único (usar UUID o timestamp)
  - Helper para generación de datos:
    - Función `randomEmail()` → retorna "test-" + UUID + "@automationexercise.com"
    - Función `testUserData(email)` → retorna objeto completo con datos válidos

### Notas de Implementación
> **Considerar en Karate DSL:**
> 1. **Generación de email único**: Implementar helper en Karate que genere UUID o use timestamp.
>    ```javascript
>    * def randomEmail = java.util.UUID.randomUUID().toString() + '@test.com'
>    ```
> 2. **Form-data encoding**: Usar `form field` en Karate, no JSON body.
> 3. **Respuesta 201 vs 200**: Validar explícitamente que el status HTTP sea 201, no 200.
> 4. **Data cleanup**: Aunque el test genera email único, considerar cleanup opcional (usando DELETE en SPEC-005).
> 5. **Password en plaintext**: La API requiere password sin encoding en form-data. En entorno de prueba es aceptable; en producción, usar HTTPS obligatoriamente.

---

## 3. LISTA DE TAREAS

### Implementación Karate (Test Engineer / QA Agent)

#### Feature File
- [ ] Crear archivo `account/post-create-account.feature` en `KARATE_FEATURES`
- [ ] Implementar escenario CRITERIO-1.1: Creación exitosa con datos válidos
- [ ] Implementar escenario CRITERIO-1.2: Reproducibilidad con email aleatorio
- [ ] Implementar escenario CRITERIO-1.3: Rechazar email duplicado
- [ ] Implementar escenario CRITERIO-1.4: Validación de campos requeridos
- [ ] Usar tags: `@happy-path`, `@reproducibility`, `@duplicate-email`, `@validation-error`
- [ ] Usar Background para base URL y headers comunes
- [ ] Usar form field syntax (url-encoded), no JSON body
- [ ] Implementar helper para generar email único

#### Configuración Karate
- [ ] Agregar función en `karate-config.js` para generar email aleatorio
- [ ] Agregar función en `karate-config.js` para construir data de usuario válida
- [ ] Validar timeouts configurables para creación de cuenta

#### Test Runner
- [ ] Actualizar `AccountRunner.java` (o crear si no existe) para ejecutar account feature files
- [ ] Incluir tag filters: `@happy-path`, `@reproducibility`
- [ ] Generar reporte HTML

### QA (Quality Assurance)

#### Estrategia de Testing
- [ ] Ejecutar skill `/gherkin-case-generator` para generar escenarios detallados
- [ ] Ejecutar skill `/risk-identifier` para clasificar riesgos
- [ ] Identificar datos sensibles (email, password storage)

#### Cobertura y Validation
- [ ] Revisar cobertura: happy path, duplicate email, missing fields
- [ ] Validar que todos los criterios CA1-CA4 están cubiertos
- [ ] Validar email unique constraint

### Finalización
- [ ] Revisar y aprobar spec: cambiar `status` a `APPROVED`
