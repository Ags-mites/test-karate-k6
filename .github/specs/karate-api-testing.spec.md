---
id: SPEC-001
status: IMPLEMENTED
feature: karate-api-testing
created: 2026-03-26
updated: 2026-03-26
author: spec-generator
version: "1.0"
related-specs: []
---

# Spec: Suite de Pruebas API con Karate DSL y Maven

> **Estado:** `APPROVED` ✓ Listo para implementación/QA.
> **Ciclo de vida:** DRAFT → APPROVED → IN_PROGRESS → IMPLEMENTED → DEPRECATED

---

## 1. REQUERIMIENTOS

### Descripción

Configurar un **proyecto independiente de automatización de pruebas** usando **Karate DSL** sobre **Maven**, targetizando la API pública de `https://automationexercise.com`. El proyecto debe cubrir el ciclo CRUD completo de usuarios (Create, Read, Update, Delete) con **ejecución secuencial** respetando dependencias de estado.

### Requerimiento de Negocio

La suite de pruebas debe:
- Testear el flujo completo de gestión de cuentas de usuarios en la API pública
- Automatizar 4 escenarios CRUD en orden: crear cuenta → obtener datos → actualizar → eliminar
- Generar datos únicos por ejecución (timestamps/UUID) para evitar colisiones
- Validar responses HTTP + códigos internos de la API + mensajes
- Generar reportes HTML automáticos tras cada ejecución
- Soportar ejecución con tags (smoke, cleanup) para filtrar escenarios
- Estar documentada en `.feature` files legibles para QA y devs

---

### Historias de Usuario

#### HU-01: Configurar el proyecto Karate con Maven y estructura base

```
Como:        Ingeniero QA
Quiero:      Un proyecto Maven listo con Karate DSL, JUnit 5 y dependencias
Para:        Ejecutar pruebas automatizadas de API con `mvn test`

Prioridad:   Alta
Estimación:  S
Dependencias: Ninguna
Capa:        QA / Automatización
```

#### Criterios de Aceptación — HU-01

**Happy Path**
```gherkin
CRITERIO-1.1: El proyecto compila correctamente
  Dado que:  Se clona o crea el proyecto karate-api-testing
  Cuando:    Se ejecuta `mvn test-compile`
  Entonces:  La compilación finaliza exitosamente sin errors o warnings críticos
```

**Happy Path**
```gherkin
CRITERIO-1.2: La estructura de directorios está completa
  Dado que:  El proyecto está compilado
  Cuando:    Se inspecciona src/test/java/
  Entonces:  Existen karate-config.js, logback-test.xml, users/, common/ y UsersRunner.java
```

---

#### HU-02: Implementar escenario CREATE — Registrar nueva cuenta

```
Como:        Ingeniero QA
Quiero:      Un scenario Karate que registre una cuenta de usuario mediante POST /api/createAccount
Para:        Verificar que la API acepta y almacena nuevas cuentas correctamente

Prioridad:   Alta
Estimación:  S
Dependencias: HU-01
Capa:        QA
```

#### Criterios de Aceptación — HU-02

**Happy Path**
```gherkin
CRITERIO-2.1: Crear cuenta con datos válidos
  Dado que:  Se carga una línea del archivo valid-user-data.json
  Cuando:    Se envía POST a /api/createAccount con los parámetros requeridos
  Entonces:  La respuesta tiene status 200
       Y:    responseCode == 1 (código interno de éxito)
       Y:    message contiene "success" o similar
       Y:    Se captura el email para los siguientes escenarios
```

**Error Path**
```gherkin
CRITERIO-2.2: Rechazar cuenta duplicada
  Dado que:  Una cuenta ya fue creada con un email específico
  Cuando:    Se intenta crear otra cuenta con el mismo email
  Entonces:  La respuesta tiene status 200 (la API retorna 200 pero código interno != 1)
       Y:    responseCode indicar duplicado o conflicto
       Y:    message contiene "already exists"
```

---

#### HU-03: Implementar escenario READ — Obtener detalles del usuario

