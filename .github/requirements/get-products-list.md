# User Story: GET Products List

**Como** QA Automation Engineer
**Quiero** realizar una petición GET al endpoint de lista de productos
**Para** asegurar que el sistema retorna el catálogo completo con el esquema de datos correcto.

---

## Criterios de Aceptación

- [ ] **CA1:** El código de respuesta HTTP debe ser 200.
- [ ] **CA2:** El cuerpo de la respuesta debe contener una lista llamada `products`.
- [ ] **CA3:** Cada producto debe incluir los siguientes campos: `id`, `name`, `price`, `brand`, y `category`.
- [ ] **CA4:** El tiempo de respuesta debe ser menor a `1000ms` para garantizar el rendimiento básico.
- [ ] **CA5:** La validación del esquema JSON debe aplicarse para asegurar la integridad del tipo de datos (String vs Integer).

---

## API Details

- **Endpoint:** `GET /api/productsList`
- **Base URL:** `https://automationexercise.com`
- **Expected Response Code:** `200`


