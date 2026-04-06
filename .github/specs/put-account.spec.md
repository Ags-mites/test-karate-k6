---
id: SPEC-004
status: APPROVED
feature: put-account-update
created: 2026-04-06
updated: 2026-04-06
author: spec-generator
version: "1.0"
related-specs: ["SPEC-003", "SPEC-005"]
---

# Spec: PUT Update Account

> **Estado:** `DRAFT` → aprobar con `status: APPROVED` antes de iniciar implementación.
> **Ciclo de vida:** DRAFT → APPROVED → IN_PROGRESS → IMPLEMENTED → DEPRECATED

---

## 1. REQUERIMIENTOS

### Descripción
Prueba automatizada que valida el endpoint PUT /api/updateAccount de automationexercise.com. Verifica que el servidor actualiza correctamente los datos de una cuenta existente, retorna código 200, y asegura data integrity mediante validación de cambios en la base de datos del servidor.

### Requerimiento de Negocio
El requerimiento original se define en `.github/requirements/put-account.md`:

- **Endpoint:** `PUT /api/updateAccount`
- **Base URL:** `https://automationexercise.com`
- **Formato de datos:** form-data
- **Objetivo:** Validar que se actualizan datos personales de una cuenta existente.
- **Criterios de Aceptación:**
  - CA1: El endpoint es PUT /api/updateAccount
  - CA2: Requiere email y password para identificar cuenta + campos a modificar
  - CA3: Respuesta HTTP 200 con responseCode: 200 y mensaje "User updated!"
  - CA4: Data Integrity: cambios reflejados en BD (validable con GET posterior)

### Historias de Usuario

#### HU-01: Actualizar datos personales de cuenta

```
Como:        Usuario Registrado
Quiero:      realizar una petición PUT al endpoint de actualización
Para:        modificar mis datos personales y asegurar que mi información esté siempre al día

Prioridad:   Alta
Estimación:  M
Dependencias: SPEC-003 (HU-01: Crear cuenta primero)
Capa:        QA / Karate DSL (test de API, sin cambios en backend/frontend/DB)
```

#### Criterios de Aceptación — HU-01

**Happy Path: Actualización exitosa**
```gherkin
CRITERIO-1.1: Actualizar datos personales de una cuenta existente
  Dado que:  existe una cuenta registrada con email "user@test.com" y password "password123"
             Y deseo actualizar los siguientes campos:
               - firstname: "Jane"
               - lastname: "Smith"
               - address1: "456 Oak Ave"
               - city: "San Francisco"
               - state: "California"
               - zipcode: "94102"
  Cuando:    realizo una petición PUT a /api/updateAccount
             Con parámetros de autenticación (email, password)
             Y con los campos a modificar en form-data
             Y envío el header Content-Type: application/x-www-form-urlencoded
  Entonces:  recibo código HTTP 200 OK en el status code
             Y el campo responseCode en el cuerpo es 200
             Y el campo message contiene "User updated!"
             Y el tiempo de respuesta es menor a 1000ms
             Y los cambios se reflejan inmediatamente en la base de datos del servidor
```

**Happy Path: Actualización parcial**
```gherkin
CRITERIO-1.2: Actualizar solo algunos campos (actualizaciones parciales)
  Dado que:  existe una cuenta registrada con múltiples campos
  Cuando:    realizo un PUT con solo actualizar firstname = "Robert"
             Y otros campos no se envían en el request
  Entonces:  recibo HTTP 200
             Y solo firstname se actualiza
             Y otros campos permanecen sin cambios
             Y la actualización es válida (partial update)
```

**Data Integrity: Validar cambios en BD**
```gherkin
CRITERIO-1.3: Asegurar que cambios persisten en la base de datos
  Dado que:  realicé un PUT exitoso (CRITERIO-1.1)
             Y actualicé firstname a "Jane"
  Cuando:    realizo un GET posterior a /api/userAccountDetails
             Con los mismo email y password para recuperar la cuenta
  Entonces:  el campo firstname retornado es "Jane"
             Y los cambios persisten en la BD
             Y no hay inconsistencias entre PUT y GET
```

**Edge Case: Credenciales incorrectas**
```gherkin
CRITERIO-1.4: Rechazar actualización con credenciales inválidas
  Etiqueta:  @auth-error
  Dado que:  existe una cuenta con email "user@test.com"
  Cuando:    intento hacer un PUT con password incorrecto
  Entonces:  recibo código HTTP 401 o 400
             Y el responseCode indica error de autenticación
             Y la cuenta NO se actualiza
```

