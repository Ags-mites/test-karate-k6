---
id: SPEC-005
status: APPROVED
feature: delete-account
created: 2026-04-06
updated: 2026-04-06
author: spec-generator
version: "1.0"
related-specs: ["SPEC-003", "SPEC-004"]
---

# Spec: DELETE Account

> **Estado:** `DRAFT` → aprobar con `status: APPROVED` antes de iniciar implementación.
> **Ciclo de vida:** DRAFT → APPROVED → IN_PROGRESS → IMPLEMENTED → DEPRECATED

---

## 1. REQUERIMIENTOS

### Descripción
Prueba automatizada que valida el endpoint DELETE /api/deleteAccount de automationexercise.com. Verifica que el servidor elimina correctamente una cuenta existente, retorna código 200, y asegura que los datos del usuario se borran permanentemente de la base de datos (cumplimiento de políticas de privacidad).

### Requerimiento de Negocio
El requerimiento original se define en `.github/requirements/delete-account.md`:

- **Endpoint:** `DELETE /api/deleteAccount`
- **Base URL:** `https://automationexercise.com`
- **Formato de datos:** form-data
- **Objetivo:** Validar que se elimina una cuenta y sus datos asociados.
- **Criterios de Aceptación:**
  - CA1: El endpoint es DELETE /api/deleteAccount
  - CA2: Requiere email y password para autorizar la eliminación
  - CA3: Respuesta HTTP 200 con responseCode: 200 y mensaje "Account deleted!"

### Historias de Usuario

#### HU-01: Eliminar cuenta de usuario

```
Como:        Administrador de Datos
Quiero:      eliminar la cuenta creada durante las pruebas
Para:        mantener el sistema limpio y cumplir con las políticas de privacidad de datos

Prioridad:   Media
Estimación:  S
Dependencias: SPEC-003 (HU-01: Crear cuenta primero) o SPEC-004 (Actualizar)
Capa:        QA / Karate DSL (test de API, sin cambios en backend/frontend/DB)
```

#### Criterios de Aceptación — HU-01

**Happy Path: Eliminación exitosa**
```gherkin
CRITERIO-1.1: Eliminar cuenta existente con credenciales válidas
  Dado que:  existe una cuenta registrada con email "user@test.com" y password "password123"
  Cuando:    realizo una petición DELETE a /api/deleteAccount
             Con parámetros email="user@test.com" y password="password123" en form-data
             Y envío el header Content-Type: application/x-www-form-urlencoded
  Entonces:  recibo código HTTP 200 OK en el status code
             Y el campo responseCode en el cuerpo es 200
             Y el campo message contiene "Account deleted!"
             Y el tiempo de respuesta es menor a 1000ms
             Y la cuenta se elimina de la base de datos del servidor
```

**Data Cleanup: Validar eliminación permanente**
```gherkin
CRITERIO-1.2: Asegurar que la cuenta no puede ser reutilizada después de eliminar
  Dado que:  realicé una DELETE exitosa (CRITERIO-1.1)
             Y eliminé account con email "user@test.com"
  Cuando:    intento iniciar sesión con el mismo email y password
             O intento hacer un GET a /api/userAccountDetails con esas credenciales
  Entonces:  recibo código HTTP 401 o 404
             Y el mensaje indica que la cuenta no existe
             Y la eliminación es permanente e irreversible
             Y los datos del usuario se borraron completamente de la BD
```

**Edge Case: Credenciales incorrectas**
```gherkin
CRITERIO-1.3: Rechazar eliminación con credenciales inválidas
  Etiqueta:  @auth-error
  Dado que:  existe una cuenta con email "user@test.com"
  Cuando:    intento hacer un DELETE con password incorrecto
  Entonces:  recibo código HTTP 401 o 400
             Y el responseCode indica error de autenticación
             Y la cuenta NO se elimina
             Y los datos del usuario permanecen intactos en la BD
```

**Edge Case: Cuenta no existe**
```gherkin
CRITERIO-1.4: Rechazar eliminación de cuenta inexistente
  Etiqueta:  @not-found-error
  Dado que:  un email "nonexistent@test.com" no existe en la BD
  Cuando:    intento hacer un DELETE con ese email
  Entonces:  recibo código HTTP 404 o 400
             Y el responseCode indica error (ej: "User not found!")
             Y no hay cambios en la BD
```