```
Como:        Ingeniero QA
Quiero:      Un scenario Karate que obtenga detalles de usuario mediante GET /api/getUserDetailByEmail
Para:        Verificar que la API retorna datos consistentes

Prioridad:   Alta
Estimación:  S
Dependencias: HU-02 (debe ejecutarse DESPUÉS de CREATE)
Capa:        QA
```

#### Criterios de Aceptación — HU-03

**Happy Path**
```gherkin
CRITERIO-3.1: Obtener datos del usuario creado
  Dado que:  Un usuario fue creado en HU-02 y se capturó su email
  Cuando:    Se envía GET a /api/getUserDetailByEmail?email={email}
  Entonces:  La respuesta tiene status 200
       Y:    responseCode == 1
       Y:    Los datos retornados (nombre, email, etc.) coinciden con lo creado
```

**Error Path**
```gherkin
CRITERIO-3.2: Email inexistente retorna error
  Dado que:  Se usa un email que nunca fue registrado
  Cuando:    Se envía GET a /api/getUserDetailByEmail?email={email-inexistente}
  Entonces:  La respuesta tiene status 200
       Y:    responseCode indicar no encontrado (ej. 2)
       Y:    message describir que el usuario no existe
```

---

#### HU-04: Implementar escenario UPDATE — Modificar datos del usuario

```
Como:        Ingeniero QA
Quiero:      Un scenario Karate que actualice nombre y firstname mediante PUT /api/updateAccount
Para:        Verificar que la API permite modificaciones de datos

Prioridad:   Media
Estimación:  S
Dependencias: HU-02 (debe ejecutarse DESPUÉS de CREATE)
Capa:        QA
```

#### Criterios de Aceptación — HU-04

**Happy Path**
```gherkin
CRITERIO-4.1: Actualizar nombre y firstname
  Dado que:  Un usuario fue creado y se capturó su email
  Cuando:    Se envía PUT a /api/updateAccount con nuevo name, firstname y credenciales
  Entonces:  La respuesta tiene status 200
       Y:    responseCode == 1
       Y:    message indica actualización exitosa
```

---

#### HU-05: Implementar escenario DELETE — Eliminar la cuenta

```
Como:        Ingeniero QA
Quiero:      Un scenario Karate que elimine la cuenta mediante DELETE /api/deleteAccount
Para:        Verificar que la API permite limpiar datos de prueba

Prioridad:   Media
Estimación:  S
Dependencias: HU-02 (debe ejecutarse DESPUÉS de CREATE)
Capa:        QA
```

#### Criterios de Aceptación — HU-05

**Happy Path**
```gherkin
CRITERIO-5.1: Eliminar cuenta existente
  Dado que:  Un usuario fue creado y se capturó su email
  Cuando:    Se envía DELETE a /api/deleteAccount con email y password
  Entonces:  La respuesta tiene status 200
       Y:    responseCode == 1
       Y:    message indica eliminación exitosa
```

**Edge Case**
```gherkin
CRITERIO-5.2: Cleanup automático — DELETE con tag @cleanup
  Dado que:  Todos los escenarios CRUD fueron ejecutados
  Cuando:    Se ejecuta `mvn test -Dkarate.options="--tags @cleanup"`
  Entonces:  Solo se ejecutan los scenarios marcados con @cleanup
       Y:    Cualquier cuenta de prueba es eliminada de la API de prueba
```

---

### Reglas de Negocio

1. **Orden de ejecución garantizado**: Los escenarios deben ejecutorse en orden secuencial (parallel(1)) porque representan un flujo de estado: Create → Read → Update → Delete.
2. **Unicidad de datos**: Cada ejecución debe generar email y datos únicos (ej. `test-{timestamp}@example.com`) para evitar conflictos con ejecuciones previas.
3. **Validación de respuestas**: Cada endpoint debe validar:
   - Código de estado HTTP (esperado 200)
   - Código interno de la API (`responseCode` — donde 1 típicamente es éxito)
   - Mensaje de respuesta
