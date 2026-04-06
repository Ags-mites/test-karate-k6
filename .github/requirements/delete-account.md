# User Story: GET Products List

**Como** Administrador de Datos
**Quiero** eliminar la cuenta creada durante las pruebas
**Para** mantener el sistema limpio y cumplir con las políticas de privacidad de datos.

---

## Criterios de Aceptación

- [ ] CA1: El endpoint es DELETE /api/deleteAccount.
- [ ] CA2: Requiere email y password para autorizar la eliminación.
- [ ] CA3: La respuesta debe confirmar el borrado con responseCode: 200 y mensaje "Account deleted!".

---

## API Details

- **Endpoint:** `DELETE /api/deleteAccount`
- **Base URL:** `https://automationexercise.com`
- **Expected Response Code:** `200`