**Edge Case: Cuenta no existe**
```gherkin
CRITERIO-1.5: Rechazar actualización de cuenta inexistente
  Etiqueta:  @not-found-error
  Dado que:  un email "nonexistent@test.com" no existe en la BD
  Cuando:    intento hacer un PUT con ese email
  Entonces:  recibo código HTTP 404 o 400
             Y el responseCode indica error (ej: "User not found!")
```

### Reglas de Negocio
1. **Autenticación requerida**: Email y password son obligatorios para identificar la cuenta a actualizar.
2. **Actualización parcial permitida**: Solo los campos que se envían se actualizan; otros se mantienen sin cambios.
3. **Formato form-data**: Los parámetros se envían como `application/x-www-form-urlencoded`, no como JSON body.
4. **HTTP 200**: El endpoint retorna 200 OK como status code HTTP.
5. **Persistence inmediata**: Los cambios deben reflejarse en la BD inmediatamente (validable con GET posterior).
6. **Data Integrity**: Los campos actualizados no deben corromper otros datos o causar inconsistencias.
7. **Performance**: El servidor debe responder en menos de 1000ms.
8. **Email único**: Aunque se actualicen otros campos, el email debe seguir siendo único (no permitir cambiar a un email ya registrado).

---

## 2. DISEÑO

### Modelos de Datos

#### Estructura de respuesta esperada

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `responseCode` | integer | sí | === 200 | Código de respuesta (200 OK) |
| `message` | string | sí | contiene "User updated!" | Mensaje de confirmación |

#### Estructura de request (form-data)

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `email` | string | sí | email válido | Email de la cuenta a actualizar (identificador) |
| `password` | string | sí | min 6 chars | Contraseña para autenticación |
| `firstname` | string | no | max 100 chars | Actualizar primer nombre |
| `lastname` | string | no | max 100 chars | Actualizar apellido |
| `title` | string | no | "Mr.", "Mrs.", etc. | Actualizar título |
| `address1` | string | no | max 255 chars | Actualizar dirección principal |
| `address2` | string | no | max 255 chars | Actualizar dirección secundaria |
| `city` | string | no | max 100 chars | Actualizar ciudad |
| `state` | string | no | max 100 chars | Actualizar estado |
| `zipcode` | string | no | max 10 chars | Actualizar código postal |
| `country` | string | no | país válido | Actualizar país |
| `mobile_number` | string | no | formato +1-XXX-XXXX | Actualizar teléfono móvil |
| `company` | string | no | max 255 chars | Actualizar empresa |

#### Ejemplos de respuestas esperadas

**Actualización exitosa (200):**
```json
{
  "responseCode": 200,
  "message": "User updated!"
}
```

**Credenciales incorrectas (401):**
```json
{
  "responseCode": 401,
  "message": "Unauthorized"
}
```

**Cuenta no existe (404):**
```json
{
  "responseCode": 404,
  "message": "User not found!"
}
```

### API Endpoints

#### PUT /api/updateAccount
- **Descripción**: Actualiza datos personales de una cuenta existente.
- **Base URL**: `https://automationexercise.com`
- **Auth requerida**: Sí (email + password en form-data)
- **Request Content-Type**: `application/x-www-form-urlencoded`

- **Request Body (form-data):**
  ```
  email=user@test.com&password=password123&firstname=Jane&lastname=Smith&address1=456 Oak Ave&city=San Francisco&state=California&zipcode=94102
  ```

- **Response 200 (OK — Success):**
  ```json
  {
    "responseCode": 200,
    "message": "User updated!"
  }
  ```
  - Validaciones:
    - Status code HTTP es exactamente 200.
    - Campo `responseCode` es 200.
    - Campo `message` contiene "User updated!".
    - Los cambios se reflejan en la BD inmediatamente.
    - Tiempo de respuesta < 1000ms.

- **Response 401 (Unauthorized — Invalid credentials):**
  ```json
  {
    "responseCode": 401,
    "message": "Unauthorized"
  }
  ```
  - Validaciones:
    - Status code HTTP es 401.
    - Campo `responseCode` es 401.
    - La cuenta NO se actualiza.

