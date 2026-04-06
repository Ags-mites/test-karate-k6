---
id: SPEC-001
status: APPROVED
feature: get-products-list
created: 2026-04-06
updated: 2026-04-06
author: spec-generator
version: "1.1"
related-specs: []
---

# Spec: GET Products List

> **Estado:** `DRAFT` → aprobar con `status: APPROVED` antes de iniciar implementación.
> **Ciclo de vida:** DRAFT → APPROVED → IN_PROGRESS → IMPLEMENTED → DEPRECATED

---

## 1. REQUERIMIENTOS

### Descripción
Prueba automatizada que valida el endpoint GET /api/productsList de automationexercise.com. Verifica que el servidor retorna una lista completa de productos con esquema JSON válido, campos correctos y performance acorde a los estándares de respuesta de la API.

### Requerimiento de Negocio
El requerimiento original se define en `.github/requirements/get-products-list.md`:

- **Endpoint:** `GET /api/productsList`
- **Base URL:** `https://automationexercise.com`
- **Objetivo:** Asegurar que el catálogo de productos se retorna correctamente con validación de esquema y performance.
- **Criterios de Aceptación:**
  - CA1: HTTP 200
  - CA2: Response contiene lista llamada `products`
  - CA3: Cada producto tiene: id, name, price, brand, category
  - CA4: Tiempo de respuesta < 1000ms
  - CA5: Validación de esquema JSON (tipos de datos)

### Historias de Usuario

#### HU-01: Validar obtención de lista de productos

```
Como:        Frontend Developer
Quiero:      realizar una petición GET al endpoint de lista de productos
Para:        asegurar que el sistema retorna el catálogo completo con el esquema de datos correcto

Prioridad:   Alta
Estimación:  M
Dependencias: Ninguna
Capa:        QA / Karate DSL (no requiere backend/frontend/DB)
```

#### Criterios de Aceptación — HU-01

**Happy Path**
```gherkin
CRITERIO-1.1: Obtener lista completa de productos con esquema válido
  Dado que:  la API de automationexercise.com está disponible
  Cuando:    realizo una petición GET a /api/productsList
  Entonces:  recibo código HTTP 200 con una lista de productos válidos
             Y cada producto contiene los campos: id, name, price, brand, category
             Y el tiempo de respuesta es menor a 1000ms
             Y el esquema JSON cumple con los tipos esperados (id: number, name: string, etc.)
```

**Error Path** (con tag `@error-handling` para no bloquear suite)
```gherkin
CRITERIO-1.2: Manejar fallo del servidor sin bloquear suite
  Etiqueta:  @error-handling
  Dado que:  la API de automationexercise.com está temporalmente no disponible
  Cuando:    realizo una petición GET a /api/productsList
  Entonces:  recibo código HTTP 500 o timeout
             Y el test registra el error en logs sin usar assert que bloquee ejecución posterior
             Y se configura con tag @error-handling para ejecución paralela o skip condicional
```

**Edge Case**
```gherkin
CRITERIO-1.3: Validar performance en respuesta
  Dado que:  la API está disponible
  Cuando:    solicito la lista de productos bajo condiciones normales
  Entonces:  el tiempo de respuesta no excede 1000ms
             Y se registra la métrica de performance en el reporte
```

### Reglas de Negocio
1. **Validación de esquema**: El response debe ser un objeto JSON con una propiedad `products` de tipo array.
2. **Campos obligatorios**: Cada producto en el array debe tener exactamente los campos `id`, `name`, `price`, `brand`, `category`.
3. **Tipos de datos**: `id` debe ser número, `name` y `brand` y `category` deben ser strings, `price` debe ser número.
4. **Performance**: El servidor debe responder en menos de 1000ms para garantizar experiencia de usuario aceptable.
5. **Disponibilidad**: El endpoint es público y no requiere autenticación.

---

## 2. DISEÑO

### Modelos de Datos

#### Estructura de respuesta esperada

No hay persistencia local; se valida el contrato de respuesta externa. El modelo de respuesta es documentado para referencia en los tests:

| Campo | Tipo | Obligatorio | Validación | Descripción |
|-------|------|-------------|------------|-------------|
| `products` | array of objects | sí | no vacío (al menos 1 producto) | Lista de productos disponibles |
| `products[n].id` | integer | sí | > 0 | Identificador único del producto |
| `products[n].name` | string | sí | max 255 chars | Nombre del producto |
| `products[n].price` | number (int o decimal) | sí | > 0 | Precio del producto (flexible: entero o decimal) |
| `products[n].brand` | string | sí | max 100 chars | Marca del producto |
| `products[n].category` | string | sí | max 100 chars | Categoría del producto |

#### Ejemplo de respuesta esperada
```json
{
  "responseCode": 200,
  "message": "Products list fetched successfully",
  "products": [
    {
      "id": 1,
      "name": "Blue Top",
      "price": 500,
      "brand": "Polo",
      "category": "Tops"
    },
    {
      "id": 2,
      "name": "Men Tshirt",
      "price": 400,
      "brand": "H&M",
      "category": "Tshirts"
    }
  ]
}
```

### API Endpoints

#### GET /api/productsList
- **Descripción**: Obtiene la lista completa de productos disponibles en el catálogo.
- **Base URL**: `https://automationexercise.com`
- **Auth requerida**: No
- **Request Headers**:
  ```
  Content-Type: application/json
  ```
- **Query Parameters**: Ninguno
- **Request Body**: No aplica