4. **Captura de estado**: El email del usuario creado en CREATE debe ser capturado y reutilizado en READ, UPDATE y DELETE.
5. **Externalizacion de datos**: No hardcodear datos sensibles (email/password) en `.feature` files; usar `valid-user-data.json`.
6. **Reportes HTML**: Karate genera automáticamente reportes en `target/karate-reports/` tras `mvn test`.
7. **Filtrado por tags**: La ejecución con `-Dkarate.options="--tags @smoke"` o `@cleanup` debe filtrar escenarios respectivamente.

---

## 2. DISEÑO

### Estructura del Proyecto Karate

```
karate-api-testing/
├── pom.xml                                   # Configuración Maven + dependencias
├── README.md                                 # Instrucciones de uso
├── src/test/
│   ├── java/
│   │   ├── karate-config.js                  # Config global: baseUrl, env, variables
│   │   ├── logback-test.xml                  # Log levels para ejecución de tests
│   │   ├── users/
│   │   │   ├── users.feature                 # Feature file CRUD (4 escenarios)
│   │   │   └── valid-user-data.json          # Datos de prueba externalizados
│   │   |
│   │   └── UsersRunner.java                  # Runner JUnit 5 → invoca users.feature

```

---

### Configuración Global (`karate-config.js`)

```javascript
function fn() {
  var env = karate.env; // get system property 'karate.env'
  karate.log('karate.env system property was:', env);
  if (!env) {
    env = 'dev';
  }
  var config = {
    env: env,
    apiUrl: 'https://automationexercise.com'
  }
  return config;
}
```

**Acceso en `.feature` files:**
```gherkin
  Background:
    * url apiUrl
    * def userData = read('valid-user-data.json')

  @create @smoke
  Scenario: Register a new user account
    Given path '/api/createAccount'
```

---

### Feature File (`users.feature`)

```gherkin
Feature: Users API - CRUD Operations

  Background:
    * url apiUrl
    * def userData = read('valid-user-data.json')

  @create @smoke
  Scenario: Register a new user account
    Given path '/api/createAccount'
    And form field name          = userData.name
    And form field email         = userData.email
    And form field password      = userData.password
    And form field title         = userData.title
    And form field birth_date    = userData.birth_date
    And form field firstname     = userData.firstname
    And form field lastname      = userData.lastname
    And form field address1      = userData.address1
    And form field country       = userData.country
    And form field state         = userData.state
    And form field city          = userData.city
    And form field zipcode       = userData.zipcode
    And form field mobile_number = userData.mobile_number
    When method POST
    Then status 200
    And match response.responseCode == 201
    And match response.message == 'User created!'

  @read @smoke
  Scenario: Get user details by email
    Given path '/api/getUserDetailByEmail'
    And param email = userData.email
    When method GET
    Then status 200
    And match response.responseCode == 200
    And match response contains { user: '#object' }
    And match response.user.email    == userData.email
    And match response.user.name     == '#string'
    And match response.user.address1 == userData.address1
    And match response.user.country  == userData.country

  @update
  Scenario: Update user account details
    Given path '/api/updateAccount'
    And form field name          = userData.updated_name
    And form field email         = userData.email
    And form field password      = userData.password
    And form field title         = userData.title
    And form field birth_date    = userData.birth_date
    And form field firstname     = userData.updated_firstname
    And form field lastname      = userData.lastname
    And form field address1      = userData.address1
    And form field country       = userData.country
    And form field state         = userData.state
    And form field city          = userData.city
    And form field zipcode       = userData.zipcode
    And form field mobile_number = userData.mobile_number
    When method PUT
    Then status 200
    And match response.responseCode == 200
    And match response.message == 'User updated!'

  @delete @cleanup
  Scenario: Delete user account
    Given path '/api/deleteAccount'
    And form field email    = userData.email
    And form field password = userData.password
    When method DELETE
    Then status 200
    And match response.responseCode == 200
    And match response.message == 'Account deleted!'
```

---

### Datos de Prueba (`valid-user-data.json`)