- **Response 404 (Not Found — Account doesn't exist):**
  ```json
  {
    "responseCode": 404,
    "message": "User not found!"
  }
  ```
  - Validaciones:
    - Status code HTTP es 404.
    - Mensaje indica que la cuenta no existe.

### Comparativa: POST (Create) vs PUT (Update)

| Aspecto | POST /api/createAccount | PUT /api/updateAccount |
|---------|------------------------|----------------------|
| **Propósito** | Crear nueva cuenta | Actualizar cuenta existente |
| **Status HTTP** | 201 Created | 200 OK |
| **ResponseCode** | 201 | 200 |
| **Auth requerida** | No | Sí (email + password) |
| **Campos obligatorios** | Todos iniciales | Solo email + password |
| **Campos opcionales** | Varios | Todos menos email/password |
| **Respuesta** | Confirmación + datos | Solo confirmación |
| **Parámetro email** | Campo único a crear | Identificador de autenticación |

### Arquitectura y Dependencias
- **No requiere cambios en backend**: El endpoint ya existe en automationexercise.com.
- **Dependencias del proyecto Karate**:
  - POM.xml debe incluir: `com.intuit.karate:karate-junit5`, `io.rest-assured:rest-assured`
  - Configuración en `karate-config.js`: base URL configurable
  - Helper para datos:
    - Reutilizar función `randomEmail()` de SPEC-003
    - Crear función `randomUserUpdate()` que retorna objeto con campos a actualizar

### Notas de Implementación
> **Considerar en Karate DSL:**
> 1. **Dependencia de SPEC-003**: El test PUT debe ejecutarse DESPUÉS de que POST cree la cuenta (o incluso en el mismo feature file con Background compartido).
> 2. **Parámetros de autenticación**: Email y password son obligatorios en TODOS los PUTs, incluso si no se modifican.
> 3. **Data Integrity checking**: Implementar step adicional que hace GET /api/userAccountDetails para validar cambios (CRITERIO-1.3).
> 4. **Partial updates**: Karake permite omitir campos en form-data; validar que campos no enviados no se modifican.
> 5. **Email uniqueness**: Si se envía un nuevo email en PUT, verificar que no existe ya en la BD; caso contrario, rechazar con 400.

---

## 3. LISTA DE TAREAS

### Implementación Karate (Test Engineer / QA Agent)

#### Feature File
- [ ] Crear o extender archivo `account/put-update-account.feature` en `KARATE_FEATURES`
- [ ] Implementar escenario CRITERIO-1.1: Actualización exitosa de datos
- [ ] Implementar escenario CRITERIO-1.2: Actualización parcial (algunos campos)
- [ ] Implementar escenario CRITERIO-1.3: Data integrity con GET posterior
- [ ] Implementar escenario CRITERIO-1.4: Credenciales incorrectas
- [ ] Implementar escenario CRITERIO-1.5: Cuenta no existe
- [ ] Usar tags: `@happy-path`, `@data-integrity`, `@auth-error`, `@not-found-error`
- [ ] Usar Background que reutilice datos de POST (o crear cuenta en setup)
- [ ] Usar form field syntax (url-encoded), no JSON body

#### Test Runner
- [ ] Actualizar `AccountRunner.java` para ejecutar both POST y PUT feature files en orden
- [ ] Asegurar que POST/create se ejecuta antes de PUT/update
- [ ] Incluir tag filters: `@happy-path`, `@data-integrity`
- [ ] Generar reporte HTML consolidado

#### Validación de Data Integrity
- [ ] Implementar step para hacer GET posterior y validar cambios
- [ ] Comparar valores retornados en GET con los enviados en PUT
- [ ] Registrar deltas de cambio en reporte

### QA (Quality Assurance)

#### Estrategia de Testing
- [ ] Ejecutar skill `/gherkin-case-generator` para generar escenarios detallados
- [ ] Ejecutar skill `/risk-identifier` para clasificar riesgos (auth, data consistency)
- [ ] Identificar datos sensibles (password, email)
- [ ] Definir estrategia de password handling en tests

#### Cobertura y Validation
- [ ] Revisar cobertura: happy path, partial update, auth error, not found
- [ ] Validar que todos los criterios CA1-CA4 están cubiertos
- [ ] Validar data integrity con GET posterior

### Finalización
- [ ] Revisar y aprobar spec: cambiar `status` a `APPROVED`