- **Response 200 (Success):**
  ```json
  {
    "responseCode": 200,
    "message": "Products list fetched successfully",
    "products": [
      {
        "id": 1,
        "name": "string",
        "price": 500.00,
        "brand": "string",
        "category": "string"
      }
    ]
  }
  ```
  - Validaciones (con fuzzy matchers Karate):
    - La propiedad `products` es un array no vacío (validar `#array`).
    - Cada elemento tiene todos los campos requeridos (validar `#object`).
    - Tipos de datos flexibles:
      - `id`: `#number` (entero)
      - `name`, `brand`, `category`: `#string`
      - `price`: `#number` (int o decimal — usar fuzzy matcher para evitar fragilidad por formato)
    - Tiempo de respuesta < 1000ms (capturar con `responseTime` de Karate).

- **Response 500 (Server Error):** Manejo robusto sin bloqueo de suite
  ```json
  {
    "responseCode": 500,
    "message": "Internal Server Error"
  }
  ```
  - **Estrategia de ejecución en Karate:**
    - Usar tag `@error-handling` en el escenario del feature file.
    - Implementar step sin `assert` — usar `print` o logging para registrar error.
    - Alternativa: usar `@skip` dinámico o ejecución paralela con `--threads` para aislar fallos.
    - El CI/CD debe configurarse para no fallar por tests con `@error-handling` (ver configuración en pom.xml).

- **Response 0 (Timeout):**
  - Si el servidor no responde en 1000ms, el test registra timeout.
  - Umbral configurado en `karate-config.js`: `karate.configure('readTimeout', 5000)` (ajustar según sea necesario).

### Arquitectura y Dependencias
- **No requiere cambios en backend**: El endpoint ya existe en automationexercise.com.
- **No requiere cambios en frontend**: Es un test puro de API.
- **No requiere cambios en BD**: No hay persistencia local de productos.
- **Dependencias del proyecto Karate**:
  - POM.xml debe incluir:
    - `com.intuit.karate:karate-junit5` (ejecutor de tests)
    - `io.rest-assured:rest-assured` (cliente HTTP interno)
  - Configuración global en `karate-config.js`:
    - Base URL configurable por entorno (dev, qa, prod)
    - Timeouts y readTimeout configurables
    - Logback configurado para captura de logs

### Notas de Implementación
> El endpoint es una API pública de terceros (automationexercise.com). No hay cambios implemen ables en el backend del proyecto.
> Los tests corren directamente contra la URL externa en `karate-config.js`.
> La estructura de feature files debe incluir validaciones exhaustivas de esquema, campos, tipos y performance.
> Se recomienda parametrizar la base URL en `karate-config.js` para facilitar cambios entre entornos.

---

## 3. LISTA DE TAREAS

> Checklist accionable solo para **Karate QA**. El Orchestrator monitorea este checklist para determinar el progreso.

### QA / Karate Testing

#### Implementación de Tests

- [ ] Crear feature file `products.feature` en `karate-api-testing/src/test/java/products/`
- [ ] Implementar escenario "Obtener lista de productos - Happy Path" con validación status 200
- [ ] Implementar escenario "Obtener lista de productos - Validar estructura de respuesta"
- [ ] Implementar escenario "Validar cada producto contiene campos requeridos (id, name, price, brand, category)"
- [ ] Implementar validación de tipos de datos con matchers Karate:
  - [ ] `id`: integer
  - [ ] `name`: string
  - [ ] `price`: number
  - [ ] `brand`: string
  - [ ] `category`: string
- [ ] Implementar medición de performance (response time < 1000ms)
- [ ] Implementar escenario error path: manejar timeout o status 500
- [ ] Crear runner `ProductsRunner.java` que ejecute el feature file

#### Datos de Prueba

- [ ] Preparar ejemplos de datos esperados (sample products) como referencia
- [ ] Documentar contratos de respuesta esperada en el feature file

#### Configuración y Ejecución

- [ ] Configurar base URL en `karate-config.js` para automationexercise.com
- [ ] Configurar readTimeout apropiado (recomendado: 5000ms)
- [ ] Validar que el feature file se ejecuta correctamente desde el runner
- [ ] Generar reporte HTML en `karate-api-testing/target/karate-reports/`

#### Reportes y Documentación

- [ ] Verificar que Karate genera reporte HTML con todos los escenarios
- [ ] Documentar cualquier comportamiento especial o limitaciones del endpoint
- [ ] Agregar comentarios en el feature file explicando validaciones complejas

---

## Validación de Definition of Ready (DoR)

- ✅ **Estructura Como/Quiero/Para clara**: HU-01 definida y desglosada en criterios Gherkin
- ✅ **Criterios BDD explícitos**: Happy path (obtener productos válidos) + Error path (fallo HTTP) + Edge case (performance)
- ✅ **Contrato API explícito**: GET /api/productsList, respuesta 200 con estructura `products`, códigos 500, timeout
- ✅ **No requiere implementación backend/frontend/DB**: Es testing automatizado sobre API externa existente
- ✅ **Criterios de aceptación verificables**: CA1-CA5 mapeados a escenarios Gherkin y validaciones Karate

---

**Ver también:**
- Requerimiento: [.github/requirements/get-products-list.md](.github/requirements/get-products-list.md)
- Instrucciones QA: [.github/instructions/qa.instructions.md](.github/instructions/qa.instructions.md)
- Configuración Karate: [.github/config/paths.config.md](.github/config/paths.config.md)