**Edge Case: Idempotencia de eliminación**
```gherkin
CRITERIO-1.5: Manejar segundo intento de eliminación de la misma cuenta
  Etiqueta:  @idempotence-error
  Dado que:  realicé una DELETE exitosa
             Y la cuenta ya no existe
  Cuando:    intento hacer otro DELETE con el mismo email y password
  Entonces:  recibo código HTTP 404 o 400
             Y el responseCode indica error (ej: "User not found!")
             Y el sistema es consistente (no hay fallos internos)
```

### Reglas de Negocio
1. **Autenticación requerida**: Email y password son obligatorios para autorizar la eliminación.
2. **Eliminación permanente e irreversible**: Los datos del usuario se borran completamente de la BD; no hay soft delete ni papelera de reciclaje.
3. **Formato form-data**: Los parámetros se envían como `application/x-www-form-urlencoded`, no como JSON body.
4. **HTTP 200**: El endpoint retorna 200 OK como status code HTTP.
5. **Cumplimiento de privacidad**: La eliminación de la cuenta implica borrado de todos los datos personales (nombre, email, dirección, etc.) según GDPR/políticas locales.
6. **No reutilizable después**: El email y credenciales asociadas no pueden usarse para login o acceso después de eliminar.
7. **Performance**: El servidor debe responder en menos de 1000ms.
8. **Auditoría**: (Opcional) Se recomienda registrar en logs de auditoría quién eliminó qué cuenta y cuándo.

---

## 2. DISEÑO

### Modelos de Datos

#### Estructura de respuesta esperada

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `responseCode` | integer | sí | === 200 | Código de respuesta (200 OK) |
| `message` | string | sí | contiene "Account deleted!" | Confirmación de eliminación |

#### Estructura de request (form-data)

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `email` | string | sí | email válido | Email de la cuenta a eliminar (identificador) |
| `password` | string | sí | min 6 chars | Contraseña para autenticación |

#### Ejemplos de respuestas esperadas

**Eliminación exitosa (200):**
```json
{
  "responseCode": 200,
  "message": "Account deleted!"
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

#### DELETE /api/deleteAccount
- **Descripción**: Elimina una cuenta de usuario y todos sus datos asociados.
- **Base URL**: `https://automationexercise.com`
- **Auth requerida**: Sí (email + password en form-data)
- **Request Content-Type**: `application/x-www-form-urlencoded`

- **Request Body (form-data):**
  ```
  email=user@test.com&password=password123
  ```

- **Response 200 (OK — Success):**
  ```json
  {
    "responseCode": 200,
    "message": "Account deleted!"
  }
  ```
  - Validaciones:
    - Status code HTTP es exactamente 200.
    - Campo `responseCode` es 200.
    - Campo `message` contiene "Account deleted!".
    - La cuenta se elimina de la BD inmediatamente.
    - El email ya NO puede ser reutilizado (no existe en BD).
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
    - Credenciales son inválidas (password incorrecto).
    - La cuenta NO se elimina.