```json
[
  {
    "email": "testuser1@example.com",
    "password": "SecurePass123",
    "name": "Test User One",
    "title": "Mr",
    "firstname": "Test",
    "lastname": "User",
    "birth_date": "01",
    "birth_month": "January",
    "birth_year": "1990",
    "company": "Tech Corp",
    "address1": "123 Main St",
    "address2": "Apt 5",
    "country": "United States",
    "state": "California",
    "city": "San Francisco",
    "zipcode": "94102",
    "mobile_number": "+14155552671"
  }
]
```

---

### Runner karate-junit5 (`UsersRunner.java`)

```java
package users;

import com.intuit.karate.junit5.Karate;

class UsersRunner {
   @Test
    void testUsers() {
        Results results = Runner.path("classpath:users")
                .outputCucumberJson(false)
                .parallel(1);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
```

**Ejecución**:
```bash
# Todos los escenarios en orden
mvn test

# Solo @smoke
mvn test -Dkarate.options="--tags @smoke"

# Solo @cleanup
mvn test -Dkarate.options="--tags @cleanup"
```

---

### Configuración `pom.xml`

**Usa este pom tal cual como esta aqui**:
```xml
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
 
    <groupId>com.mycompany</groupId>
    <artifactId>karate-api-testing</artifactId>
    <version>1.0-SNAPSHOT</version>
    <packaging>jar</packaging>
 
    <properties>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <java.version>17</java.version>
        <maven.compiler.version>3.11.0</maven.compiler.version>
        <maven.surefire.version>3.0.0</maven.surefire.version>
        <karate.version>1.5.0</karate.version>
    </properties>    

    <dependencies>         
        <dependency>
            <groupId>io.karatelabs</groupId>
            <artifactId>karate-junit5</artifactId>
            <version>${karate.version}</version>
            <scope>test</scope>
        </dependency>		
    </dependencies>

    <build>
        <testResources>
            <testResource>
                <directory>src/test/java</directory>
                <excludes>
                    <exclude>**/*.java</exclude>
                </excludes>
            </testResource>
        </testResources>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>${maven.compiler.version}</version>
                <configuration>
                    <encoding>UTF-8</encoding>
                    <source>${java.version}</source>
                    <target>${java.version}</target>
                </configuration>
            </plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-surefire-plugin</artifactId>
                <version>${maven.surefire.version}</version>
                <configuration>
                    <argLine>-Dfile.encoding=UTF-8</argLine>
                    <includes>
                        <include>**/*Test.java</include>
                        <include>**/*Runner.java</include>
                    </includes>
                </configuration>
            </plugin>          
        </plugins>        
    </build>       
    
</project>
```

---

### Configuración de Logs (`logback-test.xml`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
 
    <appender name="STDOUT" class="ch.qos.logback.core.ConsoleAppender">
        <encoder>
            <pattern>%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>
  
    <appender name="FILE" class="ch.qos.logback.core.FileAppender">
        <file>target/karate.log</file>
        <encoder>
            <pattern>%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>    
   
    <logger name="com.intuit" level="DEBUG"/>
   
    <root level="info">
        <appender-ref ref="STDOUT" />
        <appender-ref ref="FILE" />
    </root>
  
