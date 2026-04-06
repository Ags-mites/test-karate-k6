# Requerimiento: Suite de Pruebas API con Karate DSL y Maven

## Metadata

| Campo | Valor |
|-------|-------|
| **Feature** | `karate-api-testing` |
| **Estado** | LISTO PARA SPEC |
| **Fecha** | 2026-03-26 |
| **Prioridad** | Alta |
| **Tipo** | QA / Automatización de API |

---

## 1. Descripción del Requerimiento

Configurar un proyecto de automatización de pruebas de API usando **Karate DSL** sobre **Maven**, targetizando la API pública de `https://automationexercise.com`. El proyecto debe cubrir el ciclo CRUD completo de usuarios: crear, consultar, actualizar y eliminar, ejecutando los escenarios de forma **secuencial** por dependencia de estado.

---

## 2. Stack Tecnológico Requerido

| Herramienta | Versión mínima |
|-------------|----------------|
| Java | 21 |
| Maven | 3.9+ |
| Karate DSL | 1.4.0+ |
| JUnit | 5 (via karate-junit5) |

---

## 3. Estructura de Proyecto Objetivo

```
karate-api-testing/
├── pom.xml
└── src/test/java/
    ├── karate-config.js          # Configuración global (baseUrl, env)
    ├── logback-test.xml          # Configuración de logs
    ├── users/
    │   ├── users.feature         # Escenarios CRUD de usuarios
    │   ├── valid-user-data.json  # Datos de prueba
    │   └── UsersRunner.java      # Runner JUnit 5
    └── common/                   # Utilidades compartidas (vacío, reservado)
```

---

## 4. API Base

| Parámetro | Valor |
|-----------|-------|
| `apiUrl` | `https://automationexercise.com` |
| Protocolo | HTTPS |
| Formato de envío | `application/x-www-form-urlencoded` (form params) |
| Autenticación | Sin token; credenciales por parámetros de formulario |

---

## 5. Escenarios a Cubrir

| Tag | Método HTTP | Endpoint | Descripción |
|-----|-------------|----------|-------------|
| `@create @smoke` | `POST` | `/api/createAccount` | Registra una cuenta nueva |
| `@read @smoke` | `GET` | `/api/getUserDetailByEmail` | Obtiene datos del usuario por email |
| `@update` | `PUT` | `/api/updateAccount` | Actualiza nombre y firstname |
| `@delete @cleanup` | `DELETE` | `/api/deleteAccount` | Elimina la cuenta |

> Los escenarios se ejecutan en orden secuencial (`parallel(1)`) porque tienen dependencia de estado: **Create → Read → Update → Delete**.

---

## 6. Reglas de Negocio

- El orden de ejecución **debe** ser respetado: no se puede leer, actualizar ni eliminar una cuenta inexistente.
- Las credenciales (email/password) deben ser **únicas por ejecución** para evitar conflictos con datos previos. Usar timestamp o UUID en el email.
- La respuesta de cada endpoint debe validar:
  - Código de respuesta HTTP (`responseStatus`)
  - Código interno de la API (`responseCode`)
  - Mensaje de confirmación (`message`)
- Los datos de prueba deben estar externalizados en `valid-user-data.json`.
- El runner debe usar `parallel(1)` para garantizar ejecución secuencial.

---

## 7. Parámetros de Datos de Prueba (`valid-user-data.json`)

Los datos de prueba deben incluir los campos requeridos por `/api/createAccount` y `/api/updateAccount`:

```
name, email, password, title, birth_date, birth_month, birth_year,
firstname, lastname, company, address1, address2, country,
zipcode, state, city, mobile_number
```

---

## 8. Configuración de Entorno (`karate-config.js`)

```javascript
var config = {
  env: env,
  apiUrl: 'https://automationexercise.com'
}
```

- La variable `env` debe permitir selección via `-Dkarate.env=<nombre>` en Maven.
- La `apiUrl` debe ser accesible desde todos los feature files como `karate.config.apiUrl`.

---

## 9. Criterios de Aceptación

- [ ] El proyecto compila correctamente con `mvn test-compile`.
- [ ] Los 4 escenarios ejecutan en orden y sin errores con `mvn test`.
- [ ] Cada escenario valida `responseStatus == 200` y `responseCode` correspondiente.
- [ ] El reporte Karate HTML se genera en `target/karate-reports/`.
- [ ] Los datos sensibles (email/password) se leen desde `valid-user-data.json`, no hardcodeados en el `.feature`.
- [ ] La ejecución con `-Dkarate.options="--tags @smoke"` solo ejecuta los escenarios marcados.

---

## 10. Notas Técnicas

- `karate-config.js` y los `.feature` files deben estar en `src/test/java/` para que Karate los encuentre en el classpath.
- El `pom.xml` debe configurar el `maven-surefire-plugin` para ejecutar runners JUnit 5.
- Incluir `logback-test.xml` para controlar el nivel de log durante ejecución de tests (evitar saturación de consola).
- El directorio `common/` se reserva vacío para futuras utilidades compartidas entre features.