- **Response 404 (Not Found — Account doesn't exist):**
  ```json
  {
    "responseCode": 404,
    "message": "User not found!"
  }
  ```
  - Validaciones:
    - Status code HTTP es 404.
    - La cuenta no existe en la BD.
    - Podría ocurrir si ya fue eliminada (idempotencia).

### CRUD Account Lifecycle

| Operación | Endpoint | Status | Spec | Propósito |
|-----------|----------|--------|------|-----------|
| **Create** | POST /api/createAccount | 201 | SPEC-003 | Crear nueva cuenta |
| **Read** | GET /api/userAccountDetails | 200 | (N/A) | Recuperar datos de cuenta |
| **Update** | PUT /api/updateAccount | 200 | SPEC-004 | Actualizar campos |
| **Delete** | DELETE /api/deleteAccount | 200 | SPEC-005 | Eliminar cuenta permanentemente |

### Arquitectura y Dependencias
- **No requiere cambios en backend**: El endpoint ya existe en automationexercise.com.
- **Dependencias del proyecto Karate**:
  - POM.xml debe incluir: `com.intuit.karate:karate-junit5`, `io.rest-assured:rest-assured`
  - Configuración en `karate-config.js`: base URL configurable
  - Helper reutilizable para generación de datos (usar mismo de SPEC-003)

### Notas de Implementación
> **Considerar en Karate DSL:**
> 1. **Cleanup de datos de prueba**: Este endpoint es ideal para cleanup de datos creados en SPEC-003. Orden de ejecución recomendado: POST → PUT (opcional) → DELETE.
> 2. **Cleanup automático**: Implementar hook de `After` en el feature file que elimine automáticamente la cuenta después de cada escenario (si los tests la crean).
> 3. **Data cleanup en teardown**: Usar tags `@teardown` para marcar tests que necesitan cleanup automático.
> 4. **Validación de no-reutilización**: En CRITERIO-1.2, intentar login con GET /api/userAccountDetails para confirmar que la cuenta fue borrada.
> 5. **Manejo de errores sin bloqueo**: Si un test de cleanup falla, usar `@error-handling` para no bloquear la suite (aunque la mayoría de otros tests deban bloquear en error).

---

## 3. LISTA DE TAREAS

### Implementación Karate (Test Engineer / QA Agent)

#### Feature File
- [ ] Crear o extender archivo `account/delete-account.feature` en `KARATE_FEATURES`
- [ ] Implementar escenario CRITERIO-1.1: Eliminación exitosa
- [ ] Implementar escenario CRITERIO-1.2: Validar no-reutilización post-delete
- [ ] Implementar escenario CRITERIO-1.3: Credenciales incorrectas
- [ ] Implementar escenario CRITERIO-1.4: Cuenta no existe
- [ ] Implementar escenario CRITERIO-1.5: Idempotencia (segundo DELETE)
- [ ] Usar tags: `@happy-path`, `@data-cleanup`, `@auth-error`, `@not-found-error`, `@idempotence`
- [ ] Implementar cleanup automático en `After` hook (eliminar cuenta creada en test)
- [ ] Usar form field syntax (url-encoded), no JSON body

#### Test Runner
- [ ] Actualizar `AccountRunner.java` para ejecutar POST → PUT (opcional) → DELETE en orden
- [ ] Asegurar ejecución secuencial: POST, then PUT (if needed), then DELETE
- [ ] Incluir tag filters: `@happy-path`, `@data-cleanup`
- [ ] Generar reporte HTML consolidado
- [ ] Log de qué cuentas fueron eliminadas (auditoría)

#### Validación de Data Cleanup
- [ ] Implementar step para validar que GET posterior falla (CRITERIO-1.2)
- [ ] Intentar reutilizar email después de DELETE (debe fallar)
- [ ] Confirmar que datos fueron borrados de la BD

#### Configuración Karate
- [ ] Configura `karate-config.js` para manejo de cleanup
- [ ] Documentar estrategia de teardown automático

### QA (Quality Assurance)

#### Estrategia de Testing
- [ ] Ejecutar skill `/gherkin-case-generator` para generar escenarios detallados
- [ ] Ejecutar skill `/risk-identifier` para clasificar riesgos (data deletion, irreversibility)
- [ ] Identificar criticidad: eliminación es operación PELIGROSA, requiere validación exhaustiva
- [ ] Definir estrategia de "undo" o recuperación (en caso de accidentes)

#### Cobertura y Validation
- [ ] Revisar cobertura: happy path, auth error, not found, idempotence
- [ ] Validar que todos los criterios CA1-CA3 están cubiertos
- [ ] Validar que datos se borran realmente (no solo soft delete)
- [ ] Validar que email no puede ser reutilizado post-delete

#### Compliance y Auditoría
- [ ] Validar cumplimiento de políticas de privacidad (GDPR, etc.)
- [ ] Verificar que se registra auditoría de eliminaciones
- [ ] Revisa si hay período de retención legal antes de borrar

### Finalización
- [ ] Revisar y aprobar spec: cambiar `status` a `APPROVED`