</configuration>
```

---

### Generación de Reportes

Karate genera automáticamente reportes HTML en:
```
karate-api-testing/target/karate-reports/
├── karate-summary.html          # Resumen de ejecución
├── users.html                   # Detalle de scenarios
└── (archivos de soporte)
```

Ruta accesible tras `mvn test`:
```
Abre: target/karate-reports/karate-summary.html
```

---

## 3. LISTA DE TAREAS

> Checklist accionable para el ingeniero QA. El Orchestrator monitorea este checklist para determinar el progreso.

### Setup & Configuración

- [ ] Crear directorio `karate-api-testing/` en la raíz del workspace
- [ ] Crear `pom.xml` con el contenido especificado para pom
- [ ] Crear estructura de directorios: `src/test/java/{users}/`
- [ ] Crear `karate-config.js` en `src/test/java/` — definir `apiUrl` y variables de entorno
- [ ] Crear `logback-test.xml` en `src/test/java/` — con el contenido especificado para logs
- [ ] Verificar compilación: `mvn test-compile` exitosa sin errors

### Feature Files

- [ ] Crear `users/users.feature` con 4 escenarios: @create, @read, @update, @delete
- [ ] Escenario @create @smoke — POST /api/createAccount con datos únicos (timestamp)
- [ ] Escenario @read @smoke — GET /api/getUserDetailByEmail para usuario creado
- [ ] Escenario @update — PUT /api/updateAccount con nuevos valores
- [ ] Escenario @delete @cleanup — DELETE /api/deleteAccount para limpiar
- [ ] Validar que cada scenario retorna status 200
- [ ] Validar que cada scenario verifica responseCode (típicamente == 1 para éxito)
- [ ] Implementar captura de email del usuario creado para reutilizarlo en READ/UPDATE/DELETE

### Datos de Prueba

- [ ] Crear `users/valid-user-data.json` con al menos 1 línea de datos válidos
- [ ] Incluir campos: email, password, name, firstname, lastname, birth_date, birth_month, birth_year, etc.
- [ ] Asegurar que email en el JSON se usa como referencia (no como email de creación — eso es generado)

### Runner karate-junit5

- [ ] Crear `UsersRunner.java` en `src/test/java/users/`
- [ ] Implementar `@Test` que devuelva `Results results = Runner.path("classpath:users").outputCucumberJson(false).parallel(1);assertEquals(0, results.getFailCount()results.getErrorMessages());`
- [ ] Verificar que el runner usa estas librerias:
    ```java
    import com.intuit.karate.Results;
    import com.intuit.karate.Runner;
    import static org.junit.jupiter.api.Assertions.*;
    import org.junit.jupiter.api.Test;
    ```
### Tests de Ejecución

- [ ] Ejecutar `mvn test` — todos los 4 scenarios corren hasta completarse
- [ ] Verificar que reportes HTML se generan en `target/karate-reports/`
- [ ] Ejecutar `mvn test -Dkarate.options="--tags @smoke"` — solo CREATE y READ ejecutan
- [ ] Ejecutar `mvn test -Dkarate.options="--tags @cleanup"` — solo DELETE ejecuta
- [ ] Verificar que los 4 scenarios respetan orden secuencial (parallel(1))

### Validaciones Finales

- [ ] El proyecto compila sin warnings críticos
- [ ] Todos los 4 escenarios pasan en ejecución end-to-end
- [ ] Los códigos HTTP y responseCode se validan en cada scenario
- [ ] Los reportes HTML son legibles y contienen detalles de cada scenario
- [ ] La documentación README.md (si existe) explica cómo ejecutar las pruebas

---

## Notas de Implementación

### Aclaraciones técnicas

1. **Ejecución Secuencial**: El método `.parallel(1)` en el runner es obligatorio para garantizar que los 4 scenarios se ejecuten en orden. Sin esto, podrían ejecutarse en paralelo, causando conflictos de estado.

2. **Generación de email único**: Usar `java.lang.System.currentTimeMillis()` dentro del Background del `.feature` file asegura que cada ejecución tenga un email único. Ejemplo:
   ```gherkin
   * def email = 'test-' + java.lang.System.currentTimeMillis() + '@example.com'
   ```

3. **Captura de Estado entre Scenarios**: Karate mantiene scope compartido entre scenarios dentro de un mismo feature file. El `email` capturado en CREATE estará disponible para READ, UPDATE y DELETE.

4. **Response Matching**: Usar `match response.responseCode == 1` con `==` estricto (no `contains`). Si el API retorna un objeto anidado, usar path matching: `match response.body.responseCode == 1`.

5. **Formato de Request**: La API de `automationexercise.com` usa `application/x-www-form-urlencoded`, así que todos los datos se envían con `form field` y `param`, no JSON de body.


---

## Activación del Agente

Para regenerar este documento usar en Copilot Chat:

```
/generate-spec karate-api-testing
```

O para ejecutar todo el pipeline ASDD desde esta spec:

```
/asdd-orchestrate karate-api-testing
```
