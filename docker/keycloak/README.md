# Keycloak (desarrollo local)

- Consola: http://localhost:8081, usuario `admin`, clave `admin`.
- Correos de prueba: http://localhost:8025
- Cuentas de la app: `admin@gophergains.test` y `member@gophergains.test`, clave `gopher-dev-1`.

`import/` solo se lee si el realm no existe. Los cambios hechos en la consola quedan en la base de datos, no en el archivo.

**Hacer admin a alguien:** consola, realm `gopher-gains`, Users, la persona, Role mapping, Assign role, `admin`. La persona debe salir y volver a entrar.

**Antes de publicar en internet:** usar `start` en vez de `start-dev`, HTTPS, un correo real, otras claves y otro `secret`, borrar las cuentas de prueba y poner las direcciones reales en el cliente `gopher-gains-web`.
