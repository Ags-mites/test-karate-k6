# User Story: GET Products List

**Como** Usuario Nuevo
**Quiero** enviar mis datos de registro al endpoint de creación de cuenta
**Para** obtener acceso a las funciones personalizadas de la plataforma.

---

## Criterios de Aceptación

- [ ] CA1: El endpoint es POST /api/createAccount.
- [ ] CA2: Se deben enviar todos los campos obligatorios (name, email, password, address, etc.) como form-data.
- [ ] CA3: La respuesta debe retornar un responseCode: 201 y el mensaje "User created!".
- [ ] CA4: El test debe generar un email aleatorio para asegurar que la prueba sea reproducible (idempotente).

---

## API Details

- **Endpoint:** `POST /api/createAccount`
- **Base URL:** `https://automationexercise.com`
- **Expected Response Code:** `201`


