# User Story: GET Products List

**Como** Usuario Registrado
**Quiero** realizar una petición PUT al endpoint de actualización
**Para** modificar mis datos personales y asegurar que mi información esté siempre al día.

---

## Criterios de Aceptación

- [ ] CA1: El endpoint es PUT /api/updateAccount.
- [ ] CA2: Requiere email y password para identificar la cuenta, junto con los campos a modificar (ej: firstname, lastname, address1).
- [ ] CA3: La respuesta debe retornar un responseCode: 200 y el mensaje "User updated!".
- [ ] CA4: Data Integrity: Tras el PUT, los datos en la base de datos del servidor deben reflejar el cambio (se puede validar con un GET posterior opcional).

---

## API Details

- **Endpoint:** `PUT /api/updateAccount`
- **Base URL:** `https://automationexercise.com`
- **Expected Response Code:** `200`


